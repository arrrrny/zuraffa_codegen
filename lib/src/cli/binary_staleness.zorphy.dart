// dart format width=80
part of 'binary_staleness.dart';

// ignore_for_file: type=lint
final class StalenessReport
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const StalenessReport({
    required this.binaryDir,
    required this.buildCommit,
    required this.checkoutRoot,
    required this.checkoutHead,
  });

  const StalenessReport.fromTrusted({
    required this.binaryDir,
    required this.buildCommit,
    required this.checkoutRoot,
    required this.checkoutHead,
  });

  final String binaryDir;

  final String buildCommit;

  final String checkoutRoot;

  final String checkoutHead;

  static const StalenessReportLenses lenses = StalenessReportLenses();

  static const ZorphyValueDescriptor<StalenessReport> descriptor =
      _StalenessReportDescriptor._();

  static const String binaryDirPointer = '/binaryDir';

  static const String buildCommitPointer = '/buildCommit';

  static const String checkoutRootPointer = '/checkoutRoot';

  static const String checkoutHeadPointer = '/checkoutHead';

  StalenessReportCopyWith get copyWith => _StalenessReportCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is StalenessReport &&
        this.binaryDir == other.binaryDir &&
        this.buildCommit == other.buildCommit &&
        this.checkoutRoot == other.checkoutRoot &&
        this.checkoutHead == other.checkoutHead;
  }

  @override
  int get hashCode =>
      Object.hashAll([binaryDir, buildCommit, checkoutRoot, checkoutHead]);

  @override
  String toString() =>
      'StalenessReport(binaryDir: ${binaryDir}, buildCommit: ${buildCommit}, checkoutRoot: ${checkoutRoot}, checkoutHead: ${checkoutHead})';

  static ZorphyBoundaryResult<StalenessReport> fromWire(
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
      return BoundaryErr<StalenessReport>(
        targetType: 'StalenessReport',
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
          'binaryDir',
          'buildCommit',
          'checkoutRoot',
          'checkoutHead',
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
    final Object? raw_binaryDir = rawMap['binaryDir'];
    final String? _binaryDir = _boundaryAs<String>(
      raw_binaryDir,
      binaryDirPointer,
      violations,
    );
    final Object? raw_buildCommit = rawMap['buildCommit'];
    final String? _buildCommit = _boundaryAs<String>(
      raw_buildCommit,
      buildCommitPointer,
      violations,
    );
    final Object? raw_checkoutRoot = rawMap['checkoutRoot'];
    final String? _checkoutRoot = _boundaryAs<String>(
      raw_checkoutRoot,
      checkoutRootPointer,
      violations,
    );
    final Object? raw_checkoutHead = rawMap['checkoutHead'];
    final String? _checkoutHead = _boundaryAs<String>(
      raw_checkoutHead,
      checkoutHeadPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<StalenessReport>(
        targetType: 'StalenessReport',
        violations: violations,
      );
    }
    return BoundaryOk<StalenessReport>(
      StalenessReport.fromTrusted(
        binaryDir: _binaryDir!,
        buildCommit: _buildCommit!,
        checkoutRoot: _checkoutRoot!,
        checkoutHead: _checkoutHead!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding StalenessReport',
      );
    }
    final map = <String, Object?>{};
    map['binaryDir'] = this.binaryDir;
    map['buildCommit'] = this.buildCommit;
    map['checkoutRoot'] = this.checkoutRoot;
    map['checkoutHead'] = this.checkoutHead;
    return map;
  }

  static ZorphyBoundaryResult<StalenessReport> fromJson(
    Map<String, dynamic> json,
  ) {
    return StalenessReport.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [StalenessReport].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<StalenessReport, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      binaryDirPointer => ZorphyLens<StalenessReport, Object?>(
        path: binaryDirPointer,
        get: (root) => root.binaryDir,
        set: (root, value) => root.copyWith(binaryDir: value as String),
      ),
      buildCommitPointer => ZorphyLens<StalenessReport, Object?>(
        path: buildCommitPointer,
        get: (root) => root.buildCommit,
        set: (root, value) => root.copyWith(buildCommit: value as String),
      ),
      checkoutRootPointer => ZorphyLens<StalenessReport, Object?>(
        path: checkoutRootPointer,
        get: (root) => root.checkoutRoot,
        set: (root, value) => root.copyWith(checkoutRoot: value as String),
      ),
      checkoutHeadPointer => ZorphyLens<StalenessReport, Object?>(
        path: checkoutHeadPointer,
        get: (root) => root.checkoutHead,
        set: (root, value) => root.copyWith(checkoutHead: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class StalenessReportCopyWith {
  StalenessReport call({
    String? binaryDir,
    String? buildCommit,
    String? checkoutRoot,
    String? checkoutHead,
  });
}

final class _StalenessReportCopyWith implements StalenessReportCopyWith {
  const _StalenessReportCopyWith(this._value);

  final StalenessReport _value;

  @override
  StalenessReport call({
    Object? binaryDir,
    Object? buildCommit,
    Object? checkoutRoot,
    Object? checkoutHead,
  }) {
    _value;
    return StalenessReport.fromTrusted(
      binaryDir: binaryDir == null ? _value.binaryDir : binaryDir as String,
      buildCommit: buildCommit == null
          ? _value.buildCommit
          : buildCommit as String,
      checkoutRoot: checkoutRoot == null
          ? _value.checkoutRoot
          : checkoutRoot as String,
      checkoutHead: checkoutHead == null
          ? _value.checkoutHead
          : checkoutHead as String,
    );
  }
}

class StalenessReportMockData {
  StalenessReportMockData._();

  static StalenessReport single({int seed = 0, int depth = 0}) {
    return StalenessReport.fromTrusted(
      binaryDir: 'binarydir-${seed}',
      buildCommit: 'buildcommit-${seed}',
      checkoutRoot: 'checkoutroot-${seed}',
      checkoutHead: 'checkouthead-${seed}',
    );
  }

  static StalenessReport? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<StalenessReport> list({int count = 10}) {
    return List<StalenessReport>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class StalenessReportWireFixtures {
  StalenessReportWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return StalenessReportMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('binaryDir'));
    maps.add(Map<String, Object?>.of(base)..['binaryDir'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('buildCommit'));
    maps.add(Map<String, Object?>.of(base)..['buildCommit'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('checkoutRoot'));
    maps.add(Map<String, Object?>.of(base)..['checkoutRoot'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('checkoutHead'));
    maps.add(Map<String, Object?>.of(base)..['checkoutHead'] = 12345);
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

/// Typed lenses over [StalenessReport] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `StalenessReport.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class StalenessReportLenses {
  const StalenessReportLenses();

  ZorphyLens<StalenessReport, String> get binaryDir =>
      const ZorphyLens<StalenessReport, String>(
        path: StalenessReport.binaryDirPointer,
        get: _getBinaryDir,
        set: _setBinaryDir,
      );

  static String _getBinaryDir(StalenessReport root) => root.binaryDir;

  static StalenessReport _setBinaryDir(StalenessReport root, String value) =>
      root.copyWith(binaryDir: value);

  ZorphyLens<StalenessReport, String> get buildCommit =>
      const ZorphyLens<StalenessReport, String>(
        path: StalenessReport.buildCommitPointer,
        get: _getBuildCommit,
        set: _setBuildCommit,
      );

  static String _getBuildCommit(StalenessReport root) => root.buildCommit;

  static StalenessReport _setBuildCommit(StalenessReport root, String value) =>
      root.copyWith(buildCommit: value);

  ZorphyLens<StalenessReport, String> get checkoutRoot =>
      const ZorphyLens<StalenessReport, String>(
        path: StalenessReport.checkoutRootPointer,
        get: _getCheckoutRoot,
        set: _setCheckoutRoot,
      );

  static String _getCheckoutRoot(StalenessReport root) => root.checkoutRoot;

  static StalenessReport _setCheckoutRoot(StalenessReport root, String value) =>
      root.copyWith(checkoutRoot: value);

  ZorphyLens<StalenessReport, String> get checkoutHead =>
      const ZorphyLens<StalenessReport, String>(
        path: StalenessReport.checkoutHeadPointer,
        get: _getCheckoutHead,
        set: _setCheckoutHead,
      );

  static String _getCheckoutHead(StalenessReport root) => root.checkoutHead;

  static StalenessReport _setCheckoutHead(StalenessReport root, String value) =>
      root.copyWith(checkoutHead: value);
}

/// Typed field descriptors over [StalenessReport] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `StalenessReportFields.all`.
abstract final class StalenessReportFields {
  static const ZorphyField<StalenessReport, String> binaryDir =
      ZorphyField<StalenessReport, String>(
        name: 'binaryDir',
        jsonKey: 'binaryDir',
        pointer: StalenessReport.binaryDirPointer,
        get: _getBinaryDir,
        set: _setBinaryDir,
      );

  static const ZorphyField<StalenessReport, String> buildCommit =
      ZorphyField<StalenessReport, String>(
        name: 'buildCommit',
        jsonKey: 'buildCommit',
        pointer: StalenessReport.buildCommitPointer,
        get: _getBuildCommit,
        set: _setBuildCommit,
      );

  static const ZorphyField<StalenessReport, String> checkoutRoot =
      ZorphyField<StalenessReport, String>(
        name: 'checkoutRoot',
        jsonKey: 'checkoutRoot',
        pointer: StalenessReport.checkoutRootPointer,
        get: _getCheckoutRoot,
        set: _setCheckoutRoot,
      );

  static const ZorphyField<StalenessReport, String> checkoutHead =
      ZorphyField<StalenessReport, String>(
        name: 'checkoutHead',
        jsonKey: 'checkoutHead',
        pointer: StalenessReport.checkoutHeadPointer,
        get: _getCheckoutHead,
        set: _setCheckoutHead,
      );

  static final List<ZorphyField<StalenessReport, Object?>> all =
      List.unmodifiable([
        binaryDir.asObject,
        buildCommit.asObject,
        checkoutRoot.asObject,
        checkoutHead.asObject,
      ]);

  static String _getBinaryDir(StalenessReport root) => root.binaryDir;

  static StalenessReport _setBinaryDir(StalenessReport root, String value) =>
      root.copyWith(binaryDir: value);

  static String _getBuildCommit(StalenessReport root) => root.buildCommit;

  static StalenessReport _setBuildCommit(StalenessReport root, String value) =>
      root.copyWith(buildCommit: value);

  static String _getCheckoutRoot(StalenessReport root) => root.checkoutRoot;

  static StalenessReport _setCheckoutRoot(StalenessReport root, String value) =>
      root.copyWith(checkoutRoot: value);

  static String _getCheckoutHead(StalenessReport root) => root.checkoutHead;

  static StalenessReport _setCheckoutHead(StalenessReport root, String value) =>
      root.copyWith(checkoutHead: value);
}

/// The reflection-free value descriptor for [StalenessReport] (arrrrny/zorphy#1167).
final class _StalenessReportDescriptor
    implements ZorphyValueDescriptor<StalenessReport> {
  const _StalenessReportDescriptor._();

  static final List<ZorphyDescriptorField<StalenessReport, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<StalenessReport, Object?>(
      'binaryDir',
      (entity) => entity.binaryDir,
      (entity, value) => entity.copyWith(binaryDir: value as String),
    )),
    (ZorphyDescriptorField<StalenessReport, Object?>(
      'buildCommit',
      (entity) => entity.buildCommit,
      (entity, value) => entity.copyWith(buildCommit: value as String),
    )),
    (ZorphyDescriptorField<StalenessReport, Object?>(
      'checkoutRoot',
      (entity) => entity.checkoutRoot,
      (entity, value) => entity.copyWith(checkoutRoot: value as String),
    )),
    (ZorphyDescriptorField<StalenessReport, Object?>(
      'checkoutHead',
      (entity) => entity.checkoutHead,
      (entity, value) => entity.copyWith(checkoutHead: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    StalenessReport.binaryDirPointer,
    StalenessReport.buildCommitPointer,
    StalenessReport.checkoutRootPointer,
    StalenessReport.checkoutHeadPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    StalenessReport.binaryDirPointer,
    StalenessReport.buildCommitPointer,
    StalenessReport.checkoutRootPointer,
    StalenessReport.checkoutHeadPointer,
  ];

  String get typeName {
    return 'StalenessReport';
  }

  List<ZorphyDescriptorField<StalenessReport, Object?>> get fields {
    return [
      ZorphyDescriptorField<StalenessReport, Object?>(
        'binaryDir',
        (entity) => entity.binaryDir,
        (entity, value) => entity.copyWith(binaryDir: value as String),
      ),
      ZorphyDescriptorField<StalenessReport, Object?>(
        'buildCommit',
        (entity) => entity.buildCommit,
        (entity, value) => entity.copyWith(buildCommit: value as String),
      ),
      ZorphyDescriptorField<StalenessReport, Object?>(
        'checkoutRoot',
        (entity) => entity.checkoutRoot,
        (entity, value) => entity.copyWith(checkoutRoot: value as String),
      ),
      ZorphyDescriptorField<StalenessReport, Object?>(
        'checkoutHead',
        (entity) => entity.checkoutHead,
        (entity, value) => entity.copyWith(checkoutHead: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(StalenessReport entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<StalenessReport> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return StalenessReport.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<StalenessReport, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<StalenessReport, Object?>? _descriptorByPointer(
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
