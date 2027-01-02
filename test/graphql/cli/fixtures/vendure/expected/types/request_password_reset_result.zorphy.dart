// dart format width=80
part of 'request_password_reset_result.dart';

// ignore_for_file: type=lint
sealed class RequestPasswordResetResult
    implements
        ZorphyUnionBase,
        ZorphyBoundedWireEncodable,
        RequestPasswordResetResultGraphqlWire {
  const RequestPasswordResetResult();

  static const ZorphyValueDescriptor<RequestPasswordResetResult> descriptor =
      _RequestPasswordResetResultDescriptor._();

  static const String nativeAuthStrategyErrorPointer =
      '/nativeAuthStrategyError';

  static const String successPointer = '/success';

  static ZorphyBoundaryResult<RequestPasswordResetResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final Object? tag = raw['kind'];
    if (tag is String) {
      switch (tag) {
        case 'request_password_reset_result_native_auth_strategy_error':
          return RequestPasswordResetResultNativeAuthStrategyError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<RequestPasswordResetResult>>(
            (value) => BoundaryOk<RequestPasswordResetResult>(value),
            (error) => BoundaryErr<RequestPasswordResetResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'request_password_reset_result_success':
          return RequestPasswordResetResultSuccess.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<RequestPasswordResetResult>>(
            (value) => BoundaryOk<RequestPasswordResetResult>(value),
            (error) => BoundaryErr<RequestPasswordResetResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
      }
    }
    return BoundaryErr<RequestPasswordResetResult>(
      targetType: 'RequestPasswordResetResult',
      violations: <FieldViolation>[
        FieldViolation(
          path: '/kind',
          expected: 'String (one of: request_password_reset_result_native_auth_strategy_error, request_password_reset_result_success)',
          actual: _boundaryDescribe(tag),
        ),
      ],
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64});
  static ZorphyBoundaryResult<RequestPasswordResetResult> fromJson(
    Map<String, dynamic> json,
  ) {
    return RequestPasswordResetResult.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RequestPasswordResetResult].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<RequestPasswordResetResult, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      nativeAuthStrategyErrorPointer =>
        ZorphyLens<RequestPasswordResetResult, Object?>(
          path: nativeAuthStrategyErrorPointer,
          get: (root) => switch (root) {
            RequestPasswordResetResultNativeAuthStrategyError _node =>
              _node.nativeAuthStrategyError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            RequestPasswordResetResultNativeAuthStrategyError _node =>
              _node.copyWith(
                nativeAuthStrategyError: value as NativeAuthStrategyError,
              ),
            _ => root,
          },
        ),
      successPointer => ZorphyLens<RequestPasswordResetResult, Object?>(
        path: successPointer,
        get: (root) => switch (root) {
          RequestPasswordResetResultSuccess _node => _node.success,
          _ => null,
        },
        set: (root, value) => switch (root) {
          RequestPasswordResetResultSuccess _node => _node.copyWith(
            success: value as Success,
          ),
          _ => root,
        },
      ),
      _ => null,
    };
  }
}

