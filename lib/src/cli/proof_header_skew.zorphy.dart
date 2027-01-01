// dart format width=80
part of 'proof_header_skew.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class ProofHeaderSkew
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const ProofHeaderSkew({required this.path, required this.headerVersion});

  const ProofHeaderSkew.fromTrusted({
    required this.path,
    required this.headerVersion,
  });

  final String path;

  final String headerVersion;

  static const ProofHeaderSkewLenses lenses = ProofHeaderSkewLenses();

  static const ZorphyValueDescriptor<ProofHeaderSkew> descriptor =
      _ProofHeaderSkewDescriptor._();

  static const String pathPointer = '/path';

  static const String headerVersionPointer = '/headerVersion';

  ProofHeaderSkewCopyWith get copyWith => _ProofHeaderSkewCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProofHeaderSkew &&
        this.path == other.path &&
        this.headerVersion == other.headerVersion;
  }

  @override
  int get hashCode => Object.hashAll([path, headerVersion]);

  @override
  String toString() =>
      'ProofHeaderSkew(path: ${path}, headerVersion: ${headerVersion})';

  static ZorphyBoundaryResult<ProofHeaderSkew> fromWire(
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
      return BoundaryErr<ProofHeaderSkew>(
        targetType: 'ProofHeaderSkew',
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
        if (!<String>{'path', 'headerVersion'}.contains(key)) {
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
    final Object? raw_headerVersion = rawMap['headerVersion'];
    final String? _headerVersion = _boundaryAs<String>(
      raw_headerVersion,
      headerVersionPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<ProofHeaderSkew>(
        targetType: 'ProofHeaderSkew',
        violations: violations,
      );
    }
    return BoundaryOk<ProofHeaderSkew>(
      ProofHeaderSkew.fromTrusted(path: _path!, headerVersion: _headerVersion!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ProofHeaderSkew',
      );
    }
    final map = <String, Object?>{};
    map['path'] = this.path;
    map['headerVersion'] = this.headerVersion;
    return map;
  }

  static ZorphyBoundaryResult<ProofHeaderSkew> fromJson(
    Map<String, dynamic> json,
  ) {
    return ProofHeaderSkew.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ProofHeaderSkew].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ProofHeaderSkew, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      pathPointer => ZorphyLens<ProofHeaderSkew, Object?>(
        path: pathPointer,
        get: (root) => root.path,
        set: (root, value) => root.copyWith(path: value as String),
      ),
      headerVersionPointer => ZorphyLens<ProofHeaderSkew, Object?>(
        path: headerVersionPointer,
        get: (root) => root.headerVersion,
        set: (root, value) => root.copyWith(headerVersion: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class ProofHeaderSkewCopyWith {
  ProofHeaderSkew call({String? path, String? headerVersion});
}

final class _ProofHeaderSkewCopyWith implements ProofHeaderSkewCopyWith {
  const _ProofHeaderSkewCopyWith(this._value);

  final ProofHeaderSkew _value;

  @override
  ProofHeaderSkew call({Object? path, Object? headerVersion}) {
    _value;
    return ProofHeaderSkew.fromTrusted(
      path: path == null ? _value.path : path as String,
      headerVersion: headerVersion == null
          ? _value.headerVersion
          : headerVersion as String,
    );
  }
}

class ProofHeaderSkewMockData {
  ProofHeaderSkewMockData._();

  static ProofHeaderSkew single({int seed = 0, int depth = 0}) {
    return ProofHeaderSkew.fromTrusted(
      path: 'path-${seed}',
      headerVersion: 'headerversion-${seed}',
    );
  }

  static ProofHeaderSkew? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ProofHeaderSkew> list({int count = 10}) {
    return List<ProofHeaderSkew>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ProofHeaderSkewWireFixtures {
  ProofHeaderSkewWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ProofHeaderSkewMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('path'));
    maps.add(Map<String, Object?>.of(base)..['path'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('headerVersion'));
    maps.add(Map<String, Object?>.of(base)..['headerVersion'] = 12345);
    return maps;
  }
}

final class ProofHeaderSkewReport
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const ProofHeaderSkewReport({
    required this.generatedPaths,
    required this.lockedVersion,
    required this.skews,
  });

  ProofHeaderSkewReport.fromTrusted({
    required List<String> generatedPaths,
    this.lockedVersion,
    required List<ProofHeaderSkew> skews,
  }) : generatedPaths = List<String>.unmodifiable(generatedPaths),
       skews = List<ProofHeaderSkew>.unmodifiable(skews);

  final List<String> generatedPaths;

  final String? lockedVersion;

  final List<ProofHeaderSkew> skews;

  static const ProofHeaderSkewReportLenses lenses =
      ProofHeaderSkewReportLenses();

  static const ZorphyValueDescriptor<ProofHeaderSkewReport> descriptor =
      _ProofHeaderSkewReportDescriptor._();

  static const String generatedPathsPointer = '/generatedPaths';

  static const String lockedVersionPointer = '/lockedVersion';

  static const String skewsPointer = '/skews';

  ProofHeaderSkewReportCopyWith get copyWith =>
      _ProofHeaderSkewReportCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProofHeaderSkewReport &&
        ZorphyCollections.equals(this.generatedPaths, other.generatedPaths) &&
        this.lockedVersion == other.lockedVersion &&
        ZorphyCollections.equals(this.skews, other.skews);
  }

  @override
  int get hashCode => Object.hashAll([
    ZorphyCollections.hash(generatedPaths),
    lockedVersion,
    ZorphyCollections.hash(skews),
  ]);

  @override
  String toString() =>
      'ProofHeaderSkewReport(generatedPaths: ${generatedPaths}, lockedVersion: ${lockedVersion}, skews: ${skews})';

  static ZorphyBoundaryResult<ProofHeaderSkewReport> fromWire(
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
      return BoundaryErr<ProofHeaderSkewReport>(
        targetType: 'ProofHeaderSkewReport',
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
        if (!<String>{
          'generatedPaths',
          'lockedVersion',
          'skews',
        }.contains(key)) {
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
    final Object? raw_generatedPaths = rawMap['generatedPaths'];
    List<String>? _generatedPaths;
    final list_generatedPaths = _boundaryList(
      raw_generatedPaths,
      generatedPathsPointer,
      violations,
    );
    if (list_generatedPaths != null) {
      final decoded_generatedPaths = <String>[];
      for (var i = 0; i < list_generatedPaths.length; i++) {
        final path_generatedPaths = generatedPathsPointer + '[$i]';
        final element_generatedPaths = _boundaryAs<String>(
          list_generatedPaths[i],
          path_generatedPaths,
          violations,
        );
        if (element_generatedPaths != null) {
          decoded_generatedPaths.add(element_generatedPaths);
        }
      }
      _generatedPaths = decoded_generatedPaths;
    }
    final Object? raw_lockedVersion = rawMap['lockedVersion'];
    String? _lockedVersion;
    if (raw_lockedVersion != null) {
      _lockedVersion = _boundaryAs<String>(
        raw_lockedVersion,
        lockedVersionPointer,
        violations,
      );
    }
    final Object? raw_skews = rawMap['skews'];
    List<ProofHeaderSkew>? _skews;
    final list_skews = _boundaryList(raw_skews, skewsPointer, violations);
    if (list_skews != null) {
      final decoded_skews = <ProofHeaderSkew>[];
      for (var i = 0; i < list_skews.length; i++) {
        final path_skews = skewsPointer + '[$i]';
        final element_skews = _boundaryObject(
          list_skews[i],
          path_skews,
          violations,
        );
        if (element_skews != null) {
          ProofHeaderSkew.fromWire(
            element_skews,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_skews.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_skews),
            ),
          );
        }
      }
      _skews = decoded_skews;
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ProofHeaderSkewReport>(
        targetType: 'ProofHeaderSkewReport',
        violations: violations,
      );
    }
    return BoundaryOk<ProofHeaderSkewReport>(
      ProofHeaderSkewReport.fromTrusted(
        generatedPaths: _generatedPaths!,
        lockedVersion: _lockedVersion,
        skews: _skews!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ProofHeaderSkewReport',
      );
    }
    final map = <String, Object?>{};
    map['generatedPaths'] = this.generatedPaths;
    final _lockedVersion = this.lockedVersion;
    if (_lockedVersion != null) {
      map['lockedVersion'] = _lockedVersion;
    }
    map['skews'] = this.skews
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    return map;
  }

  static ZorphyBoundaryResult<ProofHeaderSkewReport> fromJson(
    Map<String, dynamic> json,
  ) {
    return ProofHeaderSkewReport.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ProofHeaderSkewReport].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ProofHeaderSkewReport, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      generatedPathsPointer => ZorphyLens<ProofHeaderSkewReport, Object?>(
        path: generatedPathsPointer,
        get: (root) => root.generatedPaths,
        set: (root, value) =>
            root.copyWith(generatedPaths: value as List<String>),
      ),
      lockedVersionPointer => ZorphyLens<ProofHeaderSkewReport, Object?>(
        path: lockedVersionPointer,
        get: (root) => root.lockedVersion,
        set: (root, value) => root.copyWith(lockedVersion: value as String?),
      ),
      skewsPointer => ZorphyLens<ProofHeaderSkewReport, Object?>(
        path: skewsPointer,
        get: (root) => root.skews,
        set: (root, value) =>
            root.copyWith(skews: value as List<ProofHeaderSkew>),
      ),
      _ => null,
    };
  }
}

abstract interface class ProofHeaderSkewReportCopyWith {
  ProofHeaderSkewReport call({
    List<String>? generatedPaths,
    Object? lockedVersion = _sentinel,
    List<ProofHeaderSkew>? skews,
  });
}

final class _ProofHeaderSkewReportCopyWith
    implements ProofHeaderSkewReportCopyWith {
  const _ProofHeaderSkewReportCopyWith(this._value);

  final ProofHeaderSkewReport _value;

  @override
  ProofHeaderSkewReport call({
    Object? generatedPaths,
    Object? lockedVersion = _sentinel,
    Object? skews,
  }) {
    _value;
    return ProofHeaderSkewReport.fromTrusted(
      generatedPaths: generatedPaths == null
          ? _value.generatedPaths
          : generatedPaths as List<String>,
      lockedVersion: _zorphyCopyWithIdentical(lockedVersion, _sentinel)
          ? _value.lockedVersion
          : lockedVersion as String?,
      skews: skews == null ? _value.skews : skews as List<ProofHeaderSkew>,
    );
  }
}

class ProofHeaderSkewReportMockData {
  ProofHeaderSkewReportMockData._();

  static ProofHeaderSkewReport single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ProofHeaderSkewReportMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ProofHeaderSkewReport.fromTrusted(
      generatedPaths: ['generatedpaths-${seed}'],
      lockedVersion: 'lockedversion-${seed}',
      skews: [
        ?ProofHeaderSkewMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
    );
  }

  static ProofHeaderSkewReport? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ProofHeaderSkewReport> list({int count = 10}) {
    return List<ProofHeaderSkewReport>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ProofHeaderSkewReportWireFixtures {
  ProofHeaderSkewReportWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ProofHeaderSkewReportMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('generatedPaths'));
    maps.add(Map<String, Object?>.of(base)..['generatedPaths'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..['lockedVersion'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('skews'));
    maps.add(Map<String, Object?>.of(base)..['skews'] = 'not-a-list');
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

/// Typed lenses over [ProofHeaderSkew] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ProofHeaderSkew.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ProofHeaderSkewLenses {
  const ProofHeaderSkewLenses();

  ZorphyLens<ProofHeaderSkew, String> get path =>
      const ZorphyLens<ProofHeaderSkew, String>(
        path: ProofHeaderSkew.pathPointer,
        get: _getPath,
        set: _setPath,
      );

  static String _getPath(ProofHeaderSkew root) => root.path;

  static ProofHeaderSkew _setPath(ProofHeaderSkew root, String value) =>
      root.copyWith(path: value);

  ZorphyLens<ProofHeaderSkew, String> get headerVersion =>
      const ZorphyLens<ProofHeaderSkew, String>(
        path: ProofHeaderSkew.headerVersionPointer,
        get: _getHeaderVersion,
        set: _setHeaderVersion,
      );

  static String _getHeaderVersion(ProofHeaderSkew root) => root.headerVersion;

  static ProofHeaderSkew _setHeaderVersion(
    ProofHeaderSkew root,
    String value,
  ) => root.copyWith(headerVersion: value);
}

/// Typed lenses over [ProofHeaderSkewReport] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ProofHeaderSkewReport.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ProofHeaderSkewReportLenses {
  const ProofHeaderSkewReportLenses();

  ZorphyLens<ProofHeaderSkewReport, List<String>> get generatedPaths =>
      const ZorphyLens<ProofHeaderSkewReport, List<String>>(
        path: ProofHeaderSkewReport.generatedPathsPointer,
        get: _getGeneratedPaths,
        set: _setGeneratedPaths,
      );

  static List<String> _getGeneratedPaths(ProofHeaderSkewReport root) =>
      root.generatedPaths;

  static ProofHeaderSkewReport _setGeneratedPaths(
    ProofHeaderSkewReport root,
    List<String> value,
  ) => root.copyWith(generatedPaths: value);

  ZorphyLens<ProofHeaderSkewReport, String?> get lockedVersion =>
      const ZorphyLens<ProofHeaderSkewReport, String?>(
        path: ProofHeaderSkewReport.lockedVersionPointer,
        get: _getLockedVersion,
        set: _setLockedVersion,
      );

  static String? _getLockedVersion(ProofHeaderSkewReport root) =>
      root.lockedVersion;

  static ProofHeaderSkewReport _setLockedVersion(
    ProofHeaderSkewReport root,
    String? value,
  ) => root.copyWith(lockedVersion: value);

  ZorphyLens<ProofHeaderSkewReport, List<ProofHeaderSkew>> get skews =>
      const ZorphyLens<ProofHeaderSkewReport, List<ProofHeaderSkew>>(
        path: ProofHeaderSkewReport.skewsPointer,
        get: _getSkews,
        set: _setSkews,
      );

  static List<ProofHeaderSkew> _getSkews(ProofHeaderSkewReport root) =>
      root.skews;

  static ProofHeaderSkewReport _setSkews(
    ProofHeaderSkewReport root,
    List<ProofHeaderSkew> value,
  ) => root.copyWith(skews: value);
}

/// Typed field descriptors over [ProofHeaderSkew] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ProofHeaderSkewFields.all`.
abstract final class ProofHeaderSkewFields {
  static const ZorphyField<ProofHeaderSkew, String> path =
      ZorphyField<ProofHeaderSkew, String>(
        name: 'path',
        jsonKey: 'path',
        pointer: ProofHeaderSkew.pathPointer,
        get: _getPath,
        set: _setPath,
      );

  static const ZorphyField<ProofHeaderSkew, String> headerVersion =
      ZorphyField<ProofHeaderSkew, String>(
        name: 'headerVersion',
        jsonKey: 'headerVersion',
        pointer: ProofHeaderSkew.headerVersionPointer,
        get: _getHeaderVersion,
        set: _setHeaderVersion,
      );

  static final List<ZorphyField<ProofHeaderSkew, Object?>> all =
      List.unmodifiable([path.asObject, headerVersion.asObject]);

  static String _getPath(ProofHeaderSkew root) => root.path;

  static ProofHeaderSkew _setPath(ProofHeaderSkew root, String value) =>
      root.copyWith(path: value);

  static String _getHeaderVersion(ProofHeaderSkew root) => root.headerVersion;

  static ProofHeaderSkew _setHeaderVersion(
    ProofHeaderSkew root,
    String value,
  ) => root.copyWith(headerVersion: value);
}

/// Typed field descriptors over [ProofHeaderSkewReport] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ProofHeaderSkewReportFields.all`.
abstract final class ProofHeaderSkewReportFields {
  static const ZorphyField<ProofHeaderSkewReport, List<String>> generatedPaths =
      ZorphyField<ProofHeaderSkewReport, List<String>>(
        name: 'generatedPaths',
        jsonKey: 'generatedPaths',
        pointer: ProofHeaderSkewReport.generatedPathsPointer,
        get: _getGeneratedPaths,
        set: _setGeneratedPaths,
      );

  static const ZorphyField<ProofHeaderSkewReport, String?> lockedVersion =
      ZorphyField<ProofHeaderSkewReport, String?>(
        name: 'lockedVersion',
        jsonKey: 'lockedVersion',
        pointer: ProofHeaderSkewReport.lockedVersionPointer,
        get: _getLockedVersion,
        set: _setLockedVersion,
      );

  static const ZorphyField<ProofHeaderSkewReport, List<ProofHeaderSkew>> skews =
      ZorphyField<ProofHeaderSkewReport, List<ProofHeaderSkew>>(
        name: 'skews',
        jsonKey: 'skews',
        pointer: ProofHeaderSkewReport.skewsPointer,
        get: _getSkews,
        set: _setSkews,
      );

  static final List<ZorphyField<ProofHeaderSkewReport, Object?>> all =
      List.unmodifiable([
        generatedPaths.asObject,
        lockedVersion.asObject,
        skews.asObject,
      ]);

  static List<String> _getGeneratedPaths(ProofHeaderSkewReport root) =>
      root.generatedPaths;

  static ProofHeaderSkewReport _setGeneratedPaths(
    ProofHeaderSkewReport root,
    List<String> value,
  ) => root.copyWith(generatedPaths: value);

  static String? _getLockedVersion(ProofHeaderSkewReport root) =>
      root.lockedVersion;

  static ProofHeaderSkewReport _setLockedVersion(
    ProofHeaderSkewReport root,
    String? value,
  ) => root.copyWith(lockedVersion: value);

  static List<ProofHeaderSkew> _getSkews(ProofHeaderSkewReport root) =>
      root.skews;

  static ProofHeaderSkewReport _setSkews(
    ProofHeaderSkewReport root,
    List<ProofHeaderSkew> value,
  ) => root.copyWith(skews: value);
}

/// The reflection-free value descriptor for [ProofHeaderSkew] (arrrrny/zorphy#1167).
final class _ProofHeaderSkewDescriptor
    implements ZorphyValueDescriptor<ProofHeaderSkew> {
  const _ProofHeaderSkewDescriptor._();

  static final List<ZorphyDescriptorField<ProofHeaderSkew, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ProofHeaderSkew, Object?>(
      'path',
      (entity) => entity.path,
      (entity, value) => entity.copyWith(path: value as String),
    )),
    (ZorphyDescriptorField<ProofHeaderSkew, Object?>(
      'headerVersion',
      (entity) => entity.headerVersion,
      (entity, value) => entity.copyWith(headerVersion: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ProofHeaderSkew.pathPointer,
    ProofHeaderSkew.headerVersionPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ProofHeaderSkew.pathPointer,
    ProofHeaderSkew.headerVersionPointer,
  ];

  String get typeName {
    return 'ProofHeaderSkew';
  }

  List<ZorphyDescriptorField<ProofHeaderSkew, Object?>> get fields {
    return [
      ZorphyDescriptorField<ProofHeaderSkew, Object?>(
        'path',
        (entity) => entity.path,
        (entity, value) => entity.copyWith(path: value as String),
      ),
      ZorphyDescriptorField<ProofHeaderSkew, Object?>(
        'headerVersion',
        (entity) => entity.headerVersion,
        (entity, value) => entity.copyWith(headerVersion: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(ProofHeaderSkew entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ProofHeaderSkew> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ProofHeaderSkew.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ProofHeaderSkew, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<ProofHeaderSkew, Object?>? _descriptorByPointer(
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

/// The reflection-free value descriptor for [ProofHeaderSkewReport] (arrrrny/zorphy#1167).
final class _ProofHeaderSkewReportDescriptor
    implements ZorphyValueDescriptor<ProofHeaderSkewReport> {
  const _ProofHeaderSkewReportDescriptor._();

  static final List<ZorphyDescriptorField<ProofHeaderSkewReport, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ProofHeaderSkewReport, Object?>(
      'generatedPaths',
      (entity) => entity.generatedPaths,
      (entity, value) => entity.copyWith(generatedPaths: value as List<String>),
    )),
    (ZorphyDescriptorField<ProofHeaderSkewReport, Object?>(
      'lockedVersion',
      (entity) => entity.lockedVersion,
      (entity, value) => entity.copyWith(lockedVersion: value as String?),
    )),
    (ZorphyDescriptorField<ProofHeaderSkewReport, Object?>(
      'skews',
      (entity) => entity.skews,
      (entity, value) => entity.copyWith(skews: value as List<ProofHeaderSkew>),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ProofHeaderSkewReport.generatedPathsPointer,
    ProofHeaderSkewReport.lockedVersionPointer,
    ProofHeaderSkewReport.skewsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ProofHeaderSkewReport.generatedPathsPointer,
    ProofHeaderSkewReport.lockedVersionPointer,
    ProofHeaderSkewReport.skewsPointer,
  ];

  String get typeName {
    return 'ProofHeaderSkewReport';
  }

  List<ZorphyDescriptorField<ProofHeaderSkewReport, Object?>> get fields {
    return [
      ZorphyDescriptorField<ProofHeaderSkewReport, Object?>(
        'generatedPaths',
        (entity) => entity.generatedPaths,
        (entity, value) =>
            entity.copyWith(generatedPaths: value as List<String>),
      ),
      ZorphyDescriptorField<ProofHeaderSkewReport, Object?>(
        'lockedVersion',
        (entity) => entity.lockedVersion,
        (entity, value) => entity.copyWith(lockedVersion: value as String?),
      ),
      ZorphyDescriptorField<ProofHeaderSkewReport, Object?>(
        'skews',
        (entity) => entity.skews,
        (entity, value) =>
            entity.copyWith(skews: value as List<ProofHeaderSkew>),
      ),
    ];
  }

  Map<String, Object?> toWire(ProofHeaderSkewReport entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ProofHeaderSkewReport> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ProofHeaderSkewReport.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ProofHeaderSkewReport, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<ProofHeaderSkewReport, Object?>?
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
