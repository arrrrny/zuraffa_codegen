// dart format width=80
part of 'refresh_customer_verification_result.dart';

// ignore_for_file: type=lint
sealed class RefreshCustomerVerificationResult
    implements
        ZorphyUnionBase,
        ZorphyBoundedWireEncodable,
        RefreshCustomerVerificationResultGraphqlWire {
  const RefreshCustomerVerificationResult();

  static const ZorphyValueDescriptor<RefreshCustomerVerificationResult>
  descriptor = _RefreshCustomerVerificationResultDescriptor._();

  static const String nativeAuthStrategyErrorPointer =
      '/nativeAuthStrategyError';

  static const String successPointer = '/success';

  static ZorphyBoundaryResult<RefreshCustomerVerificationResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final Object? tag = raw['kind'];
    if (tag is String) {
      switch (tag) {
        case 'refresh_customer_verification_result_native_auth_strategy_error':
          return RefreshCustomerVerificationResultNativeAuthStrategyError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<RefreshCustomerVerificationResult>>(
            (value) => BoundaryOk<RefreshCustomerVerificationResult>(value),
            (error) => BoundaryErr<RefreshCustomerVerificationResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'refresh_customer_verification_result_success':
          return RefreshCustomerVerificationResultSuccess.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<RefreshCustomerVerificationResult>>(
            (value) => BoundaryOk<RefreshCustomerVerificationResult>(value),
            (error) => BoundaryErr<RefreshCustomerVerificationResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
      }
    }
    return BoundaryErr<RefreshCustomerVerificationResult>(
      targetType: 'RefreshCustomerVerificationResult',
      violations: <FieldViolation>[
        FieldViolation(
          path: '/kind',
          expected: 'String (one of: refresh_customer_verification_result_native_auth_strategy_error, refresh_customer_verification_result_success)',
          actual: _boundaryDescribe(tag),
        ),
      ],
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64});
  static ZorphyBoundaryResult<RefreshCustomerVerificationResult> fromJson(
    Map<String, dynamic> json,
  ) {
    return RefreshCustomerVerificationResult.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RefreshCustomerVerificationResult].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<RefreshCustomerVerificationResult, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      nativeAuthStrategyErrorPointer =>
        ZorphyLens<RefreshCustomerVerificationResult, Object?>(
          path: nativeAuthStrategyErrorPointer,
          get: (root) => switch (root) {
            RefreshCustomerVerificationResultNativeAuthStrategyError _node =>
              _node.nativeAuthStrategyError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            RefreshCustomerVerificationResultNativeAuthStrategyError _node =>
              _node.copyWith(
                nativeAuthStrategyError: value as NativeAuthStrategyError,
              ),
            _ => root,
          },
        ),
      successPointer => ZorphyLens<RefreshCustomerVerificationResult, Object?>(
        path: successPointer,
        get: (root) => switch (root) {
          RefreshCustomerVerificationResultSuccess _node => _node.success,
          _ => null,
        },
        set: (root, value) => switch (root) {
          RefreshCustomerVerificationResultSuccess _node => _node.copyWith(
            success: value as Success,
          ),
          _ => root,
        },
      ),
      _ => null,
    };
  }
}