final class RequestPasswordResetResultNativeAuthStrategyError
    extends RequestPasswordResetResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const RequestPasswordResetResultNativeAuthStrategyError.fromTrusted({
    required this.nativeAuthStrategyError,
  });

  final NativeAuthStrategyError nativeAuthStrategyError;

  static const RequestPasswordResetResultNativeAuthStrategyErrorLenses lenses =
      RequestPasswordResetResultNativeAuthStrategyErrorLenses();

  static const ZorphyValueDescriptor<
    RequestPasswordResetResultNativeAuthStrategyError
  >
  descriptor = _RequestPasswordResetResultNativeAuthStrategyErrorDescriptor._();

  static const String nativeAuthStrategyErrorPointer =
      '/nativeAuthStrategyError';

  RequestPasswordResetResultNativeAuthStrategyErrorCopyWith get copyWith =>
      _RequestPasswordResetResultNativeAuthStrategyErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RequestPasswordResetResultNativeAuthStrategyError &&
        this.nativeAuthStrategyError == other.nativeAuthStrategyError;
  }

  @override
  int get hashCode => Object.hashAll([nativeAuthStrategyError]);

  @override
  String toString() =>
      'RequestPasswordResetResultNativeAuthStrategyError(nativeAuthStrategyError: ${nativeAuthStrategyError})';

  static ZorphyBoundaryResult<RequestPasswordResetResultNativeAuthStrategyError>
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
      return BoundaryErr<RequestPasswordResetResultNativeAuthStrategyError>(
        targetType: 'RequestPasswordResetResultNativeAuthStrategyError',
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
      return BoundaryErr<RequestPasswordResetResultNativeAuthStrategyError>(
        targetType: 'RequestPasswordResetResultNativeAuthStrategyError',
        violations: violations,
      );
    }
    return BoundaryOk<RequestPasswordResetResultNativeAuthStrategyError>(
      RequestPasswordResetResultNativeAuthStrategyError.fromTrusted(
        nativeAuthStrategyError: _nativeAuthStrategyError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding RequestPasswordResetResultNativeAuthStrategyError',
      );
    }
    final map = <String, Object?>{
      'kind': 'request_password_reset_result_native_auth_strategy_error',
    };
    map['nativeAuthStrategyError'] = this.nativeAuthStrategyError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<RequestPasswordResetResultNativeAuthStrategyError>
  fromJson(Map<String, dynamic> json) {
    return RequestPasswordResetResultNativeAuthStrategyError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RequestPasswordResetResultNativeAuthStrategyError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<RequestPasswordResetResultNativeAuthStrategyError, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      nativeAuthStrategyErrorPointer =>
        ZorphyLens<RequestPasswordResetResultNativeAuthStrategyError, Object?>(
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

abstract interface class RequestPasswordResetResultNativeAuthStrategyErrorCopyWith {
  RequestPasswordResetResultNativeAuthStrategyError call({
    NativeAuthStrategyError? nativeAuthStrategyError,
  });
}

final class _RequestPasswordResetResultNativeAuthStrategyErrorCopyWith
    implements RequestPasswordResetResultNativeAuthStrategyErrorCopyWith {
  const _RequestPasswordResetResultNativeAuthStrategyErrorCopyWith(this._value);

  final RequestPasswordResetResultNativeAuthStrategyError _value;

  @override
  RequestPasswordResetResultNativeAuthStrategyError call({
    Object? nativeAuthStrategyError,
  }) {
    _value;
    return RequestPasswordResetResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: nativeAuthStrategyError == null
          ? _value.nativeAuthStrategyError
          : nativeAuthStrategyError as NativeAuthStrategyError,
    );
  }
}

final class RequestPasswordResetResultSuccess extends RequestPasswordResetResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const RequestPasswordResetResultSuccess.fromTrusted({required this.success});

  final Success success;

  static const RequestPasswordResetResultSuccessLenses lenses =
      RequestPasswordResetResultSuccessLenses();

  static const ZorphyValueDescriptor<RequestPasswordResetResultSuccess>
  descriptor = _RequestPasswordResetResultSuccessDescriptor._();

  static const String successPointer = '/success';

  RequestPasswordResetResultSuccessCopyWith get copyWith =>
      _RequestPasswordResetResultSuccessCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RequestPasswordResetResultSuccess &&
        this.success == other.success;
  }

  @override
  int get hashCode => Object.hashAll([success]);

  @override
  String toString() => 'RequestPasswordResetResultSuccess(success: ${success})';

  static ZorphyBoundaryResult<RequestPasswordResetResultSuccess> fromWire(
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
      return BoundaryErr<RequestPasswordResetResultSuccess>(
        targetType: 'RequestPasswordResetResultSuccess',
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
      return BoundaryErr<RequestPasswordResetResultSuccess>(
        targetType: 'RequestPasswordResetResultSuccess',
        violations: violations,
      );
    }
    return BoundaryOk<RequestPasswordResetResultSuccess>(
      RequestPasswordResetResultSuccess.fromTrusted(success: _success!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding RequestPasswordResetResultSuccess',
      );
    }
    final map = <String, Object?>{
      'kind': 'request_password_reset_result_success',
    };
    map['success'] = this.success.toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<RequestPasswordResetResultSuccess> fromJson(
    Map<String, dynamic> json,
  ) {
    return RequestPasswordResetResultSuccess.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RequestPasswordResetResultSuccess].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<RequestPasswordResetResultSuccess, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      successPointer => ZorphyLens<RequestPasswordResetResultSuccess, Object?>(
        path: successPointer,
        get: (root) => root.success,
        set: (root, value) => root.copyWith(success: value as Success),
      ),
      _ => null,
    };
  }
}

