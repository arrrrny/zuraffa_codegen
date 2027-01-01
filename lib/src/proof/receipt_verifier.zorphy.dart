// dart format width=80
part of 'receipt_verifier.dart';

// ignore_for_file: type=lint
final class ReceiptCheck
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const ReceiptCheck({
    required this.artifact,
    required this.ok,
    required this.reason,
  });

  const ReceiptCheck.fromTrusted({
    required this.artifact,
    required this.ok,
    required this.reason,
  });

  final String artifact;

  final bool ok;

  final String reason;

  static const ReceiptCheckLenses lenses = ReceiptCheckLenses();

  static const ZorphyValueDescriptor<ReceiptCheck> descriptor =
      _ReceiptCheckDescriptor._();

  static const String artifactPointer = '/artifact';

  static const String okPointer = '/ok';

  static const String reasonPointer = '/reason';

  ReceiptCheckCopyWith get copyWith => _ReceiptCheckCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ReceiptCheck &&
        this.artifact == other.artifact &&
        this.ok == other.ok &&
        this.reason == other.reason;
  }

  @override
  int get hashCode => Object.hashAll([artifact, ok, reason]);

  @override
  String toString() =>
      'ReceiptCheck(artifact: ${artifact}, ok: ${ok}, reason: ${reason})';

  static ZorphyBoundaryResult<ReceiptCheck> fromWire(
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
      return BoundaryErr<ReceiptCheck>(
        targetType: 'ReceiptCheck',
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
        if (!<String>{'artifact', 'ok', 'reason'}.contains(key)) {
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
    final Object? raw_ok = rawMap['ok'];
    final bool? _ok = _boundaryAs<bool>(raw_ok, okPointer, violations);
    final Object? raw_reason = rawMap['reason'];
    final String? _reason = _boundaryAs<String>(
      raw_reason,
      reasonPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<ReceiptCheck>(
        targetType: 'ReceiptCheck',
        violations: violations,
      );
    }
    return BoundaryOk<ReceiptCheck>(
      ReceiptCheck.fromTrusted(
        artifact: _artifact!,
        ok: _ok!,
        reason: _reason!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ReceiptCheck',
      );
    }
    final map = <String, Object?>{};
    map['artifact'] = this.artifact;
    map['ok'] = this.ok;
    map['reason'] = this.reason;
    return map;
  }

  static ZorphyBoundaryResult<ReceiptCheck> fromJson(
    Map<String, dynamic> json,
  ) {
    return ReceiptCheck.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ReceiptCheck].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ReceiptCheck, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      artifactPointer => ZorphyLens<ReceiptCheck, Object?>(
        path: artifactPointer,
        get: (root) => root.artifact,
        set: (root, value) => root.copyWith(artifact: value as String),
      ),
      okPointer => ZorphyLens<ReceiptCheck, Object?>(
        path: okPointer,
        get: (root) => root.ok,
        set: (root, value) => root.copyWith(ok: value as bool),
      ),
      reasonPointer => ZorphyLens<ReceiptCheck, Object?>(
        path: reasonPointer,
        get: (root) => root.reason,
        set: (root, value) => root.copyWith(reason: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class ReceiptCheckCopyWith {
  ReceiptCheck call({String? artifact, bool? ok, String? reason});
}

final class _ReceiptCheckCopyWith implements ReceiptCheckCopyWith {
  const _ReceiptCheckCopyWith(this._value);

  final ReceiptCheck _value;

  @override
  ReceiptCheck call({Object? artifact, Object? ok, Object? reason}) {
    _value;
    return ReceiptCheck.fromTrusted(
      artifact: artifact == null ? _value.artifact : artifact as String,
      ok: ok == null ? _value.ok : ok as bool,
      reason: reason == null ? _value.reason : reason as String,
    );
  }
}

class ReceiptCheckMockData {
  ReceiptCheckMockData._();

  static ReceiptCheck single({int seed = 0, int depth = 0}) {
    return ReceiptCheck.fromTrusted(
      artifact: 'artifact-${seed}',
      ok: seed.isEven,
      reason: 'reason-${seed}',
    );
  }

  static ReceiptCheck? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ReceiptCheck> list({int count = 10}) {
    return List<ReceiptCheck>.generate(count, (index) => single(seed: index));
  }
}

class ReceiptCheckWireFixtures {
  ReceiptCheckWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ReceiptCheckMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('artifact'));
    maps.add(Map<String, Object?>.of(base)..['artifact'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('ok'));
    maps.add(Map<String, Object?>.of(base)..['ok'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..remove('reason'));
    maps.add(Map<String, Object?>.of(base)..['reason'] = 12345);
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

/// Typed lenses over [ReceiptCheck] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ReceiptCheck.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ReceiptCheckLenses {
  const ReceiptCheckLenses();

  ZorphyLens<ReceiptCheck, String> get artifact =>
      const ZorphyLens<ReceiptCheck, String>(
        path: ReceiptCheck.artifactPointer,
        get: _getArtifact,
        set: _setArtifact,
      );

  static String _getArtifact(ReceiptCheck root) => root.artifact;

  static ReceiptCheck _setArtifact(ReceiptCheck root, String value) =>
      root.copyWith(artifact: value);

  ZorphyLens<ReceiptCheck, bool> get ok => const ZorphyLens<ReceiptCheck, bool>(
    path: ReceiptCheck.okPointer,
    get: _getOk,
    set: _setOk,
  );

  static bool _getOk(ReceiptCheck root) => root.ok;

  static ReceiptCheck _setOk(ReceiptCheck root, bool value) =>
      root.copyWith(ok: value);

  ZorphyLens<ReceiptCheck, String> get reason =>
      const ZorphyLens<ReceiptCheck, String>(
        path: ReceiptCheck.reasonPointer,
        get: _getReason,
        set: _setReason,
      );

  static String _getReason(ReceiptCheck root) => root.reason;

  static ReceiptCheck _setReason(ReceiptCheck root, String value) =>
      root.copyWith(reason: value);
}

/// Typed field descriptors over [ReceiptCheck] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ReceiptCheckFields.all`.
abstract final class ReceiptCheckFields {
  static const ZorphyField<ReceiptCheck, String> artifact =
      ZorphyField<ReceiptCheck, String>(
        name: 'artifact',
        jsonKey: 'artifact',
        pointer: ReceiptCheck.artifactPointer,
        get: _getArtifact,
        set: _setArtifact,
      );

  static const ZorphyField<ReceiptCheck, bool> ok =
      ZorphyField<ReceiptCheck, bool>(
        name: 'ok',
        jsonKey: 'ok',
        pointer: ReceiptCheck.okPointer,
        get: _getOk,
        set: _setOk,
      );

  static const ZorphyField<ReceiptCheck, String> reason =
      ZorphyField<ReceiptCheck, String>(
        name: 'reason',
        jsonKey: 'reason',
        pointer: ReceiptCheck.reasonPointer,
        get: _getReason,
        set: _setReason,
      );

  static final List<ZorphyField<ReceiptCheck, Object?>> all = List.unmodifiable(
    [artifact.asObject, ok.asObject, reason.asObject],
  );

  static String _getArtifact(ReceiptCheck root) => root.artifact;

  static ReceiptCheck _setArtifact(ReceiptCheck root, String value) =>
      root.copyWith(artifact: value);

  static bool _getOk(ReceiptCheck root) => root.ok;

  static ReceiptCheck _setOk(ReceiptCheck root, bool value) =>
      root.copyWith(ok: value);

  static String _getReason(ReceiptCheck root) => root.reason;

  static ReceiptCheck _setReason(ReceiptCheck root, String value) =>
      root.copyWith(reason: value);
}

/// The reflection-free value descriptor for [ReceiptCheck] (arrrrny/zorphy#1167).
final class _ReceiptCheckDescriptor
    implements ZorphyValueDescriptor<ReceiptCheck> {
  const _ReceiptCheckDescriptor._();

  static final List<ZorphyDescriptorField<ReceiptCheck, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ReceiptCheck, Object?>(
      'artifact',
      (entity) => entity.artifact,
      (entity, value) => entity.copyWith(artifact: value as String),
    )),
    (ZorphyDescriptorField<ReceiptCheck, Object?>(
      'ok',
      (entity) => entity.ok,
      (entity, value) => entity.copyWith(ok: value as bool),
    )),
    (ZorphyDescriptorField<ReceiptCheck, Object?>(
      'reason',
      (entity) => entity.reason,
      (entity, value) => entity.copyWith(reason: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ReceiptCheck.artifactPointer,
    ReceiptCheck.okPointer,
    ReceiptCheck.reasonPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ReceiptCheck.artifactPointer,
    ReceiptCheck.okPointer,
    ReceiptCheck.reasonPointer,
  ];

  String get typeName {
    return 'ReceiptCheck';
  }

  List<ZorphyDescriptorField<ReceiptCheck, Object?>> get fields {
    return [
      ZorphyDescriptorField<ReceiptCheck, Object?>(
        'artifact',
        (entity) => entity.artifact,
        (entity, value) => entity.copyWith(artifact: value as String),
      ),
      ZorphyDescriptorField<ReceiptCheck, Object?>(
        'ok',
        (entity) => entity.ok,
        (entity, value) => entity.copyWith(ok: value as bool),
      ),
      ZorphyDescriptorField<ReceiptCheck, Object?>(
        'reason',
        (entity) => entity.reason,
        (entity, value) => entity.copyWith(reason: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(ReceiptCheck entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ReceiptCheck> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ReceiptCheck.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ReceiptCheck, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<ReceiptCheck, Object?>? _descriptorByPointer(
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
