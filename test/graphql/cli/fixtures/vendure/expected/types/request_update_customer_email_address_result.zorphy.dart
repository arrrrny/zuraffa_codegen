// dart format width=80
part of 'request_update_customer_email_address_result.dart';

// ignore_for_file: type=lint
sealed class RequestUpdateCustomerEmailAddressResult
    implements
        ZorphyUnionBase,
        ZorphyBoundedWireEncodable,
        RequestUpdateCustomerEmailAddressResultGraphqlWire {
  const RequestUpdateCustomerEmailAddressResult();

  static const ZorphyValueDescriptor<RequestUpdateCustomerEmailAddressResult>
  descriptor = _RequestUpdateCustomerEmailAddressResultDescriptor._();

  static const String emailAddressConflictErrorPointer =
      '/emailAddressConflictError';

  static const String invalidCredentialsErrorPointer =
      '/invalidCredentialsError';

  static const String nativeAuthStrategyErrorPointer =
      '/nativeAuthStrategyError';

  static const String successPointer = '/success';

  static ZorphyBoundaryResult<RequestUpdateCustomerEmailAddressResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final Object? tag = raw['kind'];
    if (tag is String) {
      switch (tag) {
        case 'request_update_customer_email_address_result_email_address_conflict_error':
          return RequestUpdateCustomerEmailAddressResultEmailAddressConflictError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<RequestUpdateCustomerEmailAddressResult>>(
            (value) =>
                BoundaryOk<RequestUpdateCustomerEmailAddressResult>(value),
            (error) => BoundaryErr<RequestUpdateCustomerEmailAddressResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'request_update_customer_email_address_result_invalid_credentials_error':
          return RequestUpdateCustomerEmailAddressResultInvalidCredentialsError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<RequestUpdateCustomerEmailAddressResult>>(
            (value) =>
                BoundaryOk<RequestUpdateCustomerEmailAddressResult>(value),
            (error) => BoundaryErr<RequestUpdateCustomerEmailAddressResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'request_update_customer_email_address_result_native_auth_strategy_error':
          return RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<RequestUpdateCustomerEmailAddressResult>>(
            (value) =>
                BoundaryOk<RequestUpdateCustomerEmailAddressResult>(value),
            (error) => BoundaryErr<RequestUpdateCustomerEmailAddressResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'request_update_customer_email_address_result_success':
          return RequestUpdateCustomerEmailAddressResultSuccess.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<RequestUpdateCustomerEmailAddressResult>>(
            (value) =>
                BoundaryOk<RequestUpdateCustomerEmailAddressResult>(value),
            (error) => BoundaryErr<RequestUpdateCustomerEmailAddressResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
      }
    }
    return BoundaryErr<RequestUpdateCustomerEmailAddressResult>(
      targetType: 'RequestUpdateCustomerEmailAddressResult',
      violations: <FieldViolation>[
        FieldViolation(
          path: '/kind',
          expected: 'String (one of: request_update_customer_email_address_result_email_address_conflict_error, request_update_customer_email_address_result_invalid_credentials_error, request_update_customer_email_address_result_native_auth_strategy_error, request_update_customer_email_address_result_success)',
          actual: _boundaryDescribe(tag),
        ),
      ],
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64});
  static ZorphyBoundaryResult<RequestUpdateCustomerEmailAddressResult> fromJson(
    Map<String, dynamic> json,
  ) {
    return RequestUpdateCustomerEmailAddressResult.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RequestUpdateCustomerEmailAddressResult].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<RequestUpdateCustomerEmailAddressResult, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      emailAddressConflictErrorPointer =>
        ZorphyLens<RequestUpdateCustomerEmailAddressResult, Object?>(
          path: emailAddressConflictErrorPointer,
          get: (root) => switch (root) {
            RequestUpdateCustomerEmailAddressResultEmailAddressConflictError
            _node =>
              _node.emailAddressConflictError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            RequestUpdateCustomerEmailAddressResultEmailAddressConflictError
            _node =>
              _node.copyWith(
                emailAddressConflictError: value as EmailAddressConflictError,
              ),
            _ => root,
          },
        ),
      invalidCredentialsErrorPointer =>
        ZorphyLens<RequestUpdateCustomerEmailAddressResult, Object?>(
          path: invalidCredentialsErrorPointer,
          get: (root) => switch (root) {
            RequestUpdateCustomerEmailAddressResultInvalidCredentialsError
            _node =>
              _node.invalidCredentialsError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            RequestUpdateCustomerEmailAddressResultInvalidCredentialsError
            _node =>
              _node.copyWith(
                invalidCredentialsError: value as InvalidCredentialsError,
              ),
            _ => root,
          },
        ),
      nativeAuthStrategyErrorPointer =>
        ZorphyLens<RequestUpdateCustomerEmailAddressResult, Object?>(
          path: nativeAuthStrategyErrorPointer,
          get: (root) => switch (root) {
            RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError
            _node =>
              _node.nativeAuthStrategyError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError
            _node =>
              _node.copyWith(
                nativeAuthStrategyError: value as NativeAuthStrategyError,
              ),
            _ => root,
          },
        ),
      successPointer =>
        ZorphyLens<RequestUpdateCustomerEmailAddressResult, Object?>(
          path: successPointer,
          get: (root) => switch (root) {
            RequestUpdateCustomerEmailAddressResultSuccess _node =>
              _node.success,
            _ => null,
          },
          set: (root, value) => switch (root) {
            RequestUpdateCustomerEmailAddressResultSuccess _node =>
              _node.copyWith(success: value as Success),
            _ => root,
          },
        ),
      _ => null,
    };
  }
}

final class RequestUpdateCustomerEmailAddressResultEmailAddressConflictError
    extends RequestUpdateCustomerEmailAddressResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const RequestUpdateCustomerEmailAddressResultEmailAddressConflictError.fromTrusted({
    required this.emailAddressConflictError,
  });

  final EmailAddressConflictError emailAddressConflictError;

  static const RequestUpdateCustomerEmailAddressResultEmailAddressConflictErrorLenses
  lenses =
      RequestUpdateCustomerEmailAddressResultEmailAddressConflictErrorLenses();

  static const ZorphyValueDescriptor<
    RequestUpdateCustomerEmailAddressResultEmailAddressConflictError
  >
  descriptor =
      _RequestUpdateCustomerEmailAddressResultEmailAddressConflictErrorDescriptor._();

  static const String emailAddressConflictErrorPointer =
      '/emailAddressConflictError';

  RequestUpdateCustomerEmailAddressResultEmailAddressConflictErrorCopyWith
  get copyWith =>
      _RequestUpdateCustomerEmailAddressResultEmailAddressConflictErrorCopyWith(
        this,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other
            is RequestUpdateCustomerEmailAddressResultEmailAddressConflictError &&
        this.emailAddressConflictError == other.emailAddressConflictError;
  }

  @override
  int get hashCode => Object.hashAll([emailAddressConflictError]);

  @override
  String toString() =>
      'RequestUpdateCustomerEmailAddressResultEmailAddressConflictError(emailAddressConflictError: ${emailAddressConflictError})';

  static ZorphyBoundaryResult<
    RequestUpdateCustomerEmailAddressResultEmailAddressConflictError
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
        RequestUpdateCustomerEmailAddressResultEmailAddressConflictError
      >(
        targetType:
            'RequestUpdateCustomerEmailAddressResultEmailAddressConflictError',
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
        if (!<String>{'emailAddressConflictError', 'kind'}.contains(key)) {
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
    final Object? raw_emailAddressConflictError =
        rawMap['emailAddressConflictError'];
    EmailAddressConflictError? _emailAddressConflictError;
    final map_emailAddressConflictError = _boundaryObject(
      raw_emailAddressConflictError,
      emailAddressConflictErrorPointer,
      violations,
    );
    if (map_emailAddressConflictError != null) {
      EmailAddressConflictError.fromWire(
        map_emailAddressConflictError,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _emailAddressConflictError = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, emailAddressConflictErrorPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<
        RequestUpdateCustomerEmailAddressResultEmailAddressConflictError
      >(
        targetType:
            'RequestUpdateCustomerEmailAddressResultEmailAddressConflictError',
        violations: violations,
      );
    }
    return BoundaryOk<
      RequestUpdateCustomerEmailAddressResultEmailAddressConflictError
    >(
      RequestUpdateCustomerEmailAddressResultEmailAddressConflictError.fromTrusted(
        emailAddressConflictError: _emailAddressConflictError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding RequestUpdateCustomerEmailAddressResultEmailAddressConflictError',
      );
    }
    final map = <String, Object?>{
      'kind': 'request_update_customer_email_address_result_email_address_conflict_error',
    };
    map['emailAddressConflictError'] = this.emailAddressConflictError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<
    RequestUpdateCustomerEmailAddressResultEmailAddressConflictError
  >
  fromJson(Map<String, dynamic> json) {
    return RequestUpdateCustomerEmailAddressResultEmailAddressConflictError.fromWire(
      json,
    );
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RequestUpdateCustomerEmailAddressResultEmailAddressConflictError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    RequestUpdateCustomerEmailAddressResultEmailAddressConflictError,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      emailAddressConflictErrorPointer =>
        ZorphyLens<
          RequestUpdateCustomerEmailAddressResultEmailAddressConflictError,
          Object?
        >(
          path: emailAddressConflictErrorPointer,
          get: (root) => root.emailAddressConflictError,
          set: (root, value) => root.copyWith(
            emailAddressConflictError: value as EmailAddressConflictError,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class RequestUpdateCustomerEmailAddressResultEmailAddressConflictErrorCopyWith {
  RequestUpdateCustomerEmailAddressResultEmailAddressConflictError call({
    EmailAddressConflictError? emailAddressConflictError,
  });
}

final class _RequestUpdateCustomerEmailAddressResultEmailAddressConflictErrorCopyWith
    implements
        RequestUpdateCustomerEmailAddressResultEmailAddressConflictErrorCopyWith {
  const _RequestUpdateCustomerEmailAddressResultEmailAddressConflictErrorCopyWith(
    this._value,
  );

  final RequestUpdateCustomerEmailAddressResultEmailAddressConflictError _value;

  @override
  RequestUpdateCustomerEmailAddressResultEmailAddressConflictError call({
    Object? emailAddressConflictError,
  }) {
    _value;
    return RequestUpdateCustomerEmailAddressResultEmailAddressConflictError.fromTrusted(
      emailAddressConflictError: emailAddressConflictError == null
          ? _value.emailAddressConflictError
          : emailAddressConflictError as EmailAddressConflictError,
    );
  }
}

final class RequestUpdateCustomerEmailAddressResultInvalidCredentialsError
    extends RequestUpdateCustomerEmailAddressResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const RequestUpdateCustomerEmailAddressResultInvalidCredentialsError.fromTrusted({
    required this.invalidCredentialsError,
  });

  final InvalidCredentialsError invalidCredentialsError;

  static const RequestUpdateCustomerEmailAddressResultInvalidCredentialsErrorLenses
  lenses =
      RequestUpdateCustomerEmailAddressResultInvalidCredentialsErrorLenses();

  static const ZorphyValueDescriptor<
    RequestUpdateCustomerEmailAddressResultInvalidCredentialsError
  >
  descriptor =
      _RequestUpdateCustomerEmailAddressResultInvalidCredentialsErrorDescriptor._();

  static const String invalidCredentialsErrorPointer =
      '/invalidCredentialsError';

  RequestUpdateCustomerEmailAddressResultInvalidCredentialsErrorCopyWith
  get copyWith =>
      _RequestUpdateCustomerEmailAddressResultInvalidCredentialsErrorCopyWith(
        this,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other
            is RequestUpdateCustomerEmailAddressResultInvalidCredentialsError &&
        this.invalidCredentialsError == other.invalidCredentialsError;
  }

  @override
  int get hashCode => Object.hashAll([invalidCredentialsError]);

  @override
  String toString() =>
      'RequestUpdateCustomerEmailAddressResultInvalidCredentialsError(invalidCredentialsError: ${invalidCredentialsError})';

  static ZorphyBoundaryResult<
    RequestUpdateCustomerEmailAddressResultInvalidCredentialsError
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
        RequestUpdateCustomerEmailAddressResultInvalidCredentialsError
      >(
        targetType:
            'RequestUpdateCustomerEmailAddressResultInvalidCredentialsError',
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
        if (!<String>{'invalidCredentialsError', 'kind'}.contains(key)) {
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
    final Object? raw_invalidCredentialsError =
        rawMap['invalidCredentialsError'];
    InvalidCredentialsError? _invalidCredentialsError;
    final map_invalidCredentialsError = _boundaryObject(
      raw_invalidCredentialsError,
      invalidCredentialsErrorPointer,
      violations,
    );
    if (map_invalidCredentialsError != null) {
      InvalidCredentialsError.fromWire(
        map_invalidCredentialsError,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _invalidCredentialsError = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, invalidCredentialsErrorPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<
        RequestUpdateCustomerEmailAddressResultInvalidCredentialsError
      >(
        targetType:
            'RequestUpdateCustomerEmailAddressResultInvalidCredentialsError',
        violations: violations,
      );
    }
    return BoundaryOk<
      RequestUpdateCustomerEmailAddressResultInvalidCredentialsError
    >(
      RequestUpdateCustomerEmailAddressResultInvalidCredentialsError.fromTrusted(
        invalidCredentialsError: _invalidCredentialsError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding RequestUpdateCustomerEmailAddressResultInvalidCredentialsError',
      );
    }
    final map = <String, Object?>{
      'kind': 'request_update_customer_email_address_result_invalid_credentials_error',
    };
    map['invalidCredentialsError'] = this.invalidCredentialsError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<
    RequestUpdateCustomerEmailAddressResultInvalidCredentialsError
  >
  fromJson(Map<String, dynamic> json) {
    return RequestUpdateCustomerEmailAddressResultInvalidCredentialsError.fromWire(
      json,
    );
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RequestUpdateCustomerEmailAddressResultInvalidCredentialsError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    RequestUpdateCustomerEmailAddressResultInvalidCredentialsError,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      invalidCredentialsErrorPointer =>
        ZorphyLens<
          RequestUpdateCustomerEmailAddressResultInvalidCredentialsError,
          Object?
        >(
          path: invalidCredentialsErrorPointer,
          get: (root) => root.invalidCredentialsError,
          set: (root, value) => root.copyWith(
            invalidCredentialsError: value as InvalidCredentialsError,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class RequestUpdateCustomerEmailAddressResultInvalidCredentialsErrorCopyWith {
  RequestUpdateCustomerEmailAddressResultInvalidCredentialsError call({
    InvalidCredentialsError? invalidCredentialsError,
  });
}

final class _RequestUpdateCustomerEmailAddressResultInvalidCredentialsErrorCopyWith
    implements
        RequestUpdateCustomerEmailAddressResultInvalidCredentialsErrorCopyWith {
  const _RequestUpdateCustomerEmailAddressResultInvalidCredentialsErrorCopyWith(
    this._value,
  );

  final RequestUpdateCustomerEmailAddressResultInvalidCredentialsError _value;

  @override
  RequestUpdateCustomerEmailAddressResultInvalidCredentialsError call({
    Object? invalidCredentialsError,
  }) {
    _value;
    return RequestUpdateCustomerEmailAddressResultInvalidCredentialsError.fromTrusted(
      invalidCredentialsError: invalidCredentialsError == null
          ? _value.invalidCredentialsError
          : invalidCredentialsError as InvalidCredentialsError,
    );
  }
}

final class RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError
    extends RequestUpdateCustomerEmailAddressResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError.fromTrusted({
    required this.nativeAuthStrategyError,
  });

  final NativeAuthStrategyError nativeAuthStrategyError;

  static const RequestUpdateCustomerEmailAddressResultNativeAuthStrategyErrorLenses
  lenses =
      RequestUpdateCustomerEmailAddressResultNativeAuthStrategyErrorLenses();

  static const ZorphyValueDescriptor<
    RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError
  >
  descriptor =
      _RequestUpdateCustomerEmailAddressResultNativeAuthStrategyErrorDescriptor._();

  static const String nativeAuthStrategyErrorPointer =
      '/nativeAuthStrategyError';

  RequestUpdateCustomerEmailAddressResultNativeAuthStrategyErrorCopyWith
  get copyWith =>
      _RequestUpdateCustomerEmailAddressResultNativeAuthStrategyErrorCopyWith(
        this,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other
            is RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError &&
        this.nativeAuthStrategyError == other.nativeAuthStrategyError;
  }

  @override
  int get hashCode => Object.hashAll([nativeAuthStrategyError]);

  @override
  String toString() =>
      'RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError(nativeAuthStrategyError: ${nativeAuthStrategyError})';

  static ZorphyBoundaryResult<
    RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError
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
        RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError
      >(
        targetType:
            'RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError',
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
        RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError
      >(
        targetType:
            'RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError',
        violations: violations,
      );
    }
    return BoundaryOk<
      RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError
    >(
      RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError.fromTrusted(
        nativeAuthStrategyError: _nativeAuthStrategyError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError',
      );
    }
    final map = <String, Object?>{
      'kind': 'request_update_customer_email_address_result_native_auth_strategy_error',
    };
    map['nativeAuthStrategyError'] = this.nativeAuthStrategyError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<
    RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError
  >
  fromJson(Map<String, dynamic> json) {
    return RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError.fromWire(
      json,
    );
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      nativeAuthStrategyErrorPointer =>
        ZorphyLens<
          RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError,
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

abstract interface class RequestUpdateCustomerEmailAddressResultNativeAuthStrategyErrorCopyWith {
  RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError call({
    NativeAuthStrategyError? nativeAuthStrategyError,
  });
}

final class _RequestUpdateCustomerEmailAddressResultNativeAuthStrategyErrorCopyWith
    implements
        RequestUpdateCustomerEmailAddressResultNativeAuthStrategyErrorCopyWith {
  const _RequestUpdateCustomerEmailAddressResultNativeAuthStrategyErrorCopyWith(
    this._value,
  );

  final RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError _value;

  @override
  RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError call({
    Object? nativeAuthStrategyError,
  }) {
    _value;
    return RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: nativeAuthStrategyError == null
          ? _value.nativeAuthStrategyError
          : nativeAuthStrategyError as NativeAuthStrategyError,
    );
  }
}

final class RequestUpdateCustomerEmailAddressResultSuccess
    extends RequestUpdateCustomerEmailAddressResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const RequestUpdateCustomerEmailAddressResultSuccess.fromTrusted({
    required this.success,
  });

  final Success success;

  static const RequestUpdateCustomerEmailAddressResultSuccessLenses lenses =
      RequestUpdateCustomerEmailAddressResultSuccessLenses();

  static const ZorphyValueDescriptor<
    RequestUpdateCustomerEmailAddressResultSuccess
  >
  descriptor = _RequestUpdateCustomerEmailAddressResultSuccessDescriptor._();

  static const String successPointer = '/success';

  RequestUpdateCustomerEmailAddressResultSuccessCopyWith get copyWith =>
      _RequestUpdateCustomerEmailAddressResultSuccessCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RequestUpdateCustomerEmailAddressResultSuccess &&
        this.success == other.success;
  }

  @override
  int get hashCode => Object.hashAll([success]);

  @override
  String toString() =>
      'RequestUpdateCustomerEmailAddressResultSuccess(success: ${success})';

  static ZorphyBoundaryResult<RequestUpdateCustomerEmailAddressResultSuccess>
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
      return BoundaryErr<RequestUpdateCustomerEmailAddressResultSuccess>(
        targetType: 'RequestUpdateCustomerEmailAddressResultSuccess',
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
      return BoundaryErr<RequestUpdateCustomerEmailAddressResultSuccess>(
        targetType: 'RequestUpdateCustomerEmailAddressResultSuccess',
        violations: violations,
      );
    }
    return BoundaryOk<RequestUpdateCustomerEmailAddressResultSuccess>(
      RequestUpdateCustomerEmailAddressResultSuccess.fromTrusted(
        success: _success!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding RequestUpdateCustomerEmailAddressResultSuccess',
      );
    }
    final map = <String, Object?>{
      'kind': 'request_update_customer_email_address_result_success',
    };
    map['success'] = this.success.toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<RequestUpdateCustomerEmailAddressResultSuccess>
  fromJson(Map<String, dynamic> json) {
    return RequestUpdateCustomerEmailAddressResultSuccess.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RequestUpdateCustomerEmailAddressResultSuccess].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<RequestUpdateCustomerEmailAddressResultSuccess, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      successPointer =>
        ZorphyLens<RequestUpdateCustomerEmailAddressResultSuccess, Object?>(
          path: successPointer,
          get: (root) => root.success,
          set: (root, value) => root.copyWith(success: value as Success),
        ),
      _ => null,
    };
  }
}

abstract interface class RequestUpdateCustomerEmailAddressResultSuccessCopyWith {
  RequestUpdateCustomerEmailAddressResultSuccess call({Success? success});
}

final class _RequestUpdateCustomerEmailAddressResultSuccessCopyWith
    implements RequestUpdateCustomerEmailAddressResultSuccessCopyWith {
  const _RequestUpdateCustomerEmailAddressResultSuccessCopyWith(this._value);

  final RequestUpdateCustomerEmailAddressResultSuccess _value;

  @override
  RequestUpdateCustomerEmailAddressResultSuccess call({Object? success}) {
    _value;
    return RequestUpdateCustomerEmailAddressResultSuccess.fromTrusted(
      success: success == null ? _value.success : success as Success,
    );
  }
}

class RequestUpdateCustomerEmailAddressResultMockData {
  RequestUpdateCustomerEmailAddressResultMockData._();

  static RequestUpdateCustomerEmailAddressResult single({
    int seed = 0,
    int depth = 0,
  }) {
    return switch (seed % 4) {
      0 =>
        RequestUpdateCustomerEmailAddressResultEmailAddressConflictErrorMockData.single(
          seed: seed,
          depth: depth,
        ),
      1 =>
        RequestUpdateCustomerEmailAddressResultInvalidCredentialsErrorMockData.single(
          seed: seed,
          depth: depth,
        ),
      2 =>
        RequestUpdateCustomerEmailAddressResultNativeAuthStrategyErrorMockData.single(
          seed: seed,
          depth: depth,
        ),
      3 => RequestUpdateCustomerEmailAddressResultSuccessMockData.single(
        seed: seed,
        depth: depth,
      ),
      _ => throw StateError('seed outside the rotation'),
    };
  }

  static RequestUpdateCustomerEmailAddressResult? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RequestUpdateCustomerEmailAddressResult> list({int count = 10}) {
    return List<RequestUpdateCustomerEmailAddressResult>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class RequestUpdateCustomerEmailAddressResultWireFixtures {
  RequestUpdateCustomerEmailAddressResultWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return RequestUpdateCustomerEmailAddressResultMockData.single(seed: seed)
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
    maps.add(
      Map<String, Object?>.of(base)..remove('emailAddressConflictError'),
    );
    final base1 = validMap(seed: 1);
    maps.add(Map<String, Object?>.of(base1)..remove('invalidCredentialsError'));
    final base2 = validMap(seed: 2);
    maps.add(Map<String, Object?>.of(base2)..remove('nativeAuthStrategyError'));
    final base3 = validMap(seed: 3);
    maps.add(Map<String, Object?>.of(base3)..remove('success'));
    return maps;
  }
}

class RequestUpdateCustomerEmailAddressResultEmailAddressConflictErrorMockData {
  RequestUpdateCustomerEmailAddressResultEmailAddressConflictErrorMockData._();

  static RequestUpdateCustomerEmailAddressResultEmailAddressConflictError
  single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'RequestUpdateCustomerEmailAddressResultEmailAddressConflictErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return RequestUpdateCustomerEmailAddressResultEmailAddressConflictError.fromTrusted(
      emailAddressConflictError: EmailAddressConflictErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static RequestUpdateCustomerEmailAddressResultEmailAddressConflictError?
  maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RequestUpdateCustomerEmailAddressResultEmailAddressConflictError>
  list({int count = 10}) {
    return List<
      RequestUpdateCustomerEmailAddressResultEmailAddressConflictError
    >.generate(count, (index) => single(seed: index));
  }
}

class RequestUpdateCustomerEmailAddressResultEmailAddressConflictErrorWireFixtures {
  RequestUpdateCustomerEmailAddressResultEmailAddressConflictErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return RequestUpdateCustomerEmailAddressResultEmailAddressConflictErrorMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(
      Map<String, Object?>.of(base)..remove('emailAddressConflictError'),
    );
    return maps;
  }
}

class RequestUpdateCustomerEmailAddressResultInvalidCredentialsErrorMockData {
  RequestUpdateCustomerEmailAddressResultInvalidCredentialsErrorMockData._();

  static RequestUpdateCustomerEmailAddressResultInvalidCredentialsError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'RequestUpdateCustomerEmailAddressResultInvalidCredentialsErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return RequestUpdateCustomerEmailAddressResultInvalidCredentialsError.fromTrusted(
      invalidCredentialsError: InvalidCredentialsErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static RequestUpdateCustomerEmailAddressResultInvalidCredentialsError?
  maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RequestUpdateCustomerEmailAddressResultInvalidCredentialsError>
  list({int count = 10}) {
    return List<
      RequestUpdateCustomerEmailAddressResultInvalidCredentialsError
    >.generate(count, (index) => single(seed: index));
  }
}

class RequestUpdateCustomerEmailAddressResultInvalidCredentialsErrorWireFixtures {
  RequestUpdateCustomerEmailAddressResultInvalidCredentialsErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return RequestUpdateCustomerEmailAddressResultInvalidCredentialsErrorMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('invalidCredentialsError'));
    return maps;
  }
}

class RequestUpdateCustomerEmailAddressResultNativeAuthStrategyErrorMockData {
  RequestUpdateCustomerEmailAddressResultNativeAuthStrategyErrorMockData._();

  static RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'RequestUpdateCustomerEmailAddressResultNativeAuthStrategyErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: NativeAuthStrategyErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError?
  maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError>
  list({int count = 10}) {
    return List<
      RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError
    >.generate(count, (index) => single(seed: index));
  }
}

class RequestUpdateCustomerEmailAddressResultNativeAuthStrategyErrorWireFixtures {
  RequestUpdateCustomerEmailAddressResultNativeAuthStrategyErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return RequestUpdateCustomerEmailAddressResultNativeAuthStrategyErrorMockData.single(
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

class RequestUpdateCustomerEmailAddressResultSuccessMockData {
  RequestUpdateCustomerEmailAddressResultSuccessMockData._();

  static RequestUpdateCustomerEmailAddressResultSuccess single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'RequestUpdateCustomerEmailAddressResultSuccessMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return RequestUpdateCustomerEmailAddressResultSuccess.fromTrusted(
      success: SuccessMockData.single(seed: seed, depth: depth + 1),
    );
  }

  static RequestUpdateCustomerEmailAddressResultSuccess? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RequestUpdateCustomerEmailAddressResultSuccess> list({
    int count = 10,
  }) {
    return List<RequestUpdateCustomerEmailAddressResultSuccess>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class RequestUpdateCustomerEmailAddressResultSuccessWireFixtures {
  RequestUpdateCustomerEmailAddressResultSuccessWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return RequestUpdateCustomerEmailAddressResultSuccessMockData.single(
      seed: seed,
    ).toWire();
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

/// Typed lenses over [RequestUpdateCustomerEmailAddressResultEmailAddressConflictError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `RequestUpdateCustomerEmailAddressResultEmailAddressConflictError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RequestUpdateCustomerEmailAddressResultEmailAddressConflictErrorLenses {
  const RequestUpdateCustomerEmailAddressResultEmailAddressConflictErrorLenses();

  ZorphyLens<
    RequestUpdateCustomerEmailAddressResultEmailAddressConflictError,
    EmailAddressConflictError
  >
  get emailAddressConflictError =>
      const ZorphyLens<
        RequestUpdateCustomerEmailAddressResultEmailAddressConflictError,
        EmailAddressConflictError
      >(
        path: RequestUpdateCustomerEmailAddressResultEmailAddressConflictError
            .emailAddressConflictErrorPointer,
        get: _getEmailAddressConflictError,
        set: _setEmailAddressConflictError,
      );

  static EmailAddressConflictError _getEmailAddressConflictError(
    RequestUpdateCustomerEmailAddressResultEmailAddressConflictError root,
  ) => root.emailAddressConflictError;

  static RequestUpdateCustomerEmailAddressResultEmailAddressConflictError
  _setEmailAddressConflictError(
    RequestUpdateCustomerEmailAddressResultEmailAddressConflictError root,
    EmailAddressConflictError value,
  ) => root.copyWith(emailAddressConflictError: value);
}

/// Typed lenses over [RequestUpdateCustomerEmailAddressResultInvalidCredentialsError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `RequestUpdateCustomerEmailAddressResultInvalidCredentialsError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RequestUpdateCustomerEmailAddressResultInvalidCredentialsErrorLenses {
  const RequestUpdateCustomerEmailAddressResultInvalidCredentialsErrorLenses();

  ZorphyLens<
    RequestUpdateCustomerEmailAddressResultInvalidCredentialsError,
    InvalidCredentialsError
  >
  get invalidCredentialsError =>
      const ZorphyLens<
        RequestUpdateCustomerEmailAddressResultInvalidCredentialsError,
        InvalidCredentialsError
      >(
        path: RequestUpdateCustomerEmailAddressResultInvalidCredentialsError
            .invalidCredentialsErrorPointer,
        get: _getInvalidCredentialsError,
        set: _setInvalidCredentialsError,
      );

  static InvalidCredentialsError _getInvalidCredentialsError(
    RequestUpdateCustomerEmailAddressResultInvalidCredentialsError root,
  ) => root.invalidCredentialsError;

  static RequestUpdateCustomerEmailAddressResultInvalidCredentialsError
  _setInvalidCredentialsError(
    RequestUpdateCustomerEmailAddressResultInvalidCredentialsError root,
    InvalidCredentialsError value,
  ) => root.copyWith(invalidCredentialsError: value);
}

/// Typed lenses over [RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RequestUpdateCustomerEmailAddressResultNativeAuthStrategyErrorLenses {
  const RequestUpdateCustomerEmailAddressResultNativeAuthStrategyErrorLenses();

  ZorphyLens<
    RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError,
    NativeAuthStrategyError
  >
  get nativeAuthStrategyError =>
      const ZorphyLens<
        RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError,
        NativeAuthStrategyError
      >(
        path: RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError
            .nativeAuthStrategyErrorPointer,
        get: _getNativeAuthStrategyError,
        set: _setNativeAuthStrategyError,
      );

  static NativeAuthStrategyError _getNativeAuthStrategyError(
    RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError root,
  ) => root.nativeAuthStrategyError;

  static RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError
  _setNativeAuthStrategyError(
    RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError root,
    NativeAuthStrategyError value,
  ) => root.copyWith(nativeAuthStrategyError: value);
}

/// Typed lenses over [RequestUpdateCustomerEmailAddressResultSuccess] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `RequestUpdateCustomerEmailAddressResultSuccess.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RequestUpdateCustomerEmailAddressResultSuccessLenses {
  const RequestUpdateCustomerEmailAddressResultSuccessLenses();

  ZorphyLens<RequestUpdateCustomerEmailAddressResultSuccess, Success>
  get success =>
      const ZorphyLens<RequestUpdateCustomerEmailAddressResultSuccess, Success>(
        path: RequestUpdateCustomerEmailAddressResultSuccess.successPointer,
        get: _getSuccess,
        set: _setSuccess,
      );

  static Success _getSuccess(
    RequestUpdateCustomerEmailAddressResultSuccess root,
  ) => root.success;

  static RequestUpdateCustomerEmailAddressResultSuccess _setSuccess(
    RequestUpdateCustomerEmailAddressResultSuccess root,
    Success value,
  ) => root.copyWith(success: value);
}

/// Typed field descriptors over [RequestUpdateCustomerEmailAddressResultEmailAddressConflictError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RequestUpdateCustomerEmailAddressResultEmailAddressConflictErrorFields.all`.
abstract final class RequestUpdateCustomerEmailAddressResultEmailAddressConflictErrorFields {
  static const ZorphyField<
    RequestUpdateCustomerEmailAddressResultEmailAddressConflictError,
    EmailAddressConflictError
  >
  emailAddressConflictError =
      ZorphyField<
        RequestUpdateCustomerEmailAddressResultEmailAddressConflictError,
        EmailAddressConflictError
      >(
        name: 'emailAddressConflictError',
        jsonKey: 'emailAddressConflictError',
        pointer:
            RequestUpdateCustomerEmailAddressResultEmailAddressConflictError
                .emailAddressConflictErrorPointer,
        get: _getEmailAddressConflictError,
        set: _setEmailAddressConflictError,
      );

  static final List<
    ZorphyField<
      RequestUpdateCustomerEmailAddressResultEmailAddressConflictError,
      Object?
    >
  >
  all = List.unmodifiable([emailAddressConflictError.asObject]);

  static EmailAddressConflictError _getEmailAddressConflictError(
    RequestUpdateCustomerEmailAddressResultEmailAddressConflictError root,
  ) => root.emailAddressConflictError;

  static RequestUpdateCustomerEmailAddressResultEmailAddressConflictError
  _setEmailAddressConflictError(
    RequestUpdateCustomerEmailAddressResultEmailAddressConflictError root,
    EmailAddressConflictError value,
  ) => root.copyWith(emailAddressConflictError: value);
}

/// Typed field descriptors over [RequestUpdateCustomerEmailAddressResultInvalidCredentialsError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RequestUpdateCustomerEmailAddressResultInvalidCredentialsErrorFields.all`.
abstract final class RequestUpdateCustomerEmailAddressResultInvalidCredentialsErrorFields {
  static const ZorphyField<
    RequestUpdateCustomerEmailAddressResultInvalidCredentialsError,
    InvalidCredentialsError
  >
  invalidCredentialsError =
      ZorphyField<
        RequestUpdateCustomerEmailAddressResultInvalidCredentialsError,
        InvalidCredentialsError
      >(
        name: 'invalidCredentialsError',
        jsonKey: 'invalidCredentialsError',
        pointer: RequestUpdateCustomerEmailAddressResultInvalidCredentialsError
            .invalidCredentialsErrorPointer,
        get: _getInvalidCredentialsError,
        set: _setInvalidCredentialsError,
      );

  static final List<
    ZorphyField<
      RequestUpdateCustomerEmailAddressResultInvalidCredentialsError,
      Object?
    >
  >
  all = List.unmodifiable([invalidCredentialsError.asObject]);

  static InvalidCredentialsError _getInvalidCredentialsError(
    RequestUpdateCustomerEmailAddressResultInvalidCredentialsError root,
  ) => root.invalidCredentialsError;

  static RequestUpdateCustomerEmailAddressResultInvalidCredentialsError
  _setInvalidCredentialsError(
    RequestUpdateCustomerEmailAddressResultInvalidCredentialsError root,
    InvalidCredentialsError value,
  ) => root.copyWith(invalidCredentialsError: value);
}

/// Typed field descriptors over [RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RequestUpdateCustomerEmailAddressResultNativeAuthStrategyErrorFields.all`.
abstract final class RequestUpdateCustomerEmailAddressResultNativeAuthStrategyErrorFields {
  static const ZorphyField<
    RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError,
    NativeAuthStrategyError
  >
  nativeAuthStrategyError =
      ZorphyField<
        RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError,
        NativeAuthStrategyError
      >(
        name: 'nativeAuthStrategyError',
        jsonKey: 'nativeAuthStrategyError',
        pointer: RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError
            .nativeAuthStrategyErrorPointer,
        get: _getNativeAuthStrategyError,
        set: _setNativeAuthStrategyError,
      );

  static final List<
    ZorphyField<
      RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError,
      Object?
    >
  >
  all = List.unmodifiable([nativeAuthStrategyError.asObject]);

  static NativeAuthStrategyError _getNativeAuthStrategyError(
    RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError root,
  ) => root.nativeAuthStrategyError;

  static RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError
  _setNativeAuthStrategyError(
    RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError root,
    NativeAuthStrategyError value,
  ) => root.copyWith(nativeAuthStrategyError: value);
}

/// Typed field descriptors over [RequestUpdateCustomerEmailAddressResultSuccess] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RequestUpdateCustomerEmailAddressResultSuccessFields.all`.
abstract final class RequestUpdateCustomerEmailAddressResultSuccessFields {
  static const ZorphyField<
    RequestUpdateCustomerEmailAddressResultSuccess,
    Success
  >
  success =
      ZorphyField<RequestUpdateCustomerEmailAddressResultSuccess, Success>(
        name: 'success',
        jsonKey: 'success',
        pointer: RequestUpdateCustomerEmailAddressResultSuccess.successPointer,
        get: _getSuccess,
        set: _setSuccess,
      );

  static final List<
    ZorphyField<RequestUpdateCustomerEmailAddressResultSuccess, Object?>
  >
  all = List.unmodifiable([success.asObject]);

  static Success _getSuccess(
    RequestUpdateCustomerEmailAddressResultSuccess root,
  ) => root.success;

  static RequestUpdateCustomerEmailAddressResultSuccess _setSuccess(
    RequestUpdateCustomerEmailAddressResultSuccess root,
    Success value,
  ) => root.copyWith(success: value);
}

/// The reflection-free value descriptor for [RequestUpdateCustomerEmailAddressResultEmailAddressConflictError] (arrrrny/zorphy#1167).
final class _RequestUpdateCustomerEmailAddressResultEmailAddressConflictErrorDescriptor
    implements
        ZorphyValueDescriptor<
          RequestUpdateCustomerEmailAddressResultEmailAddressConflictError
        > {
  const _RequestUpdateCustomerEmailAddressResultEmailAddressConflictErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<
      RequestUpdateCustomerEmailAddressResultEmailAddressConflictError,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      RequestUpdateCustomerEmailAddressResultEmailAddressConflictError,
      Object?
    >(
      'emailAddressConflictError',
      (entity) => entity.emailAddressConflictError,
      (entity, value) => entity.copyWith(
        emailAddressConflictError: value as EmailAddressConflictError,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    RequestUpdateCustomerEmailAddressResultEmailAddressConflictError
        .emailAddressConflictErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    RequestUpdateCustomerEmailAddressResultEmailAddressConflictError
        .emailAddressConflictErrorPointer,
  ];

  String get typeName {
    return 'RequestUpdateCustomerEmailAddressResultEmailAddressConflictError';
  }

  List<
    ZorphyDescriptorField<
      RequestUpdateCustomerEmailAddressResultEmailAddressConflictError,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        RequestUpdateCustomerEmailAddressResultEmailAddressConflictError,
        Object?
      >(
        'emailAddressConflictError',
        (entity) => entity.emailAddressConflictError,
        (entity, value) => entity.copyWith(
          emailAddressConflictError: value as EmailAddressConflictError,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    RequestUpdateCustomerEmailAddressResultEmailAddressConflictError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<
    RequestUpdateCustomerEmailAddressResultEmailAddressConflictError
  >
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return RequestUpdateCustomerEmailAddressResultEmailAddressConflictError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    RequestUpdateCustomerEmailAddressResultEmailAddressConflictError,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    RequestUpdateCustomerEmailAddressResultEmailAddressConflictError,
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

/// The reflection-free value descriptor for [RequestUpdateCustomerEmailAddressResultInvalidCredentialsError] (arrrrny/zorphy#1167).
final class _RequestUpdateCustomerEmailAddressResultInvalidCredentialsErrorDescriptor
    implements
        ZorphyValueDescriptor<
          RequestUpdateCustomerEmailAddressResultInvalidCredentialsError
        > {
  const _RequestUpdateCustomerEmailAddressResultInvalidCredentialsErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<
      RequestUpdateCustomerEmailAddressResultInvalidCredentialsError,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      RequestUpdateCustomerEmailAddressResultInvalidCredentialsError,
      Object?
    >(
      'invalidCredentialsError',
      (entity) => entity.invalidCredentialsError,
      (entity, value) => entity.copyWith(
        invalidCredentialsError: value as InvalidCredentialsError,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    RequestUpdateCustomerEmailAddressResultInvalidCredentialsError
        .invalidCredentialsErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    RequestUpdateCustomerEmailAddressResultInvalidCredentialsError
        .invalidCredentialsErrorPointer,
  ];

  String get typeName {
    return 'RequestUpdateCustomerEmailAddressResultInvalidCredentialsError';
  }

  List<
    ZorphyDescriptorField<
      RequestUpdateCustomerEmailAddressResultInvalidCredentialsError,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        RequestUpdateCustomerEmailAddressResultInvalidCredentialsError,
        Object?
      >(
        'invalidCredentialsError',
        (entity) => entity.invalidCredentialsError,
        (entity, value) => entity.copyWith(
          invalidCredentialsError: value as InvalidCredentialsError,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    RequestUpdateCustomerEmailAddressResultInvalidCredentialsError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<
    RequestUpdateCustomerEmailAddressResultInvalidCredentialsError
  >
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return RequestUpdateCustomerEmailAddressResultInvalidCredentialsError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    RequestUpdateCustomerEmailAddressResultInvalidCredentialsError,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    RequestUpdateCustomerEmailAddressResultInvalidCredentialsError,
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

/// The reflection-free value descriptor for [RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError] (arrrrny/zorphy#1167).
final class _RequestUpdateCustomerEmailAddressResultNativeAuthStrategyErrorDescriptor
    implements
        ZorphyValueDescriptor<
          RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError
        > {
  const _RequestUpdateCustomerEmailAddressResultNativeAuthStrategyErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<
      RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError,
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
    RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError
        .nativeAuthStrategyErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError
        .nativeAuthStrategyErrorPointer,
  ];

  String get typeName {
    return 'RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError';
  }

  List<
    ZorphyDescriptorField<
      RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError,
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
    RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<
    RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError
  >
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError,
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

/// The reflection-free value descriptor for [RequestUpdateCustomerEmailAddressResultSuccess] (arrrrny/zorphy#1167).
final class _RequestUpdateCustomerEmailAddressResultSuccessDescriptor
    implements
        ZorphyValueDescriptor<RequestUpdateCustomerEmailAddressResultSuccess> {
  const _RequestUpdateCustomerEmailAddressResultSuccessDescriptor._();

  static final List<
    ZorphyDescriptorField<
      RequestUpdateCustomerEmailAddressResultSuccess,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      RequestUpdateCustomerEmailAddressResultSuccess,
      Object?
    >(
      'success',
      (entity) => entity.success,
      (entity, value) => entity.copyWith(success: value as Success),
    )),
  ];

  static final List<String> _descriptorPointers = [
    RequestUpdateCustomerEmailAddressResultSuccess.successPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    RequestUpdateCustomerEmailAddressResultSuccess.successPointer,
  ];

  String get typeName {
    return 'RequestUpdateCustomerEmailAddressResultSuccess';
  }

  List<
    ZorphyDescriptorField<
      RequestUpdateCustomerEmailAddressResultSuccess,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        RequestUpdateCustomerEmailAddressResultSuccess,
        Object?
      >(
        'success',
        (entity) => entity.success,
        (entity, value) => entity.copyWith(success: value as Success),
      ),
    ];
  }

  Map<String, Object?> toWire(
    RequestUpdateCustomerEmailAddressResultSuccess entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<RequestUpdateCustomerEmailAddressResultSuccess> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return RequestUpdateCustomerEmailAddressResultSuccess.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    RequestUpdateCustomerEmailAddressResultSuccess,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    RequestUpdateCustomerEmailAddressResultSuccess,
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

/// The reflection-free value descriptor for [RequestUpdateCustomerEmailAddressResult] (arrrrny/zorphy#1167).
final class _RequestUpdateCustomerEmailAddressResultDescriptor
    implements ZorphyValueDescriptor<RequestUpdateCustomerEmailAddressResult> {
  const _RequestUpdateCustomerEmailAddressResultDescriptor._();

  static final List<
    ZorphyDescriptorField<RequestUpdateCustomerEmailAddressResult, Object?>
  >
  _descriptorAllFields = [];

  static final List<String> _descriptorPointers = [];

  static final List<String> _descriptorWirePointers = [];

  String get typeName {
    return 'RequestUpdateCustomerEmailAddressResult';
  }

  List<ZorphyDescriptorField<RequestUpdateCustomerEmailAddressResult, Object?>>
  get fields {
    return [];
  }

  Map<String, Object?> toWire(RequestUpdateCustomerEmailAddressResult entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<RequestUpdateCustomerEmailAddressResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return RequestUpdateCustomerEmailAddressResult.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<RequestUpdateCustomerEmailAddressResult, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    RequestUpdateCustomerEmailAddressResult,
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

extension RequestUpdateCustomerEmailAddressResultWhenE
    on RequestUpdateCustomerEmailAddressResult {
  T when<T>({
    required T Function(
      RequestUpdateCustomerEmailAddressResultEmailAddressConflictError,
    )
    requestUpdateCustomerEmailAddressResultEmailAddressConflictError,
    required T Function(
      RequestUpdateCustomerEmailAddressResultInvalidCredentialsError,
    )
    requestUpdateCustomerEmailAddressResultInvalidCredentialsError,
    required T Function(
      RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError,
    )
    requestUpdateCustomerEmailAddressResultNativeAuthStrategyError,
    required T Function(RequestUpdateCustomerEmailAddressResultSuccess)
    requestUpdateCustomerEmailAddressResultSuccess,
  }) {
    return switch (this) {
      RequestUpdateCustomerEmailAddressResultEmailAddressConflictError value =>
        requestUpdateCustomerEmailAddressResultEmailAddressConflictError(value),
      RequestUpdateCustomerEmailAddressResultInvalidCredentialsError value =>
        requestUpdateCustomerEmailAddressResultInvalidCredentialsError(value),
      RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError value =>
        requestUpdateCustomerEmailAddressResultNativeAuthStrategyError(value),
      RequestUpdateCustomerEmailAddressResultSuccess value =>
        requestUpdateCustomerEmailAddressResultSuccess(value),
    };
  }

  T maybeWhen<T>({
    T Function(
      RequestUpdateCustomerEmailAddressResultEmailAddressConflictError,
    )?
    requestUpdateCustomerEmailAddressResultEmailAddressConflictError,
    T Function(RequestUpdateCustomerEmailAddressResultInvalidCredentialsError)?
    requestUpdateCustomerEmailAddressResultInvalidCredentialsError,
    T Function(RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError)?
    requestUpdateCustomerEmailAddressResultNativeAuthStrategyError,
    T Function(RequestUpdateCustomerEmailAddressResultSuccess)?
    requestUpdateCustomerEmailAddressResultSuccess,
    required T Function() orElse,
  }) {
    final self = this;
    if (self
        is RequestUpdateCustomerEmailAddressResultEmailAddressConflictError) {
      final callback =
          requestUpdateCustomerEmailAddressResultEmailAddressConflictError;
      return callback == null ? orElse() : callback(self);
    }
    if (self
        is RequestUpdateCustomerEmailAddressResultInvalidCredentialsError) {
      final callback =
          requestUpdateCustomerEmailAddressResultInvalidCredentialsError;
      return callback == null ? orElse() : callback(self);
    }
    if (self
        is RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError) {
      final callback =
          requestUpdateCustomerEmailAddressResultNativeAuthStrategyError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is RequestUpdateCustomerEmailAddressResultSuccess) {
      final callback = requestUpdateCustomerEmailAddressResultSuccess;
      return callback == null ? orElse() : callback(self);
    }
    return orElse();
  }
}

extension RequestUpdateCustomerEmailAddressResultEmailAddressConflictErrorMorphing
    on RequestUpdateCustomerEmailAddressResultEmailAddressConflictError {
  RequestUpdateCustomerEmailAddressResultInvalidCredentialsError
  changeToRequestUpdateCustomerEmailAddressResultInvalidCredentialsError({
    required InvalidCredentialsError invalidCredentialsError,
  }) {
    return RequestUpdateCustomerEmailAddressResultInvalidCredentialsError.fromTrusted(
      invalidCredentialsError: invalidCredentialsError,
    );
  }

  RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError
  changeToRequestUpdateCustomerEmailAddressResultNativeAuthStrategyError({
    required NativeAuthStrategyError nativeAuthStrategyError,
  }) {
    return RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: nativeAuthStrategyError,
    );
  }

  RequestUpdateCustomerEmailAddressResultSuccess
  changeToRequestUpdateCustomerEmailAddressResultSuccess({
    required Success success,
  }) {
    return RequestUpdateCustomerEmailAddressResultSuccess.fromTrusted(
      success: success,
    );
  }
}

extension RequestUpdateCustomerEmailAddressResultInvalidCredentialsErrorMorphing
    on RequestUpdateCustomerEmailAddressResultInvalidCredentialsError {
  RequestUpdateCustomerEmailAddressResultEmailAddressConflictError
  changeToRequestUpdateCustomerEmailAddressResultEmailAddressConflictError({
    required EmailAddressConflictError emailAddressConflictError,
  }) {
    return RequestUpdateCustomerEmailAddressResultEmailAddressConflictError.fromTrusted(
      emailAddressConflictError: emailAddressConflictError,
    );
  }

  RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError
  changeToRequestUpdateCustomerEmailAddressResultNativeAuthStrategyError({
    required NativeAuthStrategyError nativeAuthStrategyError,
  }) {
    return RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: nativeAuthStrategyError,
    );
  }

  RequestUpdateCustomerEmailAddressResultSuccess
  changeToRequestUpdateCustomerEmailAddressResultSuccess({
    required Success success,
  }) {
    return RequestUpdateCustomerEmailAddressResultSuccess.fromTrusted(
      success: success,
    );
  }
}

extension RequestUpdateCustomerEmailAddressResultNativeAuthStrategyErrorMorphing
    on RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError {
  RequestUpdateCustomerEmailAddressResultEmailAddressConflictError
  changeToRequestUpdateCustomerEmailAddressResultEmailAddressConflictError({
    required EmailAddressConflictError emailAddressConflictError,
  }) {
    return RequestUpdateCustomerEmailAddressResultEmailAddressConflictError.fromTrusted(
      emailAddressConflictError: emailAddressConflictError,
    );
  }

  RequestUpdateCustomerEmailAddressResultInvalidCredentialsError
  changeToRequestUpdateCustomerEmailAddressResultInvalidCredentialsError({
    required InvalidCredentialsError invalidCredentialsError,
  }) {
    return RequestUpdateCustomerEmailAddressResultInvalidCredentialsError.fromTrusted(
      invalidCredentialsError: invalidCredentialsError,
    );
  }

  RequestUpdateCustomerEmailAddressResultSuccess
  changeToRequestUpdateCustomerEmailAddressResultSuccess({
    required Success success,
  }) {
    return RequestUpdateCustomerEmailAddressResultSuccess.fromTrusted(
      success: success,
    );
  }
}

extension RequestUpdateCustomerEmailAddressResultSuccessMorphing
    on RequestUpdateCustomerEmailAddressResultSuccess {
  RequestUpdateCustomerEmailAddressResultEmailAddressConflictError
  changeToRequestUpdateCustomerEmailAddressResultEmailAddressConflictError({
    required EmailAddressConflictError emailAddressConflictError,
  }) {
    return RequestUpdateCustomerEmailAddressResultEmailAddressConflictError.fromTrusted(
      emailAddressConflictError: emailAddressConflictError,
    );
  }

  RequestUpdateCustomerEmailAddressResultInvalidCredentialsError
  changeToRequestUpdateCustomerEmailAddressResultInvalidCredentialsError({
    required InvalidCredentialsError invalidCredentialsError,
  }) {
    return RequestUpdateCustomerEmailAddressResultInvalidCredentialsError.fromTrusted(
      invalidCredentialsError: invalidCredentialsError,
    );
  }

  RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError
  changeToRequestUpdateCustomerEmailAddressResultNativeAuthStrategyError({
    required NativeAuthStrategyError nativeAuthStrategyError,
  }) {
    return RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: nativeAuthStrategyError,
    );
  }
}

final class RequestUpdateCustomerEmailAddressResultWireCodecs {
  RequestUpdateCustomerEmailAddressResultWireCodecs._();

  static final ZorphyWireCodecTable<RequestUpdateCustomerEmailAddressResult>
  table = ZorphyWireCodecTable<RequestUpdateCustomerEmailAddressResult>(<
    ZorphyWireCodecEntry<RequestUpdateCustomerEmailAddressResult>
  >[
    ZorphyWireCodecEntry<RequestUpdateCustomerEmailAddressResult>(
      typeName: 'request_update_customer_email_address_result_email_address_conflict_error',
      matches: (Object? value) =>
          value
              is RequestUpdateCustomerEmailAddressResultEmailAddressConflictError,
      encode: (RequestUpdateCustomerEmailAddressResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          RequestUpdateCustomerEmailAddressResultEmailAddressConflictError.fromWire(
            wire,
          ).valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              RequestUpdateCustomerEmailAddressResultEmailAddressConflictError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<RequestUpdateCustomerEmailAddressResult>(
      typeName: 'request_update_customer_email_address_result_invalid_credentials_error',
      matches: (Object? value) =>
          value
              is RequestUpdateCustomerEmailAddressResultInvalidCredentialsError,
      encode: (RequestUpdateCustomerEmailAddressResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          RequestUpdateCustomerEmailAddressResultInvalidCredentialsError.fromWire(
            wire,
          ).valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              RequestUpdateCustomerEmailAddressResultInvalidCredentialsError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<RequestUpdateCustomerEmailAddressResult>(
      typeName: 'request_update_customer_email_address_result_native_auth_strategy_error',
      matches: (Object? value) =>
          value
              is RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError,
      encode: (RequestUpdateCustomerEmailAddressResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError.fromWire(
            wire,
          ).valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              RequestUpdateCustomerEmailAddressResultNativeAuthStrategyError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<RequestUpdateCustomerEmailAddressResult>(
      typeName: 'request_update_customer_email_address_result_success',
      matches: (Object? value) =>
          value is RequestUpdateCustomerEmailAddressResultSuccess,
      encode: (RequestUpdateCustomerEmailAddressResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          RequestUpdateCustomerEmailAddressResultSuccess.fromWire(wire)
              .valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              RequestUpdateCustomerEmailAddressResultSuccess.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
  ]);
}
