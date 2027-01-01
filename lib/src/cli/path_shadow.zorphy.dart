// dart format width=80
part of 'path_shadow.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class ShadowFinding
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const ShadowFinding({required this.path, this.package, this.version});

  const ShadowFinding.fromTrusted({
    required this.path,
    this.package,
    this.version,
  });

  final String path;

  final String? package;

  final String? version;

  static const ShadowFindingLenses lenses = ShadowFindingLenses();

  static const ZorphyValueDescriptor<ShadowFinding> descriptor =
      _ShadowFindingDescriptor._();

  static const String pathPointer = '/path';

  static const String packagePointer = '/package';

  static const String versionPointer = '/version';

  ShadowFindingCopyWith get copyWith => _ShadowFindingCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ShadowFinding &&
        this.path == other.path &&
        this.package == other.package &&
        this.version == other.version;
  }

  @override
  int get hashCode => Object.hashAll([path, package, version]);

  @override
  String toString() =>
      'ShadowFinding(path: ${path}, package: ${package}, version: ${version})';

  static ZorphyBoundaryResult<ShadowFinding> fromWire(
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
      return BoundaryErr<ShadowFinding>(
        targetType: 'ShadowFinding',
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
        if (!<String>{'path', 'package', 'version'}.contains(key)) {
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
    final Object? raw_package = rawMap['package'];
    String? _package;
    if (raw_package != null) {
      _package = _boundaryAs<String>(raw_package, packagePointer, violations);
    }
    final Object? raw_version = rawMap['version'];
    String? _version;
    if (raw_version != null) {
      _version = _boundaryAs<String>(raw_version, versionPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ShadowFinding>(
        targetType: 'ShadowFinding',
        violations: violations,
      );
    }
    return BoundaryOk<ShadowFinding>(
      ShadowFinding.fromTrusted(
        path: _path!,
        package: _package,
        version: _version,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ShadowFinding',
      );
    }
    final map = <String, Object?>{};
    map['path'] = this.path;
    final _package = this.package;
    if (_package != null) {
      map['package'] = _package;
    }
    final _version = this.version;
    if (_version != null) {
      map['version'] = _version;
    }
    return map;
  }

  static ZorphyBoundaryResult<ShadowFinding> fromJson(
    Map<String, dynamic> json,
  ) {
    return ShadowFinding.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ShadowFinding].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ShadowFinding, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      pathPointer => ZorphyLens<ShadowFinding, Object?>(
        path: pathPointer,
        get: (root) => root.path,
        set: (root, value) => root.copyWith(path: value as String),
      ),
      packagePointer => ZorphyLens<ShadowFinding, Object?>(
        path: packagePointer,
        get: (root) => root.package,
        set: (root, value) => root.copyWith(package: value as String?),
      ),
      versionPointer => ZorphyLens<ShadowFinding, Object?>(
        path: versionPointer,
        get: (root) => root.version,
        set: (root, value) => root.copyWith(version: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class ShadowFindingCopyWith {
  ShadowFinding call({
    String? path,
    Object? package = _sentinel,
    Object? version = _sentinel,
  });
}

final class _ShadowFindingCopyWith implements ShadowFindingCopyWith {
  const _ShadowFindingCopyWith(this._value);

  final ShadowFinding _value;

  @override
  ShadowFinding call({
    Object? path,
    Object? package = _sentinel,
    Object? version = _sentinel,
  }) {
    _value;
    return ShadowFinding.fromTrusted(
      path: path == null ? _value.path : path as String,
      package: _zorphyCopyWithIdentical(package, _sentinel)
          ? _value.package
          : package as String?,
      version: _zorphyCopyWithIdentical(version, _sentinel)
          ? _value.version
          : version as String?,
    );
  }
}

class ShadowFindingMockData {
  ShadowFindingMockData._();

  static ShadowFinding single({int seed = 0, int depth = 0}) {
    return ShadowFinding.fromTrusted(
      path: 'path-${seed}',
      package: 'package-${seed}',
      version: 'version-${seed}',
    );
  }

  static ShadowFinding? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ShadowFinding> list({int count = 10}) {
    return List<ShadowFinding>.generate(count, (index) => single(seed: index));
  }
}

class ShadowFindingWireFixtures {
  ShadowFindingWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ShadowFindingMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('path'));
    maps.add(Map<String, Object?>.of(base)..['path'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['package'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['version'] = 12345);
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

/// Typed lenses over [ShadowFinding] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ShadowFinding.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ShadowFindingLenses {
  const ShadowFindingLenses();

  ZorphyLens<ShadowFinding, String> get path =>
      const ZorphyLens<ShadowFinding, String>(
        path: ShadowFinding.pathPointer,
        get: _getPath,
        set: _setPath,
      );

  static String _getPath(ShadowFinding root) => root.path;

  static ShadowFinding _setPath(ShadowFinding root, String value) =>
      root.copyWith(path: value);

  ZorphyLens<ShadowFinding, String?> get package =>
      const ZorphyLens<ShadowFinding, String?>(
        path: ShadowFinding.packagePointer,
        get: _getPackage,
        set: _setPackage,
      );

  static String? _getPackage(ShadowFinding root) => root.package;

  static ShadowFinding _setPackage(ShadowFinding root, String? value) =>
      root.copyWith(package: value);

  ZorphyLens<ShadowFinding, String?> get version =>
      const ZorphyLens<ShadowFinding, String?>(
        path: ShadowFinding.versionPointer,
        get: _getVersion,
        set: _setVersion,
      );

  static String? _getVersion(ShadowFinding root) => root.version;

  static ShadowFinding _setVersion(ShadowFinding root, String? value) =>
      root.copyWith(version: value);
}

/// Typed field descriptors over [ShadowFinding] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ShadowFindingFields.all`.
abstract final class ShadowFindingFields {
  static const ZorphyField<ShadowFinding, String> path =
      ZorphyField<ShadowFinding, String>(
        name: 'path',
        jsonKey: 'path',
        pointer: ShadowFinding.pathPointer,
        get: _getPath,
        set: _setPath,
      );

  static const ZorphyField<ShadowFinding, String?> package =
      ZorphyField<ShadowFinding, String?>(
        name: 'package',
        jsonKey: 'package',
        pointer: ShadowFinding.packagePointer,
        get: _getPackage,
        set: _setPackage,
      );

  static const ZorphyField<ShadowFinding, String?> version =
      ZorphyField<ShadowFinding, String?>(
        name: 'version',
        jsonKey: 'version',
        pointer: ShadowFinding.versionPointer,
        get: _getVersion,
        set: _setVersion,
      );

  static final List<ZorphyField<ShadowFinding, Object?>> all =
      List.unmodifiable([path.asObject, package.asObject, version.asObject]);

  static String _getPath(ShadowFinding root) => root.path;

  static ShadowFinding _setPath(ShadowFinding root, String value) =>
      root.copyWith(path: value);

  static String? _getPackage(ShadowFinding root) => root.package;

  static ShadowFinding _setPackage(ShadowFinding root, String? value) =>
      root.copyWith(package: value);

  static String? _getVersion(ShadowFinding root) => root.version;

  static ShadowFinding _setVersion(ShadowFinding root, String? value) =>
      root.copyWith(version: value);
}

/// The reflection-free value descriptor for [ShadowFinding] (arrrrny/zorphy#1167).
final class _ShadowFindingDescriptor
    implements ZorphyValueDescriptor<ShadowFinding> {
  const _ShadowFindingDescriptor._();

  static final List<ZorphyDescriptorField<ShadowFinding, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ShadowFinding, Object?>(
      'path',
      (entity) => entity.path,
      (entity, value) => entity.copyWith(path: value as String),
    )),
    (ZorphyDescriptorField<ShadowFinding, Object?>(
      'package',
      (entity) => entity.package,
      (entity, value) => entity.copyWith(package: value as String?),
    )),
    (ZorphyDescriptorField<ShadowFinding, Object?>(
      'version',
      (entity) => entity.version,
      (entity, value) => entity.copyWith(version: value as String?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ShadowFinding.pathPointer,
    ShadowFinding.packagePointer,
    ShadowFinding.versionPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ShadowFinding.pathPointer,
    ShadowFinding.packagePointer,
    ShadowFinding.versionPointer,
  ];

  String get typeName {
    return 'ShadowFinding';
  }

  List<ZorphyDescriptorField<ShadowFinding, Object?>> get fields {
    return [
      ZorphyDescriptorField<ShadowFinding, Object?>(
        'path',
        (entity) => entity.path,
        (entity, value) => entity.copyWith(path: value as String),
      ),
      ZorphyDescriptorField<ShadowFinding, Object?>(
        'package',
        (entity) => entity.package,
        (entity, value) => entity.copyWith(package: value as String?),
      ),
      ZorphyDescriptorField<ShadowFinding, Object?>(
        'version',
        (entity) => entity.version,
        (entity, value) => entity.copyWith(version: value as String?),
      ),
    ];
  }

  Map<String, Object?> toWire(ShadowFinding entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ShadowFinding> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ShadowFinding.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ShadowFinding, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<ShadowFinding, Object?>? _descriptorByPointer(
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
