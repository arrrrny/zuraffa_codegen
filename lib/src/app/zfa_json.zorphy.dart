// dart format width=80
part of 'zfa_json.dart';

// ignore_for_file: type=lint
final class PackageManifest
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const PackageManifest({
    required this.name,
    required this.mode,
    this.plugins = const [],
  });

  PackageManifest.fromTrusted({
    required this.name,
    required this.mode,
    List<String> plugins = const [],
  }) : plugins = List<String>.unmodifiable(plugins);

  final String name;

  final String mode;

  final List<String> plugins;

  static const PackageManifestLenses lenses = PackageManifestLenses();

  static const ZorphyValueDescriptor<PackageManifest> descriptor =
      _PackageManifestDescriptor._();

  static const String namePointer = '/name';

  static const String modePointer = '/mode';

  static const String pluginsPointer = '/plugins';

  PackageManifestCopyWith get copyWith => _PackageManifestCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PackageManifest &&
        this.name == other.name &&
        this.mode == other.mode &&
        ZorphyCollections.equals(this.plugins, other.plugins);
  }

  @override
  int get hashCode =>
      Object.hashAll([name, mode, ZorphyCollections.hash(plugins)]);

  @override
  String toString() =>
      'PackageManifest(name: ${name}, mode: ${mode}, plugins: ${plugins})';

  static ZorphyBoundaryResult<PackageManifest> fromWire(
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
      return BoundaryErr<PackageManifest>(
        targetType: 'PackageManifest',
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
        if (!<String>{'name', 'mode', 'plugins'}.contains(key)) {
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
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_mode = rawMap['mode'];
    final String? _mode = _boundaryAs<String>(
      raw_mode,
      modePointer,
      violations,
    );
    final Object? raw_plugins = rawMap['plugins'];
    List<String>? _plugins;
    if (rawMap.containsKey('plugins')) {
      final list_plugins = _boundaryList(
        raw_plugins,
        pluginsPointer,
        violations,
      );
      if (list_plugins != null) {
        final decoded_plugins = <String>[];
        for (var i = 0; i < list_plugins.length; i++) {
          final path_plugins = pluginsPointer + '[$i]';
          final element_plugins = _boundaryAs<String>(
            list_plugins[i],
            path_plugins,
            violations,
          );
          if (element_plugins != null) {
            decoded_plugins.add(element_plugins);
          }
        }
        _plugins = decoded_plugins;
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<PackageManifest>(
        targetType: 'PackageManifest',
        violations: violations,
      );
    }
    return BoundaryOk<PackageManifest>(
      PackageManifest.fromTrusted(
        name: _name!,
        mode: _mode!,
        plugins: rawMap.containsKey('plugins')
            ? _plugins!
            : _zorphyDefault_plugins(),
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding PackageManifest',
      );
    }
    final map = <String, Object?>{};
    map['name'] = this.name;
    map['mode'] = this.mode;
    map['plugins'] = this.plugins;
    return map;
  }

  static List<String> _zorphyDefault_plugins() {
    return const [];
  }

  static ZorphyBoundaryResult<PackageManifest> fromJson(
    Map<String, dynamic> json,
  ) {
    return PackageManifest.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [PackageManifest].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<PackageManifest, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      namePointer => ZorphyLens<PackageManifest, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      modePointer => ZorphyLens<PackageManifest, Object?>(
        path: modePointer,
        get: (root) => root.mode,
        set: (root, value) => root.copyWith(mode: value as String),
      ),
      pluginsPointer => ZorphyLens<PackageManifest, Object?>(
        path: pluginsPointer,
        get: (root) => root.plugins,
        set: (root, value) => root.copyWith(plugins: value as List<String>),
      ),
      _ => null,
    };
  }
}

abstract interface class PackageManifestCopyWith {
  PackageManifest call({String? name, String? mode, List<String>? plugins});
}

final class _PackageManifestCopyWith implements PackageManifestCopyWith {
  const _PackageManifestCopyWith(this._value);

  final PackageManifest _value;

  @override
  PackageManifest call({Object? name, Object? mode, Object? plugins}) {
    _value;
    return PackageManifest.fromTrusted(
      name: name == null ? _value.name : name as String,
      mode: mode == null ? _value.mode : mode as String,
      plugins: plugins == null ? _value.plugins : plugins as List<String>,
    );
  }
}

class PackageManifestMockData {
  PackageManifestMockData._();

  static PackageManifest single({int seed = 0, int depth = 0}) {
    return PackageManifest.fromTrusted(
      name: 'name-${seed}',
      mode: 'mode-${seed}',
      plugins: ['plugins-${seed}'],
    );
  }

  static PackageManifest? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<PackageManifest> list({int count = 10}) {
    return List<PackageManifest>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class PackageManifestWireFixtures {
  PackageManifestWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return PackageManifestMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('mode'));
    maps.add(Map<String, Object?>.of(base)..['mode'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['plugins'] = 'not-a-list');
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

/// Typed lenses over [PackageManifest] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `PackageManifest.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class PackageManifestLenses {
  const PackageManifestLenses();

  ZorphyLens<PackageManifest, String> get name =>
      const ZorphyLens<PackageManifest, String>(
        path: PackageManifest.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(PackageManifest root) => root.name;

  static PackageManifest _setName(PackageManifest root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<PackageManifest, String> get mode =>
      const ZorphyLens<PackageManifest, String>(
        path: PackageManifest.modePointer,
        get: _getMode,
        set: _setMode,
      );

  static String _getMode(PackageManifest root) => root.mode;

  static PackageManifest _setMode(PackageManifest root, String value) =>
      root.copyWith(mode: value);

  ZorphyLens<PackageManifest, List<String>> get plugins =>
      const ZorphyLens<PackageManifest, List<String>>(
        path: PackageManifest.pluginsPointer,
        get: _getPlugins,
        set: _setPlugins,
      );

  static List<String> _getPlugins(PackageManifest root) => root.plugins;

  static PackageManifest _setPlugins(
    PackageManifest root,
    List<String> value,
  ) => root.copyWith(plugins: value);
}

/// Typed field descriptors over [PackageManifest] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `PackageManifestFields.all`.
abstract final class PackageManifestFields {
  static const ZorphyField<PackageManifest, String> name =
      ZorphyField<PackageManifest, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: PackageManifest.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<PackageManifest, String> mode =
      ZorphyField<PackageManifest, String>(
        name: 'mode',
        jsonKey: 'mode',
        pointer: PackageManifest.modePointer,
        get: _getMode,
        set: _setMode,
      );

  static const ZorphyField<PackageManifest, List<String>> plugins =
      ZorphyField<PackageManifest, List<String>>(
        name: 'plugins',
        jsonKey: 'plugins',
        pointer: PackageManifest.pluginsPointer,
        get: _getPlugins,
        set: _setPlugins,
      );

  static final List<ZorphyField<PackageManifest, Object?>> all =
      List.unmodifiable([name.asObject, mode.asObject, plugins.asObject]);

  static String _getName(PackageManifest root) => root.name;

  static PackageManifest _setName(PackageManifest root, String value) =>
      root.copyWith(name: value);

  static String _getMode(PackageManifest root) => root.mode;

  static PackageManifest _setMode(PackageManifest root, String value) =>
      root.copyWith(mode: value);

  static List<String> _getPlugins(PackageManifest root) => root.plugins;

  static PackageManifest _setPlugins(
    PackageManifest root,
    List<String> value,
  ) => root.copyWith(plugins: value);
}

/// The reflection-free value descriptor for [PackageManifest] (arrrrny/zorphy#1167).
final class _PackageManifestDescriptor
    implements ZorphyValueDescriptor<PackageManifest> {
  const _PackageManifestDescriptor._();

  static final List<ZorphyDescriptorField<PackageManifest, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<PackageManifest, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<PackageManifest, Object?>(
      'mode',
      (entity) => entity.mode,
      (entity, value) => entity.copyWith(mode: value as String),
    )),
    (ZorphyDescriptorField<PackageManifest, Object?>(
      'plugins',
      (entity) => entity.plugins,
      (entity, value) => entity.copyWith(plugins: value as List<String>),
    )),
  ];

  static final List<String> _descriptorPointers = [
    PackageManifest.namePointer,
    PackageManifest.modePointer,
    PackageManifest.pluginsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    PackageManifest.namePointer,
    PackageManifest.modePointer,
    PackageManifest.pluginsPointer,
  ];

  String get typeName {
    return 'PackageManifest';
  }

  List<ZorphyDescriptorField<PackageManifest, Object?>> get fields {
    return [
      ZorphyDescriptorField<PackageManifest, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<PackageManifest, Object?>(
        'mode',
        (entity) => entity.mode,
        (entity, value) => entity.copyWith(mode: value as String),
      ),
      ZorphyDescriptorField<PackageManifest, Object?>(
        'plugins',
        (entity) => entity.plugins,
        (entity, value) => entity.copyWith(plugins: value as List<String>),
      ),
    ];
  }

  Map<String, Object?> toWire(PackageManifest entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<PackageManifest> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return PackageManifest.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<PackageManifest, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<PackageManifest, Object?>? _descriptorByPointer(
    String pointer,
  ) {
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
