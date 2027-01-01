// dart format width=80
part of 'zfa_plugin_contract.dart';

// ignore_for_file: type=lint
final class GeneratedFileSpec
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const GeneratedFileSpec({required this.path, required this.contents});

  const GeneratedFileSpec.fromTrusted({
    required this.path,
    required this.contents,
  });

  final String path;

  final String contents;

  static const GeneratedFileSpecLenses lenses = GeneratedFileSpecLenses();

  static const ZorphyValueDescriptor<GeneratedFileSpec> descriptor =
      _GeneratedFileSpecDescriptor._();

  static const String pathPointer = '/path';

  static const String contentsPointer = '/contents';

  GeneratedFileSpecCopyWith get copyWith => _GeneratedFileSpecCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GeneratedFileSpec &&
        this.path == other.path &&
        this.contents == other.contents;
  }

  @override
  int get hashCode => Object.hashAll([path, contents]);

  @override
  String toString() =>
      'GeneratedFileSpec(path: ${path}, contents: ${contents})';

  static ZorphyBoundaryResult<GeneratedFileSpec> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<GeneratedFileSpec>(
        targetType: 'GeneratedFileSpec',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'path', 'contents'}.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_path = rawMap['path'];
    final String? _path = _boundaryAs<String>(
      raw_path,
      pathPointer,
      violations,
    );
    final Object? raw_contents = rawMap['contents'];
    final String? _contents = _boundaryAs<String>(
      raw_contents,
      contentsPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<GeneratedFileSpec>(
        targetType: 'GeneratedFileSpec',
        violations: violations,
      );
    }
    return BoundaryOk<GeneratedFileSpec>(
      GeneratedFileSpec.fromTrusted(path: _path!, contents: _contents!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GeneratedFileSpec',
      );
    }
    final map = <String, Object?>{};
    map['path'] = this.path;
    map['contents'] = this.contents;
    return map;
  }

  static ZorphyBoundaryResult<GeneratedFileSpec> fromJson(
    Map<String, dynamic> json,
  ) {
    return GeneratedFileSpec.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GeneratedFileSpec].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GeneratedFileSpec, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      pathPointer => ZorphyLens<GeneratedFileSpec, Object?>(
        path: pathPointer,
        get: (root) => root.path,
        set: (root, value) => root.copyWith(path: value as String),
      ),
      contentsPointer => ZorphyLens<GeneratedFileSpec, Object?>(
        path: contentsPointer,
        get: (root) => root.contents,
        set: (root, value) => root.copyWith(contents: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class GeneratedFileSpecCopyWith {
  GeneratedFileSpec call({String? path, String? contents});
}

final class _GeneratedFileSpecCopyWith implements GeneratedFileSpecCopyWith {
  const _GeneratedFileSpecCopyWith(this._value);

  final GeneratedFileSpec _value;

  @override
  GeneratedFileSpec call({Object? path, Object? contents}) {
    _value;
    return GeneratedFileSpec.fromTrusted(
      path: path == null ? _value.path : path as String,
      contents: contents == null ? _value.contents : contents as String,
    );
  }
}

class GeneratedFileSpecMockData {
  GeneratedFileSpecMockData._();

  static GeneratedFileSpec single({int seed = 0, int depth = 0}) {
    return GeneratedFileSpec.fromTrusted(
      path: 'path-${seed}',
      contents: 'contents-${seed}',
    );
  }

  static GeneratedFileSpec? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GeneratedFileSpec> list({int count = 10}) {
    return List<GeneratedFileSpec>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GeneratedFileSpecWireFixtures {
  GeneratedFileSpecWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GeneratedFileSpecMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('path'));
    maps.add(Map<String, Object?>.of(base)..['path'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('contents'));
    maps.add(Map<String, Object?>.of(base)..['contents'] = 12345);
    return maps;
  }
}

final class ZfaPluginContract
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const ZfaPluginContract({
    required this.pluginId,
    required this.version,
    this.generatedFiles = const [],
  });

  ZfaPluginContract.fromTrusted({
    required this.pluginId,
    required this.version,
    List<GeneratedFileSpec> generatedFiles = const [],
  }) : generatedFiles = List<GeneratedFileSpec>.unmodifiable(generatedFiles);

  final String pluginId;

  final String version;

  final List<GeneratedFileSpec> generatedFiles;

  static const ZfaPluginContractLenses lenses = ZfaPluginContractLenses();

  static const ZorphyValueDescriptor<ZfaPluginContract> descriptor =
      _ZfaPluginContractDescriptor._();

  static const String pluginIdPointer = '/pluginId';

  static const String versionPointer = '/version';

  static const String generatedFilesPointer = '/generatedFiles';

  ZfaPluginContractCopyWith get copyWith => _ZfaPluginContractCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ZfaPluginContract &&
        this.pluginId == other.pluginId &&
        this.version == other.version &&
        ZorphyCollections.equals(this.generatedFiles, other.generatedFiles);
  }

  @override
  int get hashCode => Object.hashAll([
    pluginId,
    version,
    ZorphyCollections.hash(generatedFiles),
  ]);

  @override
  String toString() =>
      'ZfaPluginContract(pluginId: ${pluginId}, version: ${version}, generatedFiles: ${generatedFiles})';

  static ZorphyBoundaryResult<ZfaPluginContract> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<ZfaPluginContract>(
        targetType: 'ZfaPluginContract',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'pluginId', 'version', 'generatedFiles'}.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_pluginId = rawMap['pluginId'];
    final String? _pluginId = _boundaryAs<String>(
      raw_pluginId,
      pluginIdPointer,
      violations,
    );
    final Object? raw_version = rawMap['version'];
    final String? _version = _boundaryAs<String>(
      raw_version,
      versionPointer,
      violations,
    );
    final Object? raw_generatedFiles = rawMap['generatedFiles'];
    List<GeneratedFileSpec>? _generatedFiles;
    if (rawMap.containsKey('generatedFiles')) {
      final list_generatedFiles = _boundaryList(
        raw_generatedFiles,
        generatedFilesPointer,
        violations,
      );
      if (list_generatedFiles != null) {
        final decoded_generatedFiles = <GeneratedFileSpec>[];
        for (var i = 0; i < list_generatedFiles.length; i++) {
          final path_generatedFiles = generatedFilesPointer + '[$i]';
          final element_generatedFiles = _boundaryObject(
            list_generatedFiles[i],
            path_generatedFiles,
            violations,
          );
          if (element_generatedFiles != null) {
            GeneratedFileSpec.fromWire(
              element_generatedFiles,
              mode: mode,
              depth: depth + 1,
              maxDepth: maxDepth,
            ).fold(
              (value) => decoded_generatedFiles.add(value),
              (error) => violations.addAll(
                _boundaryPrefix(error.violations, path_generatedFiles),
              ),
            );
          }
        }
        _generatedFiles = decoded_generatedFiles;
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ZfaPluginContract>(
        targetType: 'ZfaPluginContract',
        violations: violations,
      );
    }
    return BoundaryOk<ZfaPluginContract>(
      ZfaPluginContract.fromTrusted(
        pluginId: _pluginId!,
        version: _version!,
        generatedFiles: rawMap.containsKey('generatedFiles')
            ? _generatedFiles!
            : _zorphyDefault_generatedFiles(),
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ZfaPluginContract',
      );
    }
    final map = <String, Object?>{};
    map['pluginId'] = this.pluginId;
    map['version'] = this.version;
    map['generatedFiles'] = this.generatedFiles
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    return map;
  }

  static List<GeneratedFileSpec> _zorphyDefault_generatedFiles() {
    return const [];
  }

  static ZorphyBoundaryResult<ZfaPluginContract> fromJson(
    Map<String, dynamic> json,
  ) {
    return ZfaPluginContract.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ZfaPluginContract].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ZfaPluginContract, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      pluginIdPointer => ZorphyLens<ZfaPluginContract, Object?>(
        path: pluginIdPointer,
        get: (root) => root.pluginId,
        set: (root, value) => root.copyWith(pluginId: value as String),
      ),
      versionPointer => ZorphyLens<ZfaPluginContract, Object?>(
        path: versionPointer,
        get: (root) => root.version,
        set: (root, value) => root.copyWith(version: value as String),
      ),
      generatedFilesPointer => ZorphyLens<ZfaPluginContract, Object?>(
        path: generatedFilesPointer,
        get: (root) => root.generatedFiles,
        set: (root, value) =>
            root.copyWith(generatedFiles: value as List<GeneratedFileSpec>),
      ),
      _ => null,
    };
  }
}