abstract interface class RequestPasswordResetResultSuccessCopyWith {
  RequestPasswordResetResultSuccess call({Success? success});
}

final class _RequestPasswordResetResultSuccessCopyWith
    implements RequestPasswordResetResultSuccessCopyWith {
  const _RequestPasswordResetResultSuccessCopyWith(this._value);

  final RequestPasswordResetResultSuccess _value;

  @override
  RequestPasswordResetResultSuccess call({Object? success}) {
    _value;
    return RequestPasswordResetResultSuccess.fromTrusted(
      success: success == null ? _value.success : success as Success,
    );
  }
}

class RequestPasswordResetResultMockData {
  RequestPasswordResetResultMockData._();

  static RequestPasswordResetResult single({int seed = 0, int depth = 0}) {
    return switch (seed % 2) {
      0 => RequestPasswordResetResultNativeAuthStrategyErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      1 => RequestPasswordResetResultSuccessMockData.single(
        seed: seed,
        depth: depth,
      ),
      _ => throw StateError('seed outside the rotation'),
    };
  }

  static RequestPasswordResetResult? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RequestPasswordResetResult> list({int count = 10}) {
    return List<RequestPasswordResetResult>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class RequestPasswordResetResultWireFixtures {
  RequestPasswordResetResultWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return RequestPasswordResetResultMockData.single(seed: seed).toWire();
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

class RequestPasswordResetResultNativeAuthStrategyErrorMockData {
  RequestPasswordResetResultNativeAuthStrategyErrorMockData._();

  static RequestPasswordResetResultNativeAuthStrategyError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'RequestPasswordResetResultNativeAuthStrategyErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return RequestPasswordResetResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: NativeAuthStrategyErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static RequestPasswordResetResultNativeAuthStrategyError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RequestPasswordResetResultNativeAuthStrategyError> list({
    int count = 10,
  }) {
    return List<RequestPasswordResetResultNativeAuthStrategyError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class RequestPasswordResetResultNativeAuthStrategyErrorWireFixtures {
  RequestPasswordResetResultNativeAuthStrategyErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return RequestPasswordResetResultNativeAuthStrategyErrorMockData.single(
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

class RequestPasswordResetResultSuccessMockData {
  RequestPasswordResetResultSuccessMockData._();

  static RequestPasswordResetResultSuccess single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'RequestPasswordResetResultSuccessMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return RequestPasswordResetResultSuccess.fromTrusted(
      success: SuccessMockData.single(seed: seed, depth: depth + 1),
    );
  }

  static RequestPasswordResetResultSuccess? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RequestPasswordResetResultSuccess> list({int count = 10}) {
    return List<RequestPasswordResetResultSuccess>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class RequestPasswordResetResultSuccessWireFixtures {
  RequestPasswordResetResultSuccessWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return RequestPasswordResetResultSuccessMockData.single(seed: seed)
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

/// Typed lenses over [RequestPasswordResetResultNativeAuthStrategyError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `RequestPasswordResetResultNativeAuthStrategyError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RequestPasswordResetResultNativeAuthStrategyErrorLenses {
  const RequestPasswordResetResultNativeAuthStrategyErrorLenses();

  ZorphyLens<
    RequestPasswordResetResultNativeAuthStrategyError,
    NativeAuthStrategyError
  >
  get nativeAuthStrategyError =>
      const ZorphyLens<
        RequestPasswordResetResultNativeAuthStrategyError,
        NativeAuthStrategyError
      >(
        path: RequestPasswordResetResultNativeAuthStrategyError
            .nativeAuthStrategyErrorPointer,
        get: _getNativeAuthStrategyError,
        set: _setNativeAuthStrategyError,
      );

  static NativeAuthStrategyError _getNativeAuthStrategyError(
    RequestPasswordResetResultNativeAuthStrategyError root,
  ) => root.nativeAuthStrategyError;

  static RequestPasswordResetResultNativeAuthStrategyError
  _setNativeAuthStrategyError(
    RequestPasswordResetResultNativeAuthStrategyError root,
    NativeAuthStrategyError value,
  ) => root.copyWith(nativeAuthStrategyError: value);
}

/// Typed lenses over [RequestPasswordResetResultSuccess] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `RequestPasswordResetResultSuccess.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RequestPasswordResetResultSuccessLenses {
  const RequestPasswordResetResultSuccessLenses();

  ZorphyLens<RequestPasswordResetResultSuccess, Success> get success =>
      const ZorphyLens<RequestPasswordResetResultSuccess, Success>(
        path: RequestPasswordResetResultSuccess.successPointer,
        get: _getSuccess,
        set: _setSuccess,
      );

  static Success _getSuccess(RequestPasswordResetResultSuccess root) =>
      root.success;

  static RequestPasswordResetResultSuccess _setSuccess(
    RequestPasswordResetResultSuccess root,
    Success value,
  ) => root.copyWith(success: value);
}

/// Typed field descriptors over [RequestPasswordResetResultNativeAuthStrategyError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RequestPasswordResetResultNativeAuthStrategyErrorFields.all`.
abstract final class RequestPasswordResetResultNativeAuthStrategyErrorFields {
  static const ZorphyField<
    RequestPasswordResetResultNativeAuthStrategyError,
    NativeAuthStrategyError
  >
  nativeAuthStrategyError =
      ZorphyField<
        RequestPasswordResetResultNativeAuthStrategyError,
        NativeAuthStrategyError
      >(
        name: 'nativeAuthStrategyError',
        jsonKey: 'nativeAuthStrategyError',
        pointer: RequestPasswordResetResultNativeAuthStrategyError
            .nativeAuthStrategyErrorPointer,
        get: _getNativeAuthStrategyError,
        set: _setNativeAuthStrategyError,
      );

  static final List<
    ZorphyField<RequestPasswordResetResultNativeAuthStrategyError, Object?>
  >
  all = List.unmodifiable([nativeAuthStrategyError.asObject]);

  static NativeAuthStrategyError _getNativeAuthStrategyError(
    RequestPasswordResetResultNativeAuthStrategyError root,
  ) => root.nativeAuthStrategyError;

  static RequestPasswordResetResultNativeAuthStrategyError
  _setNativeAuthStrategyError(
    RequestPasswordResetResultNativeAuthStrategyError root,
    NativeAuthStrategyError value,
  ) => root.copyWith(nativeAuthStrategyError: value);
}

/// Typed field descriptors over [RequestPasswordResetResultSuccess] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RequestPasswordResetResultSuccessFields.all`.
abstract final class RequestPasswordResetResultSuccessFields {
  static const ZorphyField<RequestPasswordResetResultSuccess, Success> success =
      ZorphyField<RequestPasswordResetResultSuccess, Success>(
        name: 'success',
        jsonKey: 'success',
        pointer: RequestPasswordResetResultSuccess.successPointer,
        get: _getSuccess,
        set: _setSuccess,
      );

  static final List<ZorphyField<RequestPasswordResetResultSuccess, Object?>>
  all = List.unmodifiable([success.asObject]);

  static Success _getSuccess(RequestPasswordResetResultSuccess root) =>
      root.success;

  static RequestPasswordResetResultSuccess _setSuccess(
    RequestPasswordResetResultSuccess root,
    Success value,
  ) => root.copyWith(success: value);
}

/// The reflection-free value descriptor for [RequestPasswordResetResultNativeAuthStrategyError] (arrrrny/zorphy#1167).
final class _RequestPasswordResetResultNativeAuthStrategyErrorDescriptor
    implements
        ZorphyValueDescriptor<
          RequestPasswordResetResultNativeAuthStrategyError
        > {
  const _RequestPasswordResetResultNativeAuthStrategyErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<
      RequestPasswordResetResultNativeAuthStrategyError,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      RequestPasswordResetResultNativeAuthStrategyError,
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
    RequestPasswordResetResultNativeAuthStrategyError
        .nativeAuthStrategyErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    RequestPasswordResetResultNativeAuthStrategyError
        .nativeAuthStrategyErrorPointer,
  ];

  String get typeName {
    return 'RequestPasswordResetResultNativeAuthStrategyError';
  }

  List<
    ZorphyDescriptorField<
      RequestPasswordResetResultNativeAuthStrategyError,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        RequestPasswordResetResultNativeAuthStrategyError,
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
    RequestPasswordResetResultNativeAuthStrategyError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<RequestPasswordResetResultNativeAuthStrategyError>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return RequestPasswordResetResultNativeAuthStrategyError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    RequestPasswordResetResultNativeAuthStrategyError,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    RequestPasswordResetResultNativeAuthStrategyError,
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

/// The reflection-free value descriptor for [RequestPasswordResetResultSuccess] (arrrrny/zorphy#1167).
final class _RequestPasswordResetResultSuccessDescriptor
    implements ZorphyValueDescriptor<RequestPasswordResetResultSuccess> {
  const _RequestPasswordResetResultSuccessDescriptor._();

  static final List<
    ZorphyDescriptorField<RequestPasswordResetResultSuccess, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<RequestPasswordResetResultSuccess, Object?>(
      'success',
      (entity) => entity.success,
      (entity, value) => entity.copyWith(success: value as Success),
    )),
  ];

  static final List<String> _descriptorPointers = [
    RequestPasswordResetResultSuccess.successPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    RequestPasswordResetResultSuccess.successPointer,
  ];

  String get typeName {
    return 'RequestPasswordResetResultSuccess';
  }

  List<ZorphyDescriptorField<RequestPasswordResetResultSuccess, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<RequestPasswordResetResultSuccess, Object?>(
        'success',
        (entity) => entity.success,
        (entity, value) => entity.copyWith(success: value as Success),
      ),
    ];
  }

