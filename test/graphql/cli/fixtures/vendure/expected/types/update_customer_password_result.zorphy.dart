// dart format width=80
part of 'update_customer_password_result.dart';

// ignore_for_file: type=lint
sealed class UpdateCustomerPasswordResult
    implements
        ZorphyUnionBase,
        ZorphyBoundedWireEncodable,
        UpdateCustomerPasswordResultGraphqlWire {
  const UpdateCustomerPasswordResult();

  static const ZorphyValueDescriptor<UpdateCustomerPasswordResult> descriptor =
      _UpdateCustomerPasswordResultDescriptor._();

  static const String invalidCredentialsErrorPointer =
      '/invalidCredentialsError';

  static const String nativeAuthStrategyErrorPointer =
      '/nativeAuthStrategyError';

  static const String passwordValidationErrorPointer =
      '/passwordValidationError';

  static const String successPointer = '/success';

  static ZorphyBoundaryResult<UpdateCustomerPasswordResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final Object? tag = raw['kind'];
    if (tag is String) {
      switch (tag) {
        case 'update_customer_password_result_invalid_credentials_error':
          return UpdateCustomerPasswordResultInvalidCredentialsError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<UpdateCustomerPasswordResult>>(
            (value) => BoundaryOk<UpdateCustomerPasswordResult>(value),
            (error) => BoundaryErr<UpdateCustomerPasswordResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'update_customer_password_result_native_auth_strategy_error':
          return UpdateCustomerPasswordResultNativeAuthStrategyError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<UpdateCustomerPasswordResult>>(
            (value) => BoundaryOk<UpdateCustomerPasswordResult>(value),
            (error) => BoundaryErr<UpdateCustomerPasswordResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'update_customer_password_result_password_validation_error':
          return UpdateCustomerPasswordResultPasswordValidationError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<UpdateCustomerPasswordResult>>(
            (value) => BoundaryOk<UpdateCustomerPasswordResult>(value),
            (error) => BoundaryErr<UpdateCustomerPasswordResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'update_customer_password_result_success':
          return UpdateCustomerPasswordResultSuccess.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<UpdateCustomerPasswordResult>>(
            (value) => BoundaryOk<UpdateCustomerPasswordResult>(value),
            (error) => BoundaryErr<UpdateCustomerPasswordResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
      }
    }
    return BoundaryErr<UpdateCustomerPasswordResult>(
      targetType: 'UpdateCustomerPasswordResult',
      violations: <FieldViolation>[
        FieldViolation(
          path: '/kind',
          expected: 'String (one of: update_customer_password_result_invalid_credentials_error, update_customer_password_result_native_auth_strategy_error, update_customer_password_result_password_validation_error, update_customer_password_result_success)',
          actual: _boundaryDescribe(tag),
        ),
      ],
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64});
  static ZorphyBoundaryResult<UpdateCustomerPasswordResult> fromJson(
    Map<String, dynamic> json,
  ) {
    return UpdateCustomerPasswordResult.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateCustomerPasswordResult].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UpdateCustomerPasswordResult, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      invalidCredentialsErrorPointer =>
        ZorphyLens<UpdateCustomerPasswordResult, Object?>(
          path: invalidCredentialsErrorPointer,
          get: (root) => switch (root) {
            UpdateCustomerPasswordResultInvalidCredentialsError _node =>
              _node.invalidCredentialsError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            UpdateCustomerPasswordResultInvalidCredentialsError _node =>
              _node.copyWith(
                invalidCredentialsError: value as InvalidCredentialsError,
              ),
            _ => root,
          },
        ),
      nativeAuthStrategyErrorPointer =>
        ZorphyLens<UpdateCustomerPasswordResult, Object?>(
          path: nativeAuthStrategyErrorPointer,
          get: (root) => switch (root) {
            UpdateCustomerPasswordResultNativeAuthStrategyError _node =>
              _node.nativeAuthStrategyError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            UpdateCustomerPasswordResultNativeAuthStrategyError _node =>
              _node.copyWith(
                nativeAuthStrategyError: value as NativeAuthStrategyError,
              ),
            _ => root,
          },
        ),
      passwordValidationErrorPointer =>
        ZorphyLens<UpdateCustomerPasswordResult, Object?>(
          path: passwordValidationErrorPointer,
          get: (root) => switch (root) {
            UpdateCustomerPasswordResultPasswordValidationError _node =>
              _node.passwordValidationError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            UpdateCustomerPasswordResultPasswordValidationError _node =>
              _node.copyWith(
                passwordValidationError: value as PasswordValidationError,
              ),
            _ => root,
          },
        ),
      successPointer => ZorphyLens<UpdateCustomerPasswordResult, Object?>(
        path: successPointer,
        get: (root) => switch (root) {
          UpdateCustomerPasswordResultSuccess _node => _node.success,
          _ => null,
        },
        set: (root, value) => switch (root) {
          UpdateCustomerPasswordResultSuccess _node => _node.copyWith(
            success: value as Success,
          ),
          _ => root,
        },
      ),
      _ => null,
    };
  }
}

final class UpdateCustomerPasswordResultInvalidCredentialsError
    extends UpdateCustomerPasswordResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UpdateCustomerPasswordResultInvalidCredentialsError.fromTrusted({
    required this.invalidCredentialsError,
  });

  final InvalidCredentialsError invalidCredentialsError;

  static const UpdateCustomerPasswordResultInvalidCredentialsErrorLenses
  lenses = UpdateCustomerPasswordResultInvalidCredentialsErrorLenses();

  static const ZorphyValueDescriptor<
    UpdateCustomerPasswordResultInvalidCredentialsError
  >
  descriptor =
      _UpdateCustomerPasswordResultInvalidCredentialsErrorDescriptor._();

  static const String invalidCredentialsErrorPointer =
      '/invalidCredentialsError';

  UpdateCustomerPasswordResultInvalidCredentialsErrorCopyWith get copyWith =>
      _UpdateCustomerPasswordResultInvalidCredentialsErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateCustomerPasswordResultInvalidCredentialsError &&
        this.invalidCredentialsError == other.invalidCredentialsError;
  }

  @override
  int get hashCode => Object.hashAll([invalidCredentialsError]);

  @override
  String toString() =>
      'UpdateCustomerPasswordResultInvalidCredentialsError(invalidCredentialsError: ${invalidCredentialsError})';

  static ZorphyBoundaryResult<
    UpdateCustomerPasswordResultInvalidCredentialsError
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
      return BoundaryErr<UpdateCustomerPasswordResultInvalidCredentialsError>(
        targetType: 'UpdateCustomerPasswordResultInvalidCredentialsError',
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
      return BoundaryErr<UpdateCustomerPasswordResultInvalidCredentialsError>(
        targetType: 'UpdateCustomerPasswordResultInvalidCredentialsError',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateCustomerPasswordResultInvalidCredentialsError>(
      UpdateCustomerPasswordResultInvalidCredentialsError.fromTrusted(
        invalidCredentialsError: _invalidCredentialsError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateCustomerPasswordResultInvalidCredentialsError',
      );
    }
    final map = <String, Object?>{
      'kind': 'update_customer_password_result_invalid_credentials_error',
    };
    map['invalidCredentialsError'] = this.invalidCredentialsError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<
    UpdateCustomerPasswordResultInvalidCredentialsError
  >
  fromJson(Map<String, dynamic> json) {
    return UpdateCustomerPasswordResultInvalidCredentialsError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateCustomerPasswordResultInvalidCredentialsError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    UpdateCustomerPasswordResultInvalidCredentialsError,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      invalidCredentialsErrorPointer =>
        ZorphyLens<
          UpdateCustomerPasswordResultInvalidCredentialsError,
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

abstract interface class UpdateCustomerPasswordResultInvalidCredentialsErrorCopyWith {
  UpdateCustomerPasswordResultInvalidCredentialsError call({
    InvalidCredentialsError? invalidCredentialsError,
  });
}

final class _UpdateCustomerPasswordResultInvalidCredentialsErrorCopyWith
    implements UpdateCustomerPasswordResultInvalidCredentialsErrorCopyWith {
  const _UpdateCustomerPasswordResultInvalidCredentialsErrorCopyWith(
    this._value,
  );

  final UpdateCustomerPasswordResultInvalidCredentialsError _value;

  @override
  UpdateCustomerPasswordResultInvalidCredentialsError call({
    Object? invalidCredentialsError,
  }) {
    _value;
    return UpdateCustomerPasswordResultInvalidCredentialsError.fromTrusted(
      invalidCredentialsError: invalidCredentialsError == null
          ? _value.invalidCredentialsError
          : invalidCredentialsError as InvalidCredentialsError,
    );
  }
}

final class UpdateCustomerPasswordResultNativeAuthStrategyError
    extends UpdateCustomerPasswordResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UpdateCustomerPasswordResultNativeAuthStrategyError.fromTrusted({
    required this.nativeAuthStrategyError,
  });

  final NativeAuthStrategyError nativeAuthStrategyError;

  static const UpdateCustomerPasswordResultNativeAuthStrategyErrorLenses
  lenses = UpdateCustomerPasswordResultNativeAuthStrategyErrorLenses();

  static const ZorphyValueDescriptor<
    UpdateCustomerPasswordResultNativeAuthStrategyError
  >
  descriptor =
      _UpdateCustomerPasswordResultNativeAuthStrategyErrorDescriptor._();

  static const String nativeAuthStrategyErrorPointer =
      '/nativeAuthStrategyError';

  UpdateCustomerPasswordResultNativeAuthStrategyErrorCopyWith get copyWith =>
      _UpdateCustomerPasswordResultNativeAuthStrategyErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateCustomerPasswordResultNativeAuthStrategyError &&
        this.nativeAuthStrategyError == other.nativeAuthStrategyError;
  }

  @override
  int get hashCode => Object.hashAll([nativeAuthStrategyError]);

  @override
  String toString() =>
      'UpdateCustomerPasswordResultNativeAuthStrategyError(nativeAuthStrategyError: ${nativeAuthStrategyError})';

  static ZorphyBoundaryResult<
    UpdateCustomerPasswordResultNativeAuthStrategyError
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
      return BoundaryErr<UpdateCustomerPasswordResultNativeAuthStrategyError>(
        targetType: 'UpdateCustomerPasswordResultNativeAuthStrategyError',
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
      return BoundaryErr<UpdateCustomerPasswordResultNativeAuthStrategyError>(
        targetType: 'UpdateCustomerPasswordResultNativeAuthStrategyError',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateCustomerPasswordResultNativeAuthStrategyError>(
      UpdateCustomerPasswordResultNativeAuthStrategyError.fromTrusted(
        nativeAuthStrategyError: _nativeAuthStrategyError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateCustomerPasswordResultNativeAuthStrategyError',
      );
    }
    final map = <String, Object?>{
      'kind': 'update_customer_password_result_native_auth_strategy_error',
    };
    map['nativeAuthStrategyError'] = this.nativeAuthStrategyError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<
    UpdateCustomerPasswordResultNativeAuthStrategyError
  >
  fromJson(Map<String, dynamic> json) {
    return UpdateCustomerPasswordResultNativeAuthStrategyError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateCustomerPasswordResultNativeAuthStrategyError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    UpdateCustomerPasswordResultNativeAuthStrategyError,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      nativeAuthStrategyErrorPointer =>
        ZorphyLens<
          UpdateCustomerPasswordResultNativeAuthStrategyError,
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

abstract interface class UpdateCustomerPasswordResultNativeAuthStrategyErrorCopyWith {
  UpdateCustomerPasswordResultNativeAuthStrategyError call({
    NativeAuthStrategyError? nativeAuthStrategyError,
  });
}

final class _UpdateCustomerPasswordResultNativeAuthStrategyErrorCopyWith
    implements UpdateCustomerPasswordResultNativeAuthStrategyErrorCopyWith {
  const _UpdateCustomerPasswordResultNativeAuthStrategyErrorCopyWith(
    this._value,
  );

  final UpdateCustomerPasswordResultNativeAuthStrategyError _value;

  @override
  UpdateCustomerPasswordResultNativeAuthStrategyError call({
    Object? nativeAuthStrategyError,
  }) {
    _value;
    return UpdateCustomerPasswordResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: nativeAuthStrategyError == null
          ? _value.nativeAuthStrategyError
          : nativeAuthStrategyError as NativeAuthStrategyError,
    );
  }
}

final class UpdateCustomerPasswordResultPasswordValidationError
    extends UpdateCustomerPasswordResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UpdateCustomerPasswordResultPasswordValidationError.fromTrusted({
    required this.passwordValidationError,
  });

  final PasswordValidationError passwordValidationError;

  static const UpdateCustomerPasswordResultPasswordValidationErrorLenses
  lenses = UpdateCustomerPasswordResultPasswordValidationErrorLenses();

  static const ZorphyValueDescriptor<
    UpdateCustomerPasswordResultPasswordValidationError
  >
  descriptor =
      _UpdateCustomerPasswordResultPasswordValidationErrorDescriptor._();

  static const String passwordValidationErrorPointer =
      '/passwordValidationError';

  UpdateCustomerPasswordResultPasswordValidationErrorCopyWith get copyWith =>
      _UpdateCustomerPasswordResultPasswordValidationErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateCustomerPasswordResultPasswordValidationError &&
        this.passwordValidationError == other.passwordValidationError;
  }

  @override
  int get hashCode => Object.hashAll([passwordValidationError]);

  @override
  String toString() =>
      'UpdateCustomerPasswordResultPasswordValidationError(passwordValidationError: ${passwordValidationError})';

  static ZorphyBoundaryResult<
    UpdateCustomerPasswordResultPasswordValidationError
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
      return BoundaryErr<UpdateCustomerPasswordResultPasswordValidationError>(
        targetType: 'UpdateCustomerPasswordResultPasswordValidationError',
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
        if (!<String>{'passwordValidationError', 'kind'}.contains(key)) {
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
    final Object? raw_passwordValidationError =
        rawMap['passwordValidationError'];
    PasswordValidationError? _passwordValidationError;
    final map_passwordValidationError = _boundaryObject(
      raw_passwordValidationError,
      passwordValidationErrorPointer,
      violations,
    );
    if (map_passwordValidationError != null) {
      PasswordValidationError.fromWire(
        map_passwordValidationError,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _passwordValidationError = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, passwordValidationErrorPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<UpdateCustomerPasswordResultPasswordValidationError>(
        targetType: 'UpdateCustomerPasswordResultPasswordValidationError',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateCustomerPasswordResultPasswordValidationError>(
      UpdateCustomerPasswordResultPasswordValidationError.fromTrusted(
        passwordValidationError: _passwordValidationError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateCustomerPasswordResultPasswordValidationError',
      );
    }
    final map = <String, Object?>{
      'kind': 'update_customer_password_result_password_validation_error',
    };
    map['passwordValidationError'] = this.passwordValidationError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<
    UpdateCustomerPasswordResultPasswordValidationError
  >
  fromJson(Map<String, dynamic> json) {
    return UpdateCustomerPasswordResultPasswordValidationError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateCustomerPasswordResultPasswordValidationError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    UpdateCustomerPasswordResultPasswordValidationError,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      passwordValidationErrorPointer =>
        ZorphyLens<
          UpdateCustomerPasswordResultPasswordValidationError,
          Object?
        >(
          path: passwordValidationErrorPointer,
          get: (root) => root.passwordValidationError,
          set: (root, value) => root.copyWith(
            passwordValidationError: value as PasswordValidationError,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class UpdateCustomerPasswordResultPasswordValidationErrorCopyWith {
  UpdateCustomerPasswordResultPasswordValidationError call({
    PasswordValidationError? passwordValidationError,
  });
}

final class _UpdateCustomerPasswordResultPasswordValidationErrorCopyWith
    implements UpdateCustomerPasswordResultPasswordValidationErrorCopyWith {
  const _UpdateCustomerPasswordResultPasswordValidationErrorCopyWith(
    this._value,
  );

  final UpdateCustomerPasswordResultPasswordValidationError _value;

  @override
  UpdateCustomerPasswordResultPasswordValidationError call({
    Object? passwordValidationError,
  }) {
    _value;
    return UpdateCustomerPasswordResultPasswordValidationError.fromTrusted(
      passwordValidationError: passwordValidationError == null
          ? _value.passwordValidationError
          : passwordValidationError as PasswordValidationError,
    );
  }
}

final class UpdateCustomerPasswordResultSuccess
    extends UpdateCustomerPasswordResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UpdateCustomerPasswordResultSuccess.fromTrusted({
    required this.success,
  });

  final Success success;

  static const UpdateCustomerPasswordResultSuccessLenses lenses =
      UpdateCustomerPasswordResultSuccessLenses();

  static const ZorphyValueDescriptor<UpdateCustomerPasswordResultSuccess>
  descriptor = _UpdateCustomerPasswordResultSuccessDescriptor._();

  static const String successPointer = '/success';

  UpdateCustomerPasswordResultSuccessCopyWith get copyWith =>
      _UpdateCustomerPasswordResultSuccessCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateCustomerPasswordResultSuccess &&
        this.success == other.success;
  }

  @override
  int get hashCode => Object.hashAll([success]);

  @override
  String toString() =>
      'UpdateCustomerPasswordResultSuccess(success: ${success})';

  static ZorphyBoundaryResult<UpdateCustomerPasswordResultSuccess> fromWire(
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
      return BoundaryErr<UpdateCustomerPasswordResultSuccess>(
        targetType: 'UpdateCustomerPasswordResultSuccess',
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
      return BoundaryErr<UpdateCustomerPasswordResultSuccess>(
        targetType: 'UpdateCustomerPasswordResultSuccess',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateCustomerPasswordResultSuccess>(
      UpdateCustomerPasswordResultSuccess.fromTrusted(success: _success!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateCustomerPasswordResultSuccess',
      );
    }
    final map = <String, Object?>{
      'kind': 'update_customer_password_result_success',
    };
    map['success'] = this.success.toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<UpdateCustomerPasswordResultSuccess> fromJson(
    Map<String, dynamic> json,
  ) {
    return UpdateCustomerPasswordResultSuccess.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateCustomerPasswordResultSuccess].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UpdateCustomerPasswordResultSuccess, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      successPointer =>
        ZorphyLens<UpdateCustomerPasswordResultSuccess, Object?>(
          path: successPointer,
          get: (root) => root.success,
          set: (root, value) => root.copyWith(success: value as Success),
        ),
      _ => null,
    };
  }
}

abstract interface class UpdateCustomerPasswordResultSuccessCopyWith {
  UpdateCustomerPasswordResultSuccess call({Success? success});
}

final class _UpdateCustomerPasswordResultSuccessCopyWith
    implements UpdateCustomerPasswordResultSuccessCopyWith {
  const _UpdateCustomerPasswordResultSuccessCopyWith(this._value);

  final UpdateCustomerPasswordResultSuccess _value;

  @override
  UpdateCustomerPasswordResultSuccess call({Object? success}) {
    _value;
    return UpdateCustomerPasswordResultSuccess.fromTrusted(
      success: success == null ? _value.success : success as Success,
    );
  }
}

class UpdateCustomerPasswordResultMockData {
  UpdateCustomerPasswordResultMockData._();

  static UpdateCustomerPasswordResult single({int seed = 0, int depth = 0}) {
    return switch (seed % 4) {
      0 => UpdateCustomerPasswordResultInvalidCredentialsErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      1 => UpdateCustomerPasswordResultNativeAuthStrategyErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      2 => UpdateCustomerPasswordResultPasswordValidationErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      3 => UpdateCustomerPasswordResultSuccessMockData.single(
        seed: seed,
        depth: depth,
      ),
      _ => throw StateError('seed outside the rotation'),
    };
  }

  static UpdateCustomerPasswordResult? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateCustomerPasswordResult> list({int count = 10}) {
    return List<UpdateCustomerPasswordResult>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UpdateCustomerPasswordResultWireFixtures {
  UpdateCustomerPasswordResultWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateCustomerPasswordResultMockData.single(seed: seed).toWire();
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
    maps.add(Map<String, Object?>.of(base)..remove('invalidCredentialsError'));
    final base1 = validMap(seed: 1);
    maps.add(Map<String, Object?>.of(base1)..remove('nativeAuthStrategyError'));
    final base2 = validMap(seed: 2);
    maps.add(Map<String, Object?>.of(base2)..remove('passwordValidationError'));
    final base3 = validMap(seed: 3);
    maps.add(Map<String, Object?>.of(base3)..remove('success'));
    return maps;
  }
}

class UpdateCustomerPasswordResultInvalidCredentialsErrorMockData {
  UpdateCustomerPasswordResultInvalidCredentialsErrorMockData._();

  static UpdateCustomerPasswordResultInvalidCredentialsError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'UpdateCustomerPasswordResultInvalidCredentialsErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return UpdateCustomerPasswordResultInvalidCredentialsError.fromTrusted(
      invalidCredentialsError: InvalidCredentialsErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static UpdateCustomerPasswordResultInvalidCredentialsError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateCustomerPasswordResultInvalidCredentialsError> list({
    int count = 10,
  }) {
    return List<UpdateCustomerPasswordResultInvalidCredentialsError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UpdateCustomerPasswordResultInvalidCredentialsErrorWireFixtures {
  UpdateCustomerPasswordResultInvalidCredentialsErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateCustomerPasswordResultInvalidCredentialsErrorMockData.single(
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

class UpdateCustomerPasswordResultNativeAuthStrategyErrorMockData {
  UpdateCustomerPasswordResultNativeAuthStrategyErrorMockData._();

  static UpdateCustomerPasswordResultNativeAuthStrategyError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'UpdateCustomerPasswordResultNativeAuthStrategyErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return UpdateCustomerPasswordResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: NativeAuthStrategyErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static UpdateCustomerPasswordResultNativeAuthStrategyError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateCustomerPasswordResultNativeAuthStrategyError> list({
    int count = 10,
  }) {
    return List<UpdateCustomerPasswordResultNativeAuthStrategyError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UpdateCustomerPasswordResultNativeAuthStrategyErrorWireFixtures {
  UpdateCustomerPasswordResultNativeAuthStrategyErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateCustomerPasswordResultNativeAuthStrategyErrorMockData.single(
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

class UpdateCustomerPasswordResultPasswordValidationErrorMockData {
  UpdateCustomerPasswordResultPasswordValidationErrorMockData._();

  static UpdateCustomerPasswordResultPasswordValidationError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'UpdateCustomerPasswordResultPasswordValidationErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return UpdateCustomerPasswordResultPasswordValidationError.fromTrusted(
      passwordValidationError: PasswordValidationErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static UpdateCustomerPasswordResultPasswordValidationError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateCustomerPasswordResultPasswordValidationError> list({
    int count = 10,
  }) {
    return List<UpdateCustomerPasswordResultPasswordValidationError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UpdateCustomerPasswordResultPasswordValidationErrorWireFixtures {
  UpdateCustomerPasswordResultPasswordValidationErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateCustomerPasswordResultPasswordValidationErrorMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('passwordValidationError'));
    return maps;
  }
}

class UpdateCustomerPasswordResultSuccessMockData {
  UpdateCustomerPasswordResultSuccessMockData._();

  static UpdateCustomerPasswordResultSuccess single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'UpdateCustomerPasswordResultSuccessMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return UpdateCustomerPasswordResultSuccess.fromTrusted(
      success: SuccessMockData.single(seed: seed, depth: depth + 1),
    );
  }

  static UpdateCustomerPasswordResultSuccess? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateCustomerPasswordResultSuccess> list({int count = 10}) {
    return List<UpdateCustomerPasswordResultSuccess>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UpdateCustomerPasswordResultSuccessWireFixtures {
  UpdateCustomerPasswordResultSuccessWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateCustomerPasswordResultSuccessMockData.single(seed: seed)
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

/// Typed lenses over [UpdateCustomerPasswordResultInvalidCredentialsError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateCustomerPasswordResultInvalidCredentialsError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateCustomerPasswordResultInvalidCredentialsErrorLenses {
  const UpdateCustomerPasswordResultInvalidCredentialsErrorLenses();

  ZorphyLens<
    UpdateCustomerPasswordResultInvalidCredentialsError,
    InvalidCredentialsError
  >
  get invalidCredentialsError =>
      const ZorphyLens<
        UpdateCustomerPasswordResultInvalidCredentialsError,
        InvalidCredentialsError
      >(
        path: UpdateCustomerPasswordResultInvalidCredentialsError
            .invalidCredentialsErrorPointer,
        get: _getInvalidCredentialsError,
        set: _setInvalidCredentialsError,
      );

  static InvalidCredentialsError _getInvalidCredentialsError(
    UpdateCustomerPasswordResultInvalidCredentialsError root,
  ) => root.invalidCredentialsError;

  static UpdateCustomerPasswordResultInvalidCredentialsError
  _setInvalidCredentialsError(
    UpdateCustomerPasswordResultInvalidCredentialsError root,
    InvalidCredentialsError value,
  ) => root.copyWith(invalidCredentialsError: value);
}

/// Typed lenses over [UpdateCustomerPasswordResultNativeAuthStrategyError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateCustomerPasswordResultNativeAuthStrategyError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateCustomerPasswordResultNativeAuthStrategyErrorLenses {
  const UpdateCustomerPasswordResultNativeAuthStrategyErrorLenses();

  ZorphyLens<
    UpdateCustomerPasswordResultNativeAuthStrategyError,
    NativeAuthStrategyError
  >
  get nativeAuthStrategyError =>
      const ZorphyLens<
        UpdateCustomerPasswordResultNativeAuthStrategyError,
        NativeAuthStrategyError
      >(
        path: UpdateCustomerPasswordResultNativeAuthStrategyError
            .nativeAuthStrategyErrorPointer,
        get: _getNativeAuthStrategyError,
        set: _setNativeAuthStrategyError,
      );

  static NativeAuthStrategyError _getNativeAuthStrategyError(
    UpdateCustomerPasswordResultNativeAuthStrategyError root,
  ) => root.nativeAuthStrategyError;

  static UpdateCustomerPasswordResultNativeAuthStrategyError
  _setNativeAuthStrategyError(
    UpdateCustomerPasswordResultNativeAuthStrategyError root,
    NativeAuthStrategyError value,
  ) => root.copyWith(nativeAuthStrategyError: value);
}

/// Typed lenses over [UpdateCustomerPasswordResultPasswordValidationError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateCustomerPasswordResultPasswordValidationError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateCustomerPasswordResultPasswordValidationErrorLenses {
  const UpdateCustomerPasswordResultPasswordValidationErrorLenses();

  ZorphyLens<
    UpdateCustomerPasswordResultPasswordValidationError,
    PasswordValidationError
  >
  get passwordValidationError =>
      const ZorphyLens<
        UpdateCustomerPasswordResultPasswordValidationError,
        PasswordValidationError
      >(
        path: UpdateCustomerPasswordResultPasswordValidationError
            .passwordValidationErrorPointer,
        get: _getPasswordValidationError,
        set: _setPasswordValidationError,
      );

  static PasswordValidationError _getPasswordValidationError(
    UpdateCustomerPasswordResultPasswordValidationError root,
  ) => root.passwordValidationError;

  static UpdateCustomerPasswordResultPasswordValidationError
  _setPasswordValidationError(
    UpdateCustomerPasswordResultPasswordValidationError root,
    PasswordValidationError value,
  ) => root.copyWith(passwordValidationError: value);
}

/// Typed lenses over [UpdateCustomerPasswordResultSuccess] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateCustomerPasswordResultSuccess.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateCustomerPasswordResultSuccessLenses {
  const UpdateCustomerPasswordResultSuccessLenses();

  ZorphyLens<UpdateCustomerPasswordResultSuccess, Success> get success =>
      const ZorphyLens<UpdateCustomerPasswordResultSuccess, Success>(
        path: UpdateCustomerPasswordResultSuccess.successPointer,
        get: _getSuccess,
        set: _setSuccess,
      );

  static Success _getSuccess(UpdateCustomerPasswordResultSuccess root) =>
      root.success;

  static UpdateCustomerPasswordResultSuccess _setSuccess(
    UpdateCustomerPasswordResultSuccess root,
    Success value,
  ) => root.copyWith(success: value);
}

/// Typed field descriptors over [UpdateCustomerPasswordResultInvalidCredentialsError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateCustomerPasswordResultInvalidCredentialsErrorFields.all`.
abstract final class UpdateCustomerPasswordResultInvalidCredentialsErrorFields {
  static const ZorphyField<
    UpdateCustomerPasswordResultInvalidCredentialsError,
    InvalidCredentialsError
  >
  invalidCredentialsError =
      ZorphyField<
        UpdateCustomerPasswordResultInvalidCredentialsError,
        InvalidCredentialsError
      >(
        name: 'invalidCredentialsError',
        jsonKey: 'invalidCredentialsError',
        pointer: UpdateCustomerPasswordResultInvalidCredentialsError
            .invalidCredentialsErrorPointer,
        get: _getInvalidCredentialsError,
        set: _setInvalidCredentialsError,
      );

  static final List<
    ZorphyField<UpdateCustomerPasswordResultInvalidCredentialsError, Object?>
  >
  all = List.unmodifiable([invalidCredentialsError.asObject]);

  static InvalidCredentialsError _getInvalidCredentialsError(
    UpdateCustomerPasswordResultInvalidCredentialsError root,
  ) => root.invalidCredentialsError;

  static UpdateCustomerPasswordResultInvalidCredentialsError
  _setInvalidCredentialsError(
    UpdateCustomerPasswordResultInvalidCredentialsError root,
    InvalidCredentialsError value,
  ) => root.copyWith(invalidCredentialsError: value);
}

/// Typed field descriptors over [UpdateCustomerPasswordResultNativeAuthStrategyError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateCustomerPasswordResultNativeAuthStrategyErrorFields.all`.
abstract final class UpdateCustomerPasswordResultNativeAuthStrategyErrorFields {
  static const ZorphyField<
    UpdateCustomerPasswordResultNativeAuthStrategyError,
    NativeAuthStrategyError
  >
  nativeAuthStrategyError =
      ZorphyField<
        UpdateCustomerPasswordResultNativeAuthStrategyError,
        NativeAuthStrategyError
      >(
        name: 'nativeAuthStrategyError',
        jsonKey: 'nativeAuthStrategyError',
        pointer: UpdateCustomerPasswordResultNativeAuthStrategyError
            .nativeAuthStrategyErrorPointer,
        get: _getNativeAuthStrategyError,
        set: _setNativeAuthStrategyError,
      );

  static final List<
    ZorphyField<UpdateCustomerPasswordResultNativeAuthStrategyError, Object?>
  >
  all = List.unmodifiable([nativeAuthStrategyError.asObject]);

  static NativeAuthStrategyError _getNativeAuthStrategyError(
    UpdateCustomerPasswordResultNativeAuthStrategyError root,
  ) => root.nativeAuthStrategyError;

  static UpdateCustomerPasswordResultNativeAuthStrategyError
  _setNativeAuthStrategyError(
    UpdateCustomerPasswordResultNativeAuthStrategyError root,
    NativeAuthStrategyError value,
  ) => root.copyWith(nativeAuthStrategyError: value);
}

/// Typed field descriptors over [UpdateCustomerPasswordResultPasswordValidationError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateCustomerPasswordResultPasswordValidationErrorFields.all`.
abstract final class UpdateCustomerPasswordResultPasswordValidationErrorFields {
  static const ZorphyField<
    UpdateCustomerPasswordResultPasswordValidationError,
    PasswordValidationError
  >
  passwordValidationError =
      ZorphyField<
        UpdateCustomerPasswordResultPasswordValidationError,
        PasswordValidationError
      >(
        name: 'passwordValidationError',
        jsonKey: 'passwordValidationError',
        pointer: UpdateCustomerPasswordResultPasswordValidationError
            .passwordValidationErrorPointer,
        get: _getPasswordValidationError,
        set: _setPasswordValidationError,
      );

  static final List<
    ZorphyField<UpdateCustomerPasswordResultPasswordValidationError, Object?>
  >
  all = List.unmodifiable([passwordValidationError.asObject]);

  static PasswordValidationError _getPasswordValidationError(
    UpdateCustomerPasswordResultPasswordValidationError root,
  ) => root.passwordValidationError;

  static UpdateCustomerPasswordResultPasswordValidationError
  _setPasswordValidationError(
    UpdateCustomerPasswordResultPasswordValidationError root,
    PasswordValidationError value,
  ) => root.copyWith(passwordValidationError: value);
}

/// Typed field descriptors over [UpdateCustomerPasswordResultSuccess] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateCustomerPasswordResultSuccessFields.all`.
abstract final class UpdateCustomerPasswordResultSuccessFields {
  static const ZorphyField<UpdateCustomerPasswordResultSuccess, Success>
  success = ZorphyField<UpdateCustomerPasswordResultSuccess, Success>(
    name: 'success',
    jsonKey: 'success',
    pointer: UpdateCustomerPasswordResultSuccess.successPointer,
    get: _getSuccess,
    set: _setSuccess,
  );

  static final List<ZorphyField<UpdateCustomerPasswordResultSuccess, Object?>>
  all = List.unmodifiable([success.asObject]);

  static Success _getSuccess(UpdateCustomerPasswordResultSuccess root) =>
      root.success;

  static UpdateCustomerPasswordResultSuccess _setSuccess(
    UpdateCustomerPasswordResultSuccess root,
    Success value,
  ) => root.copyWith(success: value);
}

/// The reflection-free value descriptor for [UpdateCustomerPasswordResultInvalidCredentialsError] (arrrrny/zorphy#1167).
final class _UpdateCustomerPasswordResultInvalidCredentialsErrorDescriptor
    implements
        ZorphyValueDescriptor<
          UpdateCustomerPasswordResultInvalidCredentialsError
        > {
  const _UpdateCustomerPasswordResultInvalidCredentialsErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<
      UpdateCustomerPasswordResultInvalidCredentialsError,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      UpdateCustomerPasswordResultInvalidCredentialsError,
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
    UpdateCustomerPasswordResultInvalidCredentialsError
        .invalidCredentialsErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UpdateCustomerPasswordResultInvalidCredentialsError
        .invalidCredentialsErrorPointer,
  ];

  String get typeName {
    return 'UpdateCustomerPasswordResultInvalidCredentialsError';
  }

  List<
    ZorphyDescriptorField<
      UpdateCustomerPasswordResultInvalidCredentialsError,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        UpdateCustomerPasswordResultInvalidCredentialsError,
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
    UpdateCustomerPasswordResultInvalidCredentialsError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateCustomerPasswordResultInvalidCredentialsError>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateCustomerPasswordResultInvalidCredentialsError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    UpdateCustomerPasswordResultInvalidCredentialsError,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    UpdateCustomerPasswordResultInvalidCredentialsError,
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

/// The reflection-free value descriptor for [UpdateCustomerPasswordResultNativeAuthStrategyError] (arrrrny/zorphy#1167).
final class _UpdateCustomerPasswordResultNativeAuthStrategyErrorDescriptor
    implements
        ZorphyValueDescriptor<
          UpdateCustomerPasswordResultNativeAuthStrategyError
        > {
  const _UpdateCustomerPasswordResultNativeAuthStrategyErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<
      UpdateCustomerPasswordResultNativeAuthStrategyError,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      UpdateCustomerPasswordResultNativeAuthStrategyError,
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
    UpdateCustomerPasswordResultNativeAuthStrategyError
        .nativeAuthStrategyErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UpdateCustomerPasswordResultNativeAuthStrategyError
        .nativeAuthStrategyErrorPointer,
  ];

  String get typeName {
    return 'UpdateCustomerPasswordResultNativeAuthStrategyError';
  }

  List<
    ZorphyDescriptorField<
      UpdateCustomerPasswordResultNativeAuthStrategyError,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        UpdateCustomerPasswordResultNativeAuthStrategyError,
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
    UpdateCustomerPasswordResultNativeAuthStrategyError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateCustomerPasswordResultNativeAuthStrategyError>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateCustomerPasswordResultNativeAuthStrategyError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    UpdateCustomerPasswordResultNativeAuthStrategyError,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    UpdateCustomerPasswordResultNativeAuthStrategyError,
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

/// The reflection-free value descriptor for [UpdateCustomerPasswordResultPasswordValidationError] (arrrrny/zorphy#1167).
final class _UpdateCustomerPasswordResultPasswordValidationErrorDescriptor
    implements
        ZorphyValueDescriptor<
          UpdateCustomerPasswordResultPasswordValidationError
        > {
  const _UpdateCustomerPasswordResultPasswordValidationErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<
      UpdateCustomerPasswordResultPasswordValidationError,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      UpdateCustomerPasswordResultPasswordValidationError,
      Object?
    >(
      'passwordValidationError',
      (entity) => entity.passwordValidationError,
      (entity, value) => entity.copyWith(
        passwordValidationError: value as PasswordValidationError,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UpdateCustomerPasswordResultPasswordValidationError
        .passwordValidationErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UpdateCustomerPasswordResultPasswordValidationError
        .passwordValidationErrorPointer,
  ];

  String get typeName {
    return 'UpdateCustomerPasswordResultPasswordValidationError';
  }

  List<
    ZorphyDescriptorField<
      UpdateCustomerPasswordResultPasswordValidationError,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        UpdateCustomerPasswordResultPasswordValidationError,
        Object?
      >(
        'passwordValidationError',
        (entity) => entity.passwordValidationError,
        (entity, value) => entity.copyWith(
          passwordValidationError: value as PasswordValidationError,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    UpdateCustomerPasswordResultPasswordValidationError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateCustomerPasswordResultPasswordValidationError>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateCustomerPasswordResultPasswordValidationError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    UpdateCustomerPasswordResultPasswordValidationError,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    UpdateCustomerPasswordResultPasswordValidationError,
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

/// The reflection-free value descriptor for [UpdateCustomerPasswordResultSuccess] (arrrrny/zorphy#1167).
final class _UpdateCustomerPasswordResultSuccessDescriptor
    implements ZorphyValueDescriptor<UpdateCustomerPasswordResultSuccess> {
  const _UpdateCustomerPasswordResultSuccessDescriptor._();

  static final List<
    ZorphyDescriptorField<UpdateCustomerPasswordResultSuccess, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<UpdateCustomerPasswordResultSuccess, Object?>(
      'success',
      (entity) => entity.success,
      (entity, value) => entity.copyWith(success: value as Success),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UpdateCustomerPasswordResultSuccess.successPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UpdateCustomerPasswordResultSuccess.successPointer,
  ];

  String get typeName {
    return 'UpdateCustomerPasswordResultSuccess';
  }

  List<ZorphyDescriptorField<UpdateCustomerPasswordResultSuccess, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<UpdateCustomerPasswordResultSuccess, Object?>(
        'success',
        (entity) => entity.success,
        (entity, value) => entity.copyWith(success: value as Success),
      ),
    ];
  }

  Map<String, Object?> toWire(UpdateCustomerPasswordResultSuccess entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateCustomerPasswordResultSuccess> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateCustomerPasswordResultSuccess.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<UpdateCustomerPasswordResultSuccess, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<UpdateCustomerPasswordResultSuccess, Object?>?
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

/// The reflection-free value descriptor for [UpdateCustomerPasswordResult] (arrrrny/zorphy#1167).
final class _UpdateCustomerPasswordResultDescriptor
    implements ZorphyValueDescriptor<UpdateCustomerPasswordResult> {
  const _UpdateCustomerPasswordResultDescriptor._();

  static final List<
    ZorphyDescriptorField<UpdateCustomerPasswordResult, Object?>
  >
  _descriptorAllFields = [];

  static final List<String> _descriptorPointers = [];

  static final List<String> _descriptorWirePointers = [];

  String get typeName {
    return 'UpdateCustomerPasswordResult';
  }

  List<ZorphyDescriptorField<UpdateCustomerPasswordResult, Object?>>
  get fields {
    return [];
  }

  Map<String, Object?> toWire(UpdateCustomerPasswordResult entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateCustomerPasswordResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateCustomerPasswordResult.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<UpdateCustomerPasswordResult, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<UpdateCustomerPasswordResult, Object?>?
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

extension UpdateCustomerPasswordResultWhenE on UpdateCustomerPasswordResult {
  T when<T>({
    required T Function(UpdateCustomerPasswordResultInvalidCredentialsError)
    updateCustomerPasswordResultInvalidCredentialsError,
    required T Function(UpdateCustomerPasswordResultNativeAuthStrategyError)
    updateCustomerPasswordResultNativeAuthStrategyError,
    required T Function(UpdateCustomerPasswordResultPasswordValidationError)
    updateCustomerPasswordResultPasswordValidationError,
    required T Function(UpdateCustomerPasswordResultSuccess)
    updateCustomerPasswordResultSuccess,
  }) {
    return switch (this) {
      UpdateCustomerPasswordResultInvalidCredentialsError value =>
        updateCustomerPasswordResultInvalidCredentialsError(value),
      UpdateCustomerPasswordResultNativeAuthStrategyError value =>
        updateCustomerPasswordResultNativeAuthStrategyError(value),
      UpdateCustomerPasswordResultPasswordValidationError value =>
        updateCustomerPasswordResultPasswordValidationError(value),
      UpdateCustomerPasswordResultSuccess value =>
        updateCustomerPasswordResultSuccess(value),
    };
  }

  T maybeWhen<T>({
    T Function(UpdateCustomerPasswordResultInvalidCredentialsError)?
    updateCustomerPasswordResultInvalidCredentialsError,
    T Function(UpdateCustomerPasswordResultNativeAuthStrategyError)?
    updateCustomerPasswordResultNativeAuthStrategyError,
    T Function(UpdateCustomerPasswordResultPasswordValidationError)?
    updateCustomerPasswordResultPasswordValidationError,
    T Function(UpdateCustomerPasswordResultSuccess)?
    updateCustomerPasswordResultSuccess,
    required T Function() orElse,
  }) {
    final self = this;
    if (self is UpdateCustomerPasswordResultInvalidCredentialsError) {
      final callback = updateCustomerPasswordResultInvalidCredentialsError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is UpdateCustomerPasswordResultNativeAuthStrategyError) {
      final callback = updateCustomerPasswordResultNativeAuthStrategyError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is UpdateCustomerPasswordResultPasswordValidationError) {
      final callback = updateCustomerPasswordResultPasswordValidationError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is UpdateCustomerPasswordResultSuccess) {
      final callback = updateCustomerPasswordResultSuccess;
      return callback == null ? orElse() : callback(self);
    }
    return orElse();
  }
}

extension UpdateCustomerPasswordResultInvalidCredentialsErrorMorphing
    on UpdateCustomerPasswordResultInvalidCredentialsError {
  UpdateCustomerPasswordResultNativeAuthStrategyError
  changeToUpdateCustomerPasswordResultNativeAuthStrategyError({
    required NativeAuthStrategyError nativeAuthStrategyError,
  }) {
    return UpdateCustomerPasswordResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: nativeAuthStrategyError,
    );
  }

  UpdateCustomerPasswordResultPasswordValidationError
  changeToUpdateCustomerPasswordResultPasswordValidationError({
    required PasswordValidationError passwordValidationError,
  }) {
    return UpdateCustomerPasswordResultPasswordValidationError.fromTrusted(
      passwordValidationError: passwordValidationError,
    );
  }

  UpdateCustomerPasswordResultSuccess
  changeToUpdateCustomerPasswordResultSuccess({required Success success}) {
    return UpdateCustomerPasswordResultSuccess.fromTrusted(success: success);
  }
}

extension UpdateCustomerPasswordResultNativeAuthStrategyErrorMorphing
    on UpdateCustomerPasswordResultNativeAuthStrategyError {
  UpdateCustomerPasswordResultInvalidCredentialsError
  changeToUpdateCustomerPasswordResultInvalidCredentialsError({
    required InvalidCredentialsError invalidCredentialsError,
  }) {
    return UpdateCustomerPasswordResultInvalidCredentialsError.fromTrusted(
      invalidCredentialsError: invalidCredentialsError,
    );
  }

  UpdateCustomerPasswordResultPasswordValidationError
  changeToUpdateCustomerPasswordResultPasswordValidationError({
    required PasswordValidationError passwordValidationError,
  }) {
    return UpdateCustomerPasswordResultPasswordValidationError.fromTrusted(
      passwordValidationError: passwordValidationError,
    );
  }

  UpdateCustomerPasswordResultSuccess
  changeToUpdateCustomerPasswordResultSuccess({required Success success}) {
    return UpdateCustomerPasswordResultSuccess.fromTrusted(success: success);
  }
}

extension UpdateCustomerPasswordResultPasswordValidationErrorMorphing
    on UpdateCustomerPasswordResultPasswordValidationError {
  UpdateCustomerPasswordResultInvalidCredentialsError
  changeToUpdateCustomerPasswordResultInvalidCredentialsError({
    required InvalidCredentialsError invalidCredentialsError,
  }) {
    return UpdateCustomerPasswordResultInvalidCredentialsError.fromTrusted(
      invalidCredentialsError: invalidCredentialsError,
    );
  }

  UpdateCustomerPasswordResultNativeAuthStrategyError
  changeToUpdateCustomerPasswordResultNativeAuthStrategyError({
    required NativeAuthStrategyError nativeAuthStrategyError,
  }) {
    return UpdateCustomerPasswordResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: nativeAuthStrategyError,
    );
  }

  UpdateCustomerPasswordResultSuccess
  changeToUpdateCustomerPasswordResultSuccess({required Success success}) {
    return UpdateCustomerPasswordResultSuccess.fromTrusted(success: success);
  }
}

extension UpdateCustomerPasswordResultSuccessMorphing
    on UpdateCustomerPasswordResultSuccess {
  UpdateCustomerPasswordResultInvalidCredentialsError
  changeToUpdateCustomerPasswordResultInvalidCredentialsError({
    required InvalidCredentialsError invalidCredentialsError,
  }) {
    return UpdateCustomerPasswordResultInvalidCredentialsError.fromTrusted(
      invalidCredentialsError: invalidCredentialsError,
    );
  }

  UpdateCustomerPasswordResultNativeAuthStrategyError
  changeToUpdateCustomerPasswordResultNativeAuthStrategyError({
    required NativeAuthStrategyError nativeAuthStrategyError,
  }) {
    return UpdateCustomerPasswordResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: nativeAuthStrategyError,
    );
  }

  UpdateCustomerPasswordResultPasswordValidationError
  changeToUpdateCustomerPasswordResultPasswordValidationError({
    required PasswordValidationError passwordValidationError,
  }) {
    return UpdateCustomerPasswordResultPasswordValidationError.fromTrusted(
      passwordValidationError: passwordValidationError,
    );
  }
}

final class UpdateCustomerPasswordResultWireCodecs {
  UpdateCustomerPasswordResultWireCodecs._();

  static final ZorphyWireCodecTable<UpdateCustomerPasswordResult>
  table = ZorphyWireCodecTable<UpdateCustomerPasswordResult>(<
    ZorphyWireCodecEntry<UpdateCustomerPasswordResult>
  >[
    ZorphyWireCodecEntry<UpdateCustomerPasswordResult>(
      typeName: 'update_customer_password_result_invalid_credentials_error',
      matches: (Object? value) =>
          value is UpdateCustomerPasswordResultInvalidCredentialsError,
      encode: (UpdateCustomerPasswordResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          UpdateCustomerPasswordResultInvalidCredentialsError.fromWire(wire)
              .valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              UpdateCustomerPasswordResultInvalidCredentialsError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<UpdateCustomerPasswordResult>(
      typeName: 'update_customer_password_result_native_auth_strategy_error',
      matches: (Object? value) =>
          value is UpdateCustomerPasswordResultNativeAuthStrategyError,
      encode: (UpdateCustomerPasswordResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          UpdateCustomerPasswordResultNativeAuthStrategyError.fromWire(wire)
              .valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              UpdateCustomerPasswordResultNativeAuthStrategyError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<UpdateCustomerPasswordResult>(
      typeName: 'update_customer_password_result_password_validation_error',
      matches: (Object? value) =>
          value is UpdateCustomerPasswordResultPasswordValidationError,
      encode: (UpdateCustomerPasswordResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          UpdateCustomerPasswordResultPasswordValidationError.fromWire(wire)
              .valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              UpdateCustomerPasswordResultPasswordValidationError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<UpdateCustomerPasswordResult>(
      typeName: 'update_customer_password_result_success',
      matches: (Object? value) => value is UpdateCustomerPasswordResultSuccess,
      encode: (UpdateCustomerPasswordResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          UpdateCustomerPasswordResultSuccess.fromWire(wire).valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              UpdateCustomerPasswordResultSuccess.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
  ]);
}