abstract interface class ZfaPluginContractCopyWith {
  ZfaPluginContract call({
    String? pluginId,
    String? version,
    List<GeneratedFileSpec>? generatedFiles,
  });
}

final class _ZfaPluginContractCopyWith implements ZfaPluginContractCopyWith {
  const _ZfaPluginContractCopyWith(this._value);

  final ZfaPluginContract _value;

  @override
  ZfaPluginContract call({
    Object? pluginId,
    Object? version,
    Object? generatedFiles,
  }) {
    _value;
    return ZfaPluginContract.fromTrusted(
      pluginId: pluginId == null ? _value.pluginId : pluginId as String,
      version: version == null ? _value.version : version as String,
      generatedFiles: generatedFiles == null
          ? _value.generatedFiles
          : generatedFiles as List<GeneratedFileSpec>,
    );
  }
}

class ZfaPluginContractMockData {
  ZfaPluginContractMockData._();

  static ZfaPluginContract single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ZfaPluginContractMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ZfaPluginContract.fromTrusted(
      pluginId: 'pluginid-${seed}',
      version: 'version-${seed}',
      generatedFiles: [
        ?GeneratedFileSpecMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
    );
  }

  static ZfaPluginContract? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ZfaPluginContract> list({int count = 10}) {
    return List<ZfaPluginContract>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ZfaPluginContractWireFixtures {
  ZfaPluginContractWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ZfaPluginContractMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('pluginId'));
    maps.add(Map<String, Object?>.of(base)..['pluginId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('version'));
    maps.add(Map<String, Object?>.of(base)..['version'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['generatedFiles'] = 'not-a-list');
    return maps;
  }
}

String _boundaryDescribe(Object? value) {
  if (value == null) {
    return 'null';
  }
  final text = value.toString();
  final clipped = text.length > 60 ? '${text.substring(0, 60)}…' : text;
  return '${value.runtimeType} ("$clipped")';
}

List<FieldViolation> _boundaryPrefix(
  List<FieldViolation> violations,
  String path,
) {
  return violations
      .map(
        (violation) => FieldViolation(
          path: path + violation.path,
          expected: violation.expected,
          actual: violation.actual,
          code: violation.code,
        ),
      )
      .toList();
}

T? _boundaryAs<T>(Object? value, String path, List<FieldViolation> violations) {
  if (value is T) {
    return value;
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: '$T',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

Map<String, Object?>? _boundaryObject(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is Map<String, Object?>) {
    return value;
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'Map<String, Object?>',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

List<Object?>? _boundaryList(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is List<Object?>) {
    return value;
  }
  if (value is List) {
    return List<Object?>.of(value);
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'List<Object?>',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [GeneratedFileSpec] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GeneratedFileSpec.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GeneratedFileSpecLenses {
  const GeneratedFileSpecLenses();

  ZorphyLens<GeneratedFileSpec, String> get path =>
      const ZorphyLens<GeneratedFileSpec, String>(
        path: GeneratedFileSpec.pathPointer,
        get: _getPath,
        set: _setPath,
      );

  static String _getPath(GeneratedFileSpec root) => root.path;

  static GeneratedFileSpec _setPath(GeneratedFileSpec root, String value) =>
      root.copyWith(path: value);

  ZorphyLens<GeneratedFileSpec, String> get contents =>
      const ZorphyLens<GeneratedFileSpec, String>(
        path: GeneratedFileSpec.contentsPointer,
        get: _getContents,
        set: _setContents,
      );

  static String _getContents(GeneratedFileSpec root) => root.contents;

  static GeneratedFileSpec _setContents(GeneratedFileSpec root, String value) =>
      root.copyWith(contents: value);
}

/// Typed lenses over [ZfaPluginContract] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ZfaPluginContract.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ZfaPluginContractLenses {
  const ZfaPluginContractLenses();

  ZorphyLens<ZfaPluginContract, String> get pluginId =>
      const ZorphyLens<ZfaPluginContract, String>(
        path: ZfaPluginContract.pluginIdPointer,
        get: _getPluginId,
        set: _setPluginId,
      );

  static String _getPluginId(ZfaPluginContract root) => root.pluginId;

  static ZfaPluginContract _setPluginId(ZfaPluginContract root, String value) =>
      root.copyWith(pluginId: value);

  ZorphyLens<ZfaPluginContract, String> get version =>
      const ZorphyLens<ZfaPluginContract, String>(
        path: ZfaPluginContract.versionPointer,
        get: _getVersion,
        set: _setVersion,
      );

  static String _getVersion(ZfaPluginContract root) => root.version;

  static ZfaPluginContract _setVersion(ZfaPluginContract root, String value) =>
      root.copyWith(version: value);

  ZorphyLens<ZfaPluginContract, List<GeneratedFileSpec>> get generatedFiles =>
      const ZorphyLens<ZfaPluginContract, List<GeneratedFileSpec>>(
        path: ZfaPluginContract.generatedFilesPointer,
        get: _getGeneratedFiles,
        set: _setGeneratedFiles,
      );

  static List<GeneratedFileSpec> _getGeneratedFiles(ZfaPluginContract root) =>
      root.generatedFiles;

  static ZfaPluginContract _setGeneratedFiles(
    ZfaPluginContract root,
    List<GeneratedFileSpec> value,
  ) => root.copyWith(generatedFiles: value);
}

/// Typed field descriptors over [GeneratedFileSpec] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GeneratedFileSpecFields.all`.
abstract final class GeneratedFileSpecFields {
  static const ZorphyField<GeneratedFileSpec, String> path =
      ZorphyField<GeneratedFileSpec, String>(
        name: 'path',
        jsonKey: 'path',
        pointer: GeneratedFileSpec.pathPointer,
        get: _getPath,
        set: _setPath,
      );

  static const ZorphyField<GeneratedFileSpec, String> contents =
      ZorphyField<GeneratedFileSpec, String>(
        name: 'contents',
        jsonKey: 'contents',
        pointer: GeneratedFileSpec.contentsPointer,
        get: _getContents,
        set: _setContents,
      );

  static final List<ZorphyField<GeneratedFileSpec, Object?>> all =
      List.unmodifiable([path.asObject, contents.asObject]);

  static String _getPath(GeneratedFileSpec root) => root.path;

  static GeneratedFileSpec _setPath(GeneratedFileSpec root, String value) =>
      root.copyWith(path: value);

  static String _getContents(GeneratedFileSpec root) => root.contents;

  static GeneratedFileSpec _setContents(GeneratedFileSpec root, String value) =>
      root.copyWith(contents: value);
}

/// Typed field descriptors over [ZfaPluginContract] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ZfaPluginContractFields.all`.
abstract final class ZfaPluginContractFields {
  static const ZorphyField<ZfaPluginContract, String> pluginId =
      ZorphyField<ZfaPluginContract, String>(
        name: 'pluginId',
        jsonKey: 'pluginId',
        pointer: ZfaPluginContract.pluginIdPointer,
        get: _getPluginId,
        set: _setPluginId,
      );

  static const ZorphyField<ZfaPluginContract, String> version =
      ZorphyField<ZfaPluginContract, String>(
        name: 'version',
        jsonKey: 'version',
        pointer: ZfaPluginContract.versionPointer,
        get: _getVersion,
        set: _setVersion,
      );

  static const ZorphyField<ZfaPluginContract, List<GeneratedFileSpec>>
  generatedFiles = ZorphyField<ZfaPluginContract, List<GeneratedFileSpec>>(
    name: 'generatedFiles',
    jsonKey: 'generatedFiles',
    pointer: ZfaPluginContract.generatedFilesPointer,
    get: _getGeneratedFiles,
    set: _setGeneratedFiles,
  );

  static final List<ZorphyField<ZfaPluginContract, Object?>> all =
      List.unmodifiable([
        pluginId.asObject,
        version.asObject,
        generatedFiles.asObject,
      ]);

  static String _getPluginId(ZfaPluginContract root) => root.pluginId;

  static ZfaPluginContract _setPluginId(ZfaPluginContract root, String value) =>
      root.copyWith(pluginId: value);

  static String _getVersion(ZfaPluginContract root) => root.version;

  static ZfaPluginContract _setVersion(ZfaPluginContract root, String value) =>
      root.copyWith(version: value);

  static List<GeneratedFileSpec> _getGeneratedFiles(ZfaPluginContract root) =>
      root.generatedFiles;

  static ZfaPluginContract _setGeneratedFiles(
    ZfaPluginContract root,
    List<GeneratedFileSpec> value,
  ) => root.copyWith(generatedFiles: value);
}

/// The reflection-free value descriptor for [GeneratedFileSpec] (arrrrny/zorphy#1167).
final class _GeneratedFileSpecDescriptor
    implements ZorphyValueDescriptor<GeneratedFileSpec> {
  const _GeneratedFileSpecDescriptor._();

  static final List<ZorphyDescriptorField<GeneratedFileSpec, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<GeneratedFileSpec, Object?>(
      'path',
      (entity) => entity.path,
      (entity, value) => entity.copyWith(path: value as String),
    )),
    (ZorphyDescriptorField<GeneratedFileSpec, Object?>(
      'contents',
      (entity) => entity.contents,
      (entity, value) => entity.copyWith(contents: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GeneratedFileSpec.pathPointer,
    GeneratedFileSpec.contentsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GeneratedFileSpec.pathPointer,
    GeneratedFileSpec.contentsPointer,
  ];

  String get typeName {
    return 'GeneratedFileSpec';
  }

  List<ZorphyDescriptorField<GeneratedFileSpec, Object?>> get fields {
    return [
      ZorphyDescriptorField<GeneratedFileSpec, Object?>(
        'path',
        (entity) => entity.path,
        (entity, value) => entity.copyWith(path: value as String),
      ),
      ZorphyDescriptorField<GeneratedFileSpec, Object?>(
        'contents',
        (entity) => entity.contents,
        (entity, value) => entity.copyWith(contents: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(GeneratedFileSpec entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GeneratedFileSpec> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GeneratedFileSpec.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GeneratedFileSpec, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GeneratedFileSpec, Object?>?
  _descriptorByPointer(String pointer) {
    final trimmed = pointer.startsWith('/') ? pointer.substring(1) : pointer;
    final tokens = trimmed
        .split('/')
        .map((t) => t.replaceAll('~1', '/').replaceAll('~0', '~'))
        .toList();
    final canonical = '/${tokens.join('/')}';
    for (var i = 0; i < _descriptorAllFields.length; i++) {
      if (_descriptorPointers[i] == canonical ||
          _descriptorWirePointers[i] == canonical) {
        return _descriptorAllFields[i];
      }
    }
    return null;
  }
}

/// The reflection-free value descriptor for [ZfaPluginContract] (arrrrny/zorphy#1167).
final class _ZfaPluginContractDescriptor
    implements ZorphyValueDescriptor<ZfaPluginContract> {
  const _ZfaPluginContractDescriptor._();

  static final List<ZorphyDescriptorField<ZfaPluginContract, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ZfaPluginContract, Object?>(
      'pluginId',
      (entity) => entity.pluginId,
      (entity, value) => entity.copyWith(pluginId: value as String),
    )),
    (ZorphyDescriptorField<ZfaPluginContract, Object?>(
      'version',
      (entity) => entity.version,
      (entity, value) => entity.copyWith(version: value as String),
    )),
    (ZorphyDescriptorField<ZfaPluginContract, Object?>(
      'generatedFiles',
      (entity) => entity.generatedFiles,
      (entity, value) =>
          entity.copyWith(generatedFiles: value as List<GeneratedFileSpec>),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ZfaPluginContract.pluginIdPointer,
    ZfaPluginContract.versionPointer,
    ZfaPluginContract.generatedFilesPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ZfaPluginContract.pluginIdPointer,
    ZfaPluginContract.versionPointer,
    ZfaPluginContract.generatedFilesPointer,
  ];

  String get typeName {
    return 'ZfaPluginContract';
  }

  List<ZorphyDescriptorField<ZfaPluginContract, Object?>> get fields {
    return [
      ZorphyDescriptorField<ZfaPluginContract, Object?>(
        'pluginId',
        (entity) => entity.pluginId,
        (entity, value) => entity.copyWith(pluginId: value as String),
      ),
      ZorphyDescriptorField<ZfaPluginContract, Object?>(
        'version',
        (entity) => entity.version,
        (entity, value) => entity.copyWith(version: value as String),
      ),
      ZorphyDescriptorField<ZfaPluginContract, Object?>(
        'generatedFiles',
        (entity) => entity.generatedFiles,
        (entity, value) =>
            entity.copyWith(generatedFiles: value as List<GeneratedFileSpec>),
      ),
    ];
  }

  Map<String, Object?> toWire(ZfaPluginContract entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ZfaPluginContract> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ZfaPluginContract.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ZfaPluginContract, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<ZfaPluginContract, Object?>?
  _descriptorByPointer(String pointer) {
    final trimmed = pointer.startsWith('/') ? pointer.substring(1) : pointer;
    final tokens = trimmed
        .split('/')
        .map((t) => t.replaceAll('~1', '/').replaceAll('~0', '~'))
        .toList();
    final canonical = '/${tokens.join('/')}';
    for (var i = 0; i < _descriptorAllFields.length; i++) {
      if (_descriptorPointers[i] == canonical ||
          _descriptorWirePointers[i] == canonical) {
        return _descriptorAllFields[i];
      }
    }
    return null;
  }
}