  Map<String, Object?> toWire(RequestPasswordResetResultSuccess entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<RequestPasswordResetResultSuccess> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return RequestPasswordResetResultSuccess.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<RequestPasswordResetResultSuccess, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<RequestPasswordResetResultSuccess, Object?>?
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

/// The reflection-free value descriptor for [RequestPasswordResetResult] (arrrrny/zorphy#1167).
final class _RequestPasswordResetResultDescriptor
    implements ZorphyValueDescriptor<RequestPasswordResetResult> {
  const _RequestPasswordResetResultDescriptor._();

  static final List<ZorphyDescriptorField<RequestPasswordResetResult, Object?>>
  _descriptorAllFields = [];

  static final List<String> _descriptorPointers = [];

  static final List<String> _descriptorWirePointers = [];

  String get typeName {
    return 'RequestPasswordResetResult';
  }

  List<ZorphyDescriptorField<RequestPasswordResetResult, Object?>> get fields {
    return [];
  }

  Map<String, Object?> toWire(RequestPasswordResetResult entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<RequestPasswordResetResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return RequestPasswordResetResult.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<RequestPasswordResetResult, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<RequestPasswordResetResult, Object?>?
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

extension RequestPasswordResetResultWhenE on RequestPasswordResetResult {
  T when<T>({
    required T Function(RequestPasswordResetResultNativeAuthStrategyError)
    requestPasswordResetResultNativeAuthStrategyError,
    required T Function(RequestPasswordResetResultSuccess)
    requestPasswordResetResultSuccess,
  }) {
    return switch (this) {
      RequestPasswordResetResultNativeAuthStrategyError value =>
        requestPasswordResetResultNativeAuthStrategyError(value),
      RequestPasswordResetResultSuccess value =>
        requestPasswordResetResultSuccess(value),
    };
  }

  T maybeWhen<T>({
    T Function(RequestPasswordResetResultNativeAuthStrategyError)?
    requestPasswordResetResultNativeAuthStrategyError,
    T Function(RequestPasswordResetResultSuccess)?
    requestPasswordResetResultSuccess,
    required T Function() orElse,
  }) {
    final self = this;
    if (self is RequestPasswordResetResultNativeAuthStrategyError) {
      final callback = requestPasswordResetResultNativeAuthStrategyError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is RequestPasswordResetResultSuccess) {
      final callback = requestPasswordResetResultSuccess;
      return callback == null ? orElse() : callback(self);
    }
    return orElse();
  }
}

extension RequestPasswordResetResultNativeAuthStrategyErrorMorphing
    on RequestPasswordResetResultNativeAuthStrategyError {
  RequestPasswordResetResultSuccess changeToRequestPasswordResetResultSuccess({
    required Success success,
  }) {
    return RequestPasswordResetResultSuccess.fromTrusted(success: success);
  }
}

extension RequestPasswordResetResultSuccessMorphing
    on RequestPasswordResetResultSuccess {
  RequestPasswordResetResultNativeAuthStrategyError
  changeToRequestPasswordResetResultNativeAuthStrategyError({
    required NativeAuthStrategyError nativeAuthStrategyError,
  }) {
    return RequestPasswordResetResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: nativeAuthStrategyError,
    );
  }
}

final class RequestPasswordResetResultWireCodecs {
  RequestPasswordResetResultWireCodecs._();

  static final ZorphyWireCodecTable<RequestPasswordResetResult> table =
      ZorphyWireCodecTable<RequestPasswordResetResult>(
        <ZorphyWireCodecEntry<RequestPasswordResetResult>>[
          ZorphyWireCodecEntry<RequestPasswordResetResult>(
            typeName:
                'request_password_reset_result_native_auth_strategy_error',
            matches: (Object? value) =>
                value is RequestPasswordResetResultNativeAuthStrategyError,
            encode: (RequestPasswordResetResult value) => value.toWire(),
            decode: (Map<String, Object?> wire) =>
                RequestPasswordResetResultNativeAuthStrategyError.fromWire(wire)
                    .valueOrNull,
            decodeResult:
                (
                  Map<String, Object?> wire, {
                  ZorphyWireMode? mode,
                  int? maxDepth,
                }) =>
                    RequestPasswordResetResultNativeAuthStrategyError.fromWire(
                      wire,
                      mode: mode ?? ZorphyWireMode.tolerant,
                      maxDepth: maxDepth ?? 64,
                    ),
          ),
          ZorphyWireCodecEntry<RequestPasswordResetResult>(
            typeName: 'request_password_reset_result_success',
            matches: (Object? value) =>
                value is RequestPasswordResetResultSuccess,
            encode: (RequestPasswordResetResult value) => value.toWire(),
            decode: (Map<String, Object?> wire) =>
                RequestPasswordResetResultSuccess.fromWire(wire).valueOrNull,
            decodeResult:
                (
                  Map<String, Object?> wire, {
                  ZorphyWireMode? mode,
                  int? maxDepth,
                }) => RequestPasswordResetResultSuccess.fromWire(
                  wire,
                  mode: mode ?? ZorphyWireMode.tolerant,
                  maxDepth: maxDepth ?? 64,
                ),
          ),
        ],
      );
}