final class RefreshCustomerVerificationResultNativeAuthStrategyError
    extends RefreshCustomerVerificationResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const RefreshCustomerVerificationResultNativeAuthStrategyError.fromTrusted({
    required this.nativeAuthStrategyError,
  });

  final NativeAuthStrategyError nativeAuthStrategyError;

  static const RefreshCustomerVerificationResultNativeAuthStrategyErrorLenses
  lenses = RefreshCustomerVerificationResultNativeAuthStrategyErrorLenses();

  static const ZorphyValueDescriptor<
    RefreshCustomerVerificationResultNativeAuthStrategyError
  >
  descriptor =
      _RefreshCustomerVerificationResultNativeAuthStrategyErrorDescriptor._();

  static const String nativeAuthStrategyErrorPointer =
      '/nativeAuthStrategyError';

  RefreshCustomerVerificationResultNativeAuthStrategyErrorCopyWith
  get copyWith =>
      _RefreshCustomerVerificationResultNativeAuthStrategyErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RefreshCustomerVerificationResultNativeAuthStrategyError &&
        this.nativeAuthStrategyError == other.nativeAuthStrategyError;
  }

  @override
  int get hashCode => Object.hashAll([nativeAuthStrategyError]);

  @override
  String toString() =>
      'RefreshCustomerVerificationResultNativeAuthStrategyError(nativeAuthStrategyError: ${nativeAuthStrategyError})';

  static ZorphyBoundaryResult<
    RefreshCustomerVerificationResultNativeAuthStrategyError
  >
  fromWire(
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
      return BoundaryErr<
        RefreshCustomerVerificationResultNativeAuthStrategyError
      >(
        targetType: 'RefreshCustomerVerificationResultNativeAuthStrategyError',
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
        if (!<String>{'nativeAuthStrategyError', 'kind'}.contains(key)) {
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
    final Object? raw_nativeAuthStrategyError =
        rawMap['nativeAuthStrategyError'];
    NativeAuthStrategyError? _nativeAuthStrategyError;
    final map_nativeAuthStrategyError = _boundaryObject(
      raw_nativeAuthStrategyError,
      nativeAuthStrategyErrorPointer,
      violations,
    );
    if (map_nativeAuthStrategyError != null) {
      NativeAuthStrategyError.fromWire(
        map_nativeAuthStrategyError,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _nativeAuthStrategyError = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, nativeAuthStrategyErrorPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<
        RefreshCustomerVerificationResultNativeAuthStrategyError
      >(
        targetType: 'RefreshCustomerVerificationResultNativeAuthStrategyError',
        violations: violations,
      );
    }
    return BoundaryOk<RefreshCustomerVerificationResultNativeAuthStrategyError>(
      RefreshCustomerVerificationResultNativeAuthStrategyError.fromTrusted(
        nativeAuthStrategyError: _nativeAuthStrategyError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding RefreshCustomerVerificationResultNativeAuthStrategyError',
      );
    }
    final map = <String, Object?>{
      'kind': 'refresh_customer_verification_result_native_auth_strategy_error',
    };
    map['nativeAuthStrategyError'] = this.nativeAuthStrategyError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<
    RefreshCustomerVerificationResultNativeAuthStrategyError
  >
  fromJson(Map<String, dynamic> json) {
    return RefreshCustomerVerificationResultNativeAuthStrategyError.fromWire(
      json,
    );
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RefreshCustomerVerificationResultNativeAuthStrategyError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    RefreshCustomerVerificationResultNativeAuthStrategyError,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      nativeAuthStrategyErrorPointer =>
        ZorphyLens<
          RefreshCustomerVerificationResultNativeAuthStrategyError,
          Object?
        >(
          path: nativeAuthStrategyErrorPointer,
          get: (root) => root.nativeAuthStrategyError,
          set: (root, value) => root.copyWith(
            nativeAuthStrategyError: value as NativeAuthStrategyError,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class RefreshCustomerVerificationResultNativeAuthStrategyErrorCopyWith {
  RefreshCustomerVerificationResultNativeAuthStrategyError call({
    NativeAuthStrategyError? nativeAuthStrategyError,
  });
}

final class _RefreshCustomerVerificationResultNativeAuthStrategyErrorCopyWith
    implements
        RefreshCustomerVerificationResultNativeAuthStrategyErrorCopyWith {
  const _RefreshCustomerVerificationResultNativeAuthStrategyErrorCopyWith(
    this._value,
  );

  final RefreshCustomerVerificationResultNativeAuthStrategyError _value;

  @override
  RefreshCustomerVerificationResultNativeAuthStrategyError call({
    Object? nativeAuthStrategyError,
  }) {
    _value;
    return RefreshCustomerVerificationResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: nativeAuthStrategyError == null
          ? _value.nativeAuthStrategyError
          : nativeAuthStrategyError as NativeAuthStrategyError,
    );
  }
}

final class RefreshCustomerVerificationResultSuccess
    extends RefreshCustomerVerificationResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const RefreshCustomerVerificationResultSuccess.fromTrusted({
    required this.success,
  });

  final Success success;

  static const RefreshCustomerVerificationResultSuccessLenses lenses =
      RefreshCustomerVerificationResultSuccessLenses();

  static const ZorphyValueDescriptor<RefreshCustomerVerificationResultSuccess>
  descriptor = _RefreshCustomerVerificationResultSuccessDescriptor._();

  static const String successPointer = '/success';

  RefreshCustomerVerificationResultSuccessCopyWith get copyWith =>
      _RefreshCustomerVerificationResultSuccessCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RefreshCustomerVerificationResultSuccess &&
        this.success == other.success;
  }

  @override
  int get hashCode => Object.hashAll([success]);

  @override
  String toString() =>
      'RefreshCustomerVerificationResultSuccess(success: ${success})';

  static ZorphyBoundaryResult<RefreshCustomerVerificationResultSuccess>
  fromWire(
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
      return BoundaryErr<RefreshCustomerVerificationResultSuccess>(
        targetType: 'RefreshCustomerVerificationResultSuccess',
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
        if (!<String>{'success', 'kind'}.contains(key)) {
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
    final Object? raw_success = rawMap['success'];
    Success? _success;
    final map_success = _boundaryObject(
      raw_success,
      successPointer,
      violations,
    );
    if (map_success != null) {
      Success.fromWire(
        map_success,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _success = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, successPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<RefreshCustomerVerificationResultSuccess>(
        targetType: 'RefreshCustomerVerificationResultSuccess',
        violations: violations,
      );
    }
    return BoundaryOk<RefreshCustomerVerificationResultSuccess>(
      RefreshCustomerVerificationResultSuccess.fromTrusted(success: _success!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding RefreshCustomerVerificationResultSuccess',
      );
    }
    final map = <String, Object?>{
      'kind': 'refresh_customer_verification_result_success',
    };
    map['success'] = this.success.toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<RefreshCustomerVerificationResultSuccess>
  fromJson(Map<String, dynamic> json) {
    return RefreshCustomerVerificationResultSuccess.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RefreshCustomerVerificationResultSuccess].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<RefreshCustomerVerificationResultSuccess, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      successPointer =>
        ZorphyLens<RefreshCustomerVerificationResultSuccess, Object?>(
          path: successPointer,
          get: (root) => root.success,
          set: (root, value) => root.copyWith(success: value as Success),
        ),
      _ => null,
    };
  }
}

abstract interface class RefreshCustomerVerificationResultSuccessCopyWith {
  RefreshCustomerVerificationResultSuccess call({Success? success});
}

final class _RefreshCustomerVerificationResultSuccessCopyWith
    implements RefreshCustomerVerificationResultSuccessCopyWith {
  const _RefreshCustomerVerificationResultSuccessCopyWith(this._value);

  final RefreshCustomerVerificationResultSuccess _value;

  @override
  RefreshCustomerVerificationResultSuccess call({Object? success}) {
    _value;
    return RefreshCustomerVerificationResultSuccess.fromTrusted(
      success: success == null ? _value.success : success as Success,
    );
  }
}

class RefreshCustomerVerificationResultMockData {
  RefreshCustomerVerificationResultMockData._();

  static RefreshCustomerVerificationResult single({
    int seed = 0,
    int depth = 0,
  }) {
    return switch (seed % 2) {
      0 =>
        RefreshCustomerVerificationResultNativeAuthStrategyErrorMockData.single(
          seed: seed,
          depth: depth,
        ),
      1 => RefreshCustomerVerificationResultSuccessMockData.single(
        seed: seed,
        depth: depth,
      ),
      _ => throw StateError('seed outside the rotation'),
    };
  }

  static RefreshCustomerVerificationResult? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RefreshCustomerVerificationResult> list({int count = 10}) {
    return List<RefreshCustomerVerificationResult>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class RefreshCustomerVerificationResultWireFixtures {
  RefreshCustomerVerificationResultWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return RefreshCustomerVerificationResultMockData.single(seed: seed)
        .toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(
      Map<String, Object?>.of(base)..remove('kind'),
    ); // missing discriminator
    maps.add(
      Map<String, Object?>.of(base)..['kind'] = '__unknown_discriminator__',
    ); // unknown discriminator
    maps.add(Map<String, Object?>.of(base)..remove('nativeAuthStrategyError'));
    final base1 = validMap(seed: 1);
    maps.add(Map<String, Object?>.of(base1)..remove('success'));
    return maps;
  }
}

class RefreshCustomerVerificationResultNativeAuthStrategyErrorMockData {
  RefreshCustomerVerificationResultNativeAuthStrategyErrorMockData._();

  static RefreshCustomerVerificationResultNativeAuthStrategyError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'RefreshCustomerVerificationResultNativeAuthStrategyErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return RefreshCustomerVerificationResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: NativeAuthStrategyErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static RefreshCustomerVerificationResultNativeAuthStrategyError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RefreshCustomerVerificationResultNativeAuthStrategyError> list({
    int count = 10,
  }) {
    return List<
      RefreshCustomerVerificationResultNativeAuthStrategyError
    >.generate(count, (index) => single(seed: index));
  }
}

class RefreshCustomerVerificationResultNativeAuthStrategyErrorWireFixtures {
  RefreshCustomerVerificationResultNativeAuthStrategyErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return RefreshCustomerVerificationResultNativeAuthStrategyErrorMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('nativeAuthStrategyError'));
    return maps;
  }
}

class RefreshCustomerVerificationResultSuccessMockData {
  RefreshCustomerVerificationResultSuccessMockData._();

  static RefreshCustomerVerificationResultSuccess single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'RefreshCustomerVerificationResultSuccessMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return RefreshCustomerVerificationResultSuccess.fromTrusted(
      success: SuccessMockData.single(seed: seed, depth: depth + 1),
    );
  }

  static RefreshCustomerVerificationResultSuccess? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RefreshCustomerVerificationResultSuccess> list({int count = 10}) {
    return List<RefreshCustomerVerificationResultSuccess>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class RefreshCustomerVerificationResultSuccessWireFixtures {
  RefreshCustomerVerificationResultSuccessWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return RefreshCustomerVerificationResultSuccessMockData.single(seed: seed)
        .toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('success'));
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

/// Typed lenses over [RefreshCustomerVerificationResultNativeAuthStrategyError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `RefreshCustomerVerificationResultNativeAuthStrategyError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RefreshCustomerVerificationResultNativeAuthStrategyErrorLenses {
  const RefreshCustomerVerificationResultNativeAuthStrategyErrorLenses();

  ZorphyLens<
    RefreshCustomerVerificationResultNativeAuthStrategyError,
    NativeAuthStrategyError
  >
  get nativeAuthStrategyError =>
      const ZorphyLens<
        RefreshCustomerVerificationResultNativeAuthStrategyError,
        NativeAuthStrategyError
      >(
        path: RefreshCustomerVerificationResultNativeAuthStrategyError
            .nativeAuthStrategyErrorPointer,
        get: _getNativeAuthStrategyError,
        set: _setNativeAuthStrategyError,
      );

  static NativeAuthStrategyError _getNativeAuthStrategyError(
    RefreshCustomerVerificationResultNativeAuthStrategyError root,
  ) => root.nativeAuthStrategyError;

  static RefreshCustomerVerificationResultNativeAuthStrategyError
  _setNativeAuthStrategyError(
    RefreshCustomerVerificationResultNativeAuthStrategyError root,
    NativeAuthStrategyError value,
  ) => root.copyWith(nativeAuthStrategyError: value);
}

/// Typed lenses over [RefreshCustomerVerificationResultSuccess] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `RefreshCustomerVerificationResultSuccess.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RefreshCustomerVerificationResultSuccessLenses {
  const RefreshCustomerVerificationResultSuccessLenses();

  ZorphyLens<RefreshCustomerVerificationResultSuccess, Success> get success =>
      const ZorphyLens<RefreshCustomerVerificationResultSuccess, Success>(
        path: RefreshCustomerVerificationResultSuccess.successPointer,
        get: _getSuccess,
        set: _setSuccess,
      );

  static Success _getSuccess(RefreshCustomerVerificationResultSuccess root) =>
      root.success;

  static RefreshCustomerVerificationResultSuccess _setSuccess(
    RefreshCustomerVerificationResultSuccess root,
    Success value,
  ) => root.copyWith(success: value);
}

/// Typed field descriptors over [RefreshCustomerVerificationResultNativeAuthStrategyError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RefreshCustomerVerificationResultNativeAuthStrategyErrorFields.all`.
abstract final class RefreshCustomerVerificationResultNativeAuthStrategyErrorFields {
  static const ZorphyField<
    RefreshCustomerVerificationResultNativeAuthStrategyError,
    NativeAuthStrategyError
  >
  nativeAuthStrategyError =
      ZorphyField<
        RefreshCustomerVerificationResultNativeAuthStrategyError,
        NativeAuthStrategyError
      >(
        name: 'nativeAuthStrategyError',
        jsonKey: 'nativeAuthStrategyError',
        pointer: RefreshCustomerVerificationResultNativeAuthStrategyError
            .nativeAuthStrategyErrorPointer,
        get: _getNativeAuthStrategyError,
        set: _setNativeAuthStrategyError,
      );

  static final List<
    ZorphyField<
      RefreshCustomerVerificationResultNativeAuthStrategyError,
      Object?
    >
  >
  all = List.unmodifiable([nativeAuthStrategyError.asObject]);

  static NativeAuthStrategyError _getNativeAuthStrategyError(
    RefreshCustomerVerificationResultNativeAuthStrategyError root,
  ) => root.nativeAuthStrategyError;

  static RefreshCustomerVerificationResultNativeAuthStrategyError
  _setNativeAuthStrategyError(
    RefreshCustomerVerificationResultNativeAuthStrategyError root,
    NativeAuthStrategyError value,
  ) => root.copyWith(nativeAuthStrategyError: value);
}

/// Typed field descriptors over [RefreshCustomerVerificationResultSuccess] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RefreshCustomerVerificationResultSuccessFields.all`.
abstract final class RefreshCustomerVerificationResultSuccessFields {
  static const ZorphyField<RefreshCustomerVerificationResultSuccess, Success>
  success = ZorphyField<RefreshCustomerVerificationResultSuccess, Success>(
    name: 'success',
    jsonKey: 'success',
    pointer: RefreshCustomerVerificationResultSuccess.successPointer,
    get: _getSuccess,
    set: _setSuccess,
  );

  static final List<
    ZorphyField<RefreshCustomerVerificationResultSuccess, Object?>
  >
  all = List.unmodifiable([success.asObject]);

  static Success _getSuccess(RefreshCustomerVerificationResultSuccess root) =>
      root.success;

  static RefreshCustomerVerificationResultSuccess _setSuccess(
    RefreshCustomerVerificationResultSuccess root,
    Success value,
  ) => root.copyWith(success: value);
}

/// The reflection-free value descriptor for [RefreshCustomerVerificationResultNativeAuthStrategyError] (arrrrny/zorphy#1167).
final class _RefreshCustomerVerificationResultNativeAuthStrategyErrorDescriptor
    implements
        ZorphyValueDescriptor<
          RefreshCustomerVerificationResultNativeAuthStrategyError
        > {
  const _RefreshCustomerVerificationResultNativeAuthStrategyErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<
      RefreshCustomerVerificationResultNativeAuthStrategyError,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      RefreshCustomerVerificationResultNativeAuthStrategyError,
      Object?
    >(
      'nativeAuthStrategyError',
      (entity) => entity.nativeAuthStrategyError,
      (entity, value) => entity.copyWith(
        nativeAuthStrategyError: value as NativeAuthStrategyError,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    RefreshCustomerVerificationResultNativeAuthStrategyError
        .nativeAuthStrategyErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    RefreshCustomerVerificationResultNativeAuthStrategyError
        .nativeAuthStrategyErrorPointer,
  ];

  String get typeName {
    return 'RefreshCustomerVerificationResultNativeAuthStrategyError';
  }

  List<
    ZorphyDescriptorField<
      RefreshCustomerVerificationResultNativeAuthStrategyError,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        RefreshCustomerVerificationResultNativeAuthStrategyError,
        Object?
      >(
        'nativeAuthStrategyError',
        (entity) => entity.nativeAuthStrategyError,
        (entity, value) => entity.copyWith(
          nativeAuthStrategyError: value as NativeAuthStrategyError,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    RefreshCustomerVerificationResultNativeAuthStrategyError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<RefreshCustomerVerificationResultNativeAuthStrategyError>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return RefreshCustomerVerificationResultNativeAuthStrategyError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    RefreshCustomerVerificationResultNativeAuthStrategyError,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    RefreshCustomerVerificationResultNativeAuthStrategyError,
    Object?
  >?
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

/// The reflection-free value descriptor for [RefreshCustomerVerificationResultSuccess] (arrrrny/zorphy#1167).
final class _RefreshCustomerVerificationResultSuccessDescriptor
    implements ZorphyValueDescriptor<RefreshCustomerVerificationResultSuccess> {
  const _RefreshCustomerVerificationResultSuccessDescriptor._();

  static final List<
    ZorphyDescriptorField<RefreshCustomerVerificationResultSuccess, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<RefreshCustomerVerificationResultSuccess, Object?>(
      'success',
      (entity) => entity.success,
      (entity, value) => entity.copyWith(success: value as Success),
    )),
  ];

  static final List<String> _descriptorPointers = [
    RefreshCustomerVerificationResultSuccess.successPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    RefreshCustomerVerificationResultSuccess.successPointer,
  ];

  String get typeName {
    return 'RefreshCustomerVerificationResultSuccess';
  }

  List<ZorphyDescriptorField<RefreshCustomerVerificationResultSuccess, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<RefreshCustomerVerificationResultSuccess, Object?>(
        'success',
        (entity) => entity.success,
        (entity, value) => entity.copyWith(success: value as Success),
      ),
    ];
  }

  Map<String, Object?> toWire(RefreshCustomerVerificationResultSuccess entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<RefreshCustomerVerificationResultSuccess> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return RefreshCustomerVerificationResultSuccess.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<RefreshCustomerVerificationResultSuccess, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    RefreshCustomerVerificationResultSuccess,
    Object?
  >?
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

/// The reflection-free value descriptor for [RefreshCustomerVerificationResult] (arrrrny/zorphy#1167).
final class _RefreshCustomerVerificationResultDescriptor
    implements ZorphyValueDescriptor<RefreshCustomerVerificationResult> {
  const _RefreshCustomerVerificationResultDescriptor._();

  static final List<
    ZorphyDescriptorField<RefreshCustomerVerificationResult, Object?>
  >
  _descriptorAllFields = [];

  static final List<String> _descriptorPointers = [];

  static final List<String> _descriptorWirePointers = [];

  String get typeName {
    return 'RefreshCustomerVerificationResult';
  }

  List<ZorphyDescriptorField<RefreshCustomerVerificationResult, Object?>>
  get fields {
    return [];
  }

  Map<String, Object?> toWire(RefreshCustomerVerificationResult entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<RefreshCustomerVerificationResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return RefreshCustomerVerificationResult.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<RefreshCustomerVerificationResult, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<RefreshCustomerVerificationResult, Object?>?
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

extension RefreshCustomerVerificationResultWhenE
    on RefreshCustomerVerificationResult {
  T when<T>({
    required T Function(
      RefreshCustomerVerificationResultNativeAuthStrategyError,
    )
    refreshCustomerVerificationResultNativeAuthStrategyError,
    required T Function(RefreshCustomerVerificationResultSuccess)
    refreshCustomerVerificationResultSuccess,
  }) {
    return switch (this) {
      RefreshCustomerVerificationResultNativeAuthStrategyError value =>
        refreshCustomerVerificationResultNativeAuthStrategyError(value),
      RefreshCustomerVerificationResultSuccess value =>
        refreshCustomerVerificationResultSuccess(value),
    };
  }

  T maybeWhen<T>({
    T Function(RefreshCustomerVerificationResultNativeAuthStrategyError)?
    refreshCustomerVerificationResultNativeAuthStrategyError,
    T Function(RefreshCustomerVerificationResultSuccess)?
    refreshCustomerVerificationResultSuccess,
    required T Function() orElse,
  }) {
    final self = this;
    if (self is RefreshCustomerVerificationResultNativeAuthStrategyError) {
      final callback = refreshCustomerVerificationResultNativeAuthStrategyError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is RefreshCustomerVerificationResultSuccess) {
      final callback = refreshCustomerVerificationResultSuccess;
      return callback == null ? orElse() : callback(self);
    }
    return orElse();
  }
}

extension RefreshCustomerVerificationResultNativeAuthStrategyErrorMorphing
    on RefreshCustomerVerificationResultNativeAuthStrategyError {
  RefreshCustomerVerificationResultSuccess
  changeToRefreshCustomerVerificationResultSuccess({required Success success}) {
    return RefreshCustomerVerificationResultSuccess.fromTrusted(
      success: success,
    );
  }
}

extension RefreshCustomerVerificationResultSuccessMorphing
    on RefreshCustomerVerificationResultSuccess {
  RefreshCustomerVerificationResultNativeAuthStrategyError
  changeToRefreshCustomerVerificationResultNativeAuthStrategyError({
    required NativeAuthStrategyError nativeAuthStrategyError,
  }) {
    return RefreshCustomerVerificationResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: nativeAuthStrategyError,
    );
  }
}

final class RefreshCustomerVerificationResultWireCodecs {
  RefreshCustomerVerificationResultWireCodecs._();

  static final ZorphyWireCodecTable<RefreshCustomerVerificationResult>
  table = ZorphyWireCodecTable<RefreshCustomerVerificationResult>(<
    ZorphyWireCodecEntry<RefreshCustomerVerificationResult>
  >[
    ZorphyWireCodecEntry<RefreshCustomerVerificationResult>(
      typeName:
          'refresh_customer_verification_result_native_auth_strategy_error',
      matches: (Object? value) =>
          value is RefreshCustomerVerificationResultNativeAuthStrategyError,
      encode: (RefreshCustomerVerificationResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          RefreshCustomerVerificationResultNativeAuthStrategyError.fromWire(
            wire,
          ).valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              RefreshCustomerVerificationResultNativeAuthStrategyError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<RefreshCustomerVerificationResult>(
      typeName: 'refresh_customer_verification_result_success',
      matches: (Object? value) =>
          value is RefreshCustomerVerificationResultSuccess,
      encode: (RefreshCustomerVerificationResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          RefreshCustomerVerificationResultSuccess.fromWire(wire).valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              RefreshCustomerVerificationResultSuccess.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
  ]);
}
