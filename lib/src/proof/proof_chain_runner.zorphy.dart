// dart format width=80
part of 'proof_chain_runner.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class ProofReceipt
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const ProofReceipt({
    required this.artifact,
    required this.sha256,
    required this.version,
    required this.receiptPath,
  });

  const ProofReceipt.fromTrusted({
    required this.artifact,
    required this.sha256,
    this.version,
    required this.receiptPath,
  });

  final String artifact;

  final String sha256;

  final String? version;

  final String receiptPath;

  static const ProofReceiptLenses lenses = ProofReceiptLenses();

  static const ZorphyValueDescriptor<ProofReceipt> descriptor =
      _ProofReceiptDescriptor._();

  static const String artifactPointer = '/artifact';

  static const String sha256Pointer = '/sha256';

  static const String versionPointer = '/version';

  static const String receiptPathPointer = '/receiptPath';

  ProofReceiptCopyWith get copyWith => _ProofReceiptCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProofReceipt &&
        this.artifact == other.artifact &&
        this.sha256 == other.sha256 &&
        this.version == other.version &&
        this.receiptPath == other.receiptPath;
  }

  @override
  int get hashCode => Object.hashAll([artifact, sha256, version, receiptPath]);

  @override
  String toString() =>
      'ProofReceipt(artifact: ${artifact}, sha256: ${sha256}, version: ${version}, receiptPath: ${receiptPath})';

  static ZorphyBoundaryResult<ProofReceipt> fromWire(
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
      return BoundaryErr<ProofReceipt>(
        targetType: 'ProofReceipt',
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
          'artifact',
          'sha256',
          'version',
          'receiptPath',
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
    final Object? raw_artifact = rawMap['artifact'];
    final String? _artifact = _boundaryAs<String>(
      raw_artifact,
      artifactPointer,
      violations,
    );
    final Object? raw_sha256 = rawMap['sha256'];
    final String? _sha256 = _boundaryAs<String>(
      raw_sha256,
      sha256Pointer,
      violations,
    );
    final Object? raw_version = rawMap['version'];
    String? _version;
    if (raw_version != null) {
      _version = _boundaryAs<String>(raw_version, versionPointer, violations);
    }
    final Object? raw_receiptPath = rawMap['receiptPath'];
    final String? _receiptPath = _boundaryAs<String>(
      raw_receiptPath,
      receiptPathPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<ProofReceipt>(
        targetType: 'ProofReceipt',
        violations: violations,
      );
    }
    return BoundaryOk<ProofReceipt>(
      ProofReceipt.fromTrusted(
        artifact: _artifact!,
        sha256: _sha256!,
        version: _version,
        receiptPath: _receiptPath!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ProofReceipt',
      );
    }
    final map = <String, Object?>{};
    map['artifact'] = this.artifact;
    map['sha256'] = this.sha256;
    final _version = this.version;
    if (_version != null) {
      map['version'] = _version;
    }
    map['receiptPath'] = this.receiptPath;
    return map;
  }

  static ZorphyBoundaryResult<ProofReceipt> fromJson(
    Map<String, dynamic> json,
  ) {
    return ProofReceipt.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ProofReceipt].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ProofReceipt, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      artifactPointer => ZorphyLens<ProofReceipt, Object?>(
        path: artifactPointer,
        get: (root) => root.artifact,
        set: (root, value) => root.copyWith(artifact: value as String),
      ),
      sha256Pointer => ZorphyLens<ProofReceipt, Object?>(
        path: sha256Pointer,
        get: (root) => root.sha256,
        set: (root, value) => root.copyWith(sha256: value as String),
      ),
      versionPointer => ZorphyLens<ProofReceipt, Object?>(
        path: versionPointer,
        get: (root) => root.version,
        set: (root, value) => root.copyWith(version: value as String?),
      ),
      receiptPathPointer => ZorphyLens<ProofReceipt, Object?>(
        path: receiptPathPointer,
        get: (root) => root.receiptPath,
        set: (root, value) => root.copyWith(receiptPath: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class ProofReceiptCopyWith {
  ProofReceipt call({
    String? artifact,
    String? sha256,
    Object? version = _sentinel,
    String? receiptPath,
  });
}

final class _ProofReceiptCopyWith implements ProofReceiptCopyWith {
  const _ProofReceiptCopyWith(this._value);

  final ProofReceipt _value;

  @override
  ProofReceipt call({
    Object? artifact,
    Object? sha256,
    Object? version = _sentinel,
    Object? receiptPath,
  }) {
    _value;
    return ProofReceipt.fromTrusted(
      artifact: artifact == null ? _value.artifact : artifact as String,
      sha256: sha256 == null ? _value.sha256 : sha256 as String,
      version: _zorphyCopyWithIdentical(version, _sentinel)
          ? _value.version
          : version as String?,
      receiptPath: receiptPath == null
          ? _value.receiptPath
          : receiptPath as String,
    );
  }
}

class ProofReceiptMockData {
  ProofReceiptMockData._();

  static ProofReceipt single({int seed = 0, int depth = 0}) {
    return ProofReceipt.fromTrusted(
      artifact: 'artifact-${seed}',
      sha256: 'sha256-${seed}',
      version: 'version-${seed}',
      receiptPath: 'receiptpath-${seed}',
    );
  }

  static ProofReceipt? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ProofReceipt> list({int count = 10}) {
    return List<ProofReceipt>.generate(count, (index) => single(seed: index));
  }
}

class ProofReceiptWireFixtures {
  ProofReceiptWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ProofReceiptMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('artifact'));
    maps.add(Map<String, Object?>.of(base)..['artifact'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('sha256'));
    maps.add(Map<String, Object?>.of(base)..['sha256'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['version'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('receiptPath'));
    maps.add(Map<String, Object?>.of(base)..['receiptPath'] = 12345);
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

/// Typed lenses over [ProofReceipt] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ProofReceipt.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ProofReceiptLenses {
  const ProofReceiptLenses();

  ZorphyLens<ProofReceipt, String> get artifact =>
      const ZorphyLens<ProofReceipt, String>(
        path: ProofReceipt.artifactPointer,
        get: _getArtifact,
        set: _setArtifact,
      );

  static String _getArtifact(ProofReceipt root) => root.artifact;

  static ProofReceipt _setArtifact(ProofReceipt root, String value) =>
      root.copyWith(artifact: value);

  ZorphyLens<ProofReceipt, String> get sha256 =>
      const ZorphyLens<ProofReceipt, String>(
        path: ProofReceipt.sha256Pointer,
        get: _getSha256,
        set: _setSha256,
      );

  static String _getSha256(ProofReceipt root) => root.sha256;

  static ProofReceipt _setSha256(ProofReceipt root, String value) =>
      root.copyWith(sha256: value);

  ZorphyLens<ProofReceipt, String?> get version =>
      const ZorphyLens<ProofReceipt, String?>(
        path: ProofReceipt.versionPointer,
        get: _getVersion,
        set: _setVersion,
      );

  static String? _getVersion(ProofReceipt root) => root.version;

  static ProofReceipt _setVersion(ProofReceipt root, String? value) =>
      root.copyWith(version: value);

  ZorphyLens<ProofReceipt, String> get receiptPath =>
      const ZorphyLens<ProofReceipt, String>(
        path: ProofReceipt.receiptPathPointer,
        get: _getReceiptPath,
        set: _setReceiptPath,
      );

  static String _getReceiptPath(ProofReceipt root) => root.receiptPath;

  static ProofReceipt _setReceiptPath(ProofReceipt root, String value) =>
      root.copyWith(receiptPath: value);
}

/// Typed field descriptors over [ProofReceipt] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ProofReceiptFields.all`.
abstract final class ProofReceiptFields {
  static const ZorphyField<ProofReceipt, String> artifact =
      ZorphyField<ProofReceipt, String>(
        name: 'artifact',
        jsonKey: 'artifact',
        pointer: ProofReceipt.artifactPointer,
        get: _getArtifact,
        set: _setArtifact,
      );

  static const ZorphyField<ProofReceipt, String> sha256 =
      ZorphyField<ProofReceipt, String>(
        name: 'sha256',
        jsonKey: 'sha256',
        pointer: ProofReceipt.sha256Pointer,
        get: _getSha256,
        set: _setSha256,
      );

  static const ZorphyField<ProofReceipt, String?> version =
      ZorphyField<ProofReceipt, String?>(
        name: 'version',
        jsonKey: 'version',
        pointer: ProofReceipt.versionPointer,
        get: _getVersion,
        set: _setVersion,
      );

  static const ZorphyField<ProofReceipt, String> receiptPath =
      ZorphyField<ProofReceipt, String>(
        name: 'receiptPath',
        jsonKey: 'receiptPath',
        pointer: ProofReceipt.receiptPathPointer,
        get: _getReceiptPath,
        set: _setReceiptPath,
      );

  static final List<ZorphyField<ProofReceipt, Object?>> all = List.unmodifiable(
    [
      artifact.asObject,
      sha256.asObject,
      version.asObject,
      receiptPath.asObject,
    ],
  );

  static String _getArtifact(ProofReceipt root) => root.artifact;

  static ProofReceipt _setArtifact(ProofReceipt root, String value) =>
      root.copyWith(artifact: value);

  static String _getSha256(ProofReceipt root) => root.sha256;

  static ProofReceipt _setSha256(ProofReceipt root, String value) =>
      root.copyWith(sha256: value);

  static String? _getVersion(ProofReceipt root) => root.version;

  static ProofReceipt _setVersion(ProofReceipt root, String? value) =>
      root.copyWith(version: value);

  static String _getReceiptPath(ProofReceipt root) => root.receiptPath;

  static ProofReceipt _setReceiptPath(ProofReceipt root, String value) =>
      root.copyWith(receiptPath: value);
}

/// The reflection-free value descriptor for [ProofReceipt] (arrrrny/zorphy#1167).
final class _ProofReceiptDescriptor
    implements ZorphyValueDescriptor<ProofReceipt> {
  const _ProofReceiptDescriptor._();

  static final List<ZorphyDescriptorField<ProofReceipt, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ProofReceipt, Object?>(
      'artifact',
      (entity) => entity.artifact,
      (entity, value) => entity.copyWith(artifact: value as String),
    )),
    (ZorphyDescriptorField<ProofReceipt, Object?>(
      'sha256',
      (entity) => entity.sha256,
      (entity, value) => entity.copyWith(sha256: value as String),
    )),
    (ZorphyDescriptorField<ProofReceipt, Object?>(
      'version',
      (entity) => entity.version,
      (entity, value) => entity.copyWith(version: value as String?),
    )),
    (ZorphyDescriptorField<ProofReceipt, Object?>(
      'receiptPath',
      (entity) => entity.receiptPath,
      (entity, value) => entity.copyWith(receiptPath: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ProofReceipt.artifactPointer,
    ProofReceipt.sha256Pointer,
    ProofReceipt.versionPointer,
    ProofReceipt.receiptPathPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ProofReceipt.artifactPointer,
    ProofReceipt.sha256Pointer,
    ProofReceipt.versionPointer,
    ProofReceipt.receiptPathPointer,
  ];

  String get typeName {
    return 'ProofReceipt';
  }

  List<ZorphyDescriptorField<ProofReceipt, Object?>> get fields {
    return [
      ZorphyDescriptorField<ProofReceipt, Object?>(
        'artifact',
        (entity) => entity.artifact,
        (entity, value) => entity.copyWith(artifact: value as String),
      ),
      ZorphyDescriptorField<ProofReceipt, Object?>(
        'sha256',
        (entity) => entity.sha256,
        (entity, value) => entity.copyWith(sha256: value as String),
      ),
      ZorphyDescriptorField<ProofReceipt, Object?>(
        'version',
        (entity) => entity.version,
        (entity, value) => entity.copyWith(version: value as String?),
      ),
      ZorphyDescriptorField<ProofReceipt, Object?>(
        'receiptPath',
        (entity) => entity.receiptPath,
        (entity, value) => entity.copyWith(receiptPath: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(ProofReceipt entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ProofReceipt> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ProofReceipt.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ProofReceipt, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<ProofReceipt, Object?>? _descriptorByPointer(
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
