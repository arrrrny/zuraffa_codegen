// dart format width=80
part of 'path_shadow.dart';

// ignore_for_file: UNNECESSARY_CAST
// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class ShadowFinding implements ZorphyValueBase {
  const ShadowFinding.fromTrusted({
    required this.path,
    this.package,
    this.version,
  });

  final String path;

  final String? package;

  final String? version;

  static const ShadowFindingLenses lenses = ShadowFindingLenses();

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
    final String? _path = _boundaryAs<String>(raw_path, '/path', violations);
    final Object? raw_package = rawMap['package'];
    String? _package;
    if (raw_package != null) {
      _package = _boundaryAs<String>(raw_package, '/package', violations);
    }
    final Object? raw_version = rawMap['version'];
    String? _version;
    if (raw_version != null) {
      _version = _boundaryAs<String>(raw_version, '/version', violations);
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
        'max_depth_exceeded: depth $depth > maxDepth 64 while encoding ShadowFinding',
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
      '/path' => ZorphyLens<ShadowFinding, Object?>(
        path: '/path',
        get: (root) => root.path,
        set: (root, value) => root.copyWith(path: value as String),
      ),
      '/package' => ZorphyLens<ShadowFinding, Object?>(
        path: '/package',
        get: (root) => root.package,
        set: (root, value) => root.copyWith(package: value as String?),
      ),
      '/version' => ZorphyLens<ShadowFinding, Object?>(
        path: '/version',
        get: (root) => root.version,
        set: (root, value) => root.copyWith(version: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class ShadowFindingCopyWith {
  ShadowFinding call({String? path, String? package, String? version});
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

  static ShadowFinding single({int seed = 0}) {
    return ShadowFinding.fromTrusted(
      path: 'path-${seed}',
      package: 'package-${seed}',
      version: 'version-${seed}',
    );
  }

  static List<ShadowFinding> list({int count = 10}) {
    return List<ShadowFinding>.generate(count, (index) => single(seed: index));
  }
}

String _boundaryDescribe(Object? value) {
  if (value == null) return 'null';
  final text = value.toString();
  final clipped = text.length > 60 ? '${text.substring(0, 60)}…' : text;
  return '${value.runtimeType} ("$clipped")';
}

T? _boundaryAs<T>(Object? value, String path, List<FieldViolation> violations) {
  if (value is T) return value;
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
        path: '/path',
        get: _getPath,
        set: _setPath,
      );

  static String _getPath(ShadowFinding root) => root.path;

  static ShadowFinding _setPath(ShadowFinding root, String value) =>
      root.copyWith(path: value);

  ZorphyLens<ShadowFinding, String?> get package =>
      const ZorphyLens<ShadowFinding, String?>(
        path: '/package',
        get: _getPackage,
        set: _setPackage,
      );

  static String? _getPackage(ShadowFinding root) => root.package;

  static ShadowFinding _setPackage(ShadowFinding root, String? value) =>
      root.copyWith(package: value);

  ZorphyLens<ShadowFinding, String?> get version =>
      const ZorphyLens<ShadowFinding, String?>(
        path: '/version',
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
        pointer: '/path',
        get: _getPath,
        set: _setPath,
      );

  static const ZorphyField<ShadowFinding, String?> package =
      ZorphyField<ShadowFinding, String?>(
        name: 'package',
        jsonKey: 'package',
        pointer: '/package',
        get: _getPackage,
        set: _setPackage,
      );

  static const ZorphyField<ShadowFinding, String?> version =
      ZorphyField<ShadowFinding, String?>(
        name: 'version',
        jsonKey: 'version',
        pointer: '/version',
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
