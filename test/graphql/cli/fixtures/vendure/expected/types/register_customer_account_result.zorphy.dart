// dart format width=80
part of 'register_customer_account_result.dart';

// ignore_for_file: type=lint
sealed class RegisterCustomerAccountResult
    implements
        ZorphyUnionBase,
        ZorphyBoundedWireEncodable,
        RegisterCustomerAccountResultGraphqlWire {
  const RegisterCustomerAccountResult();

  static const ZorphyValueDescriptor<RegisterCustomerAccountResult> descriptor =
      _RegisterCustomerAccountResultDescriptor._();

  static const String missingPasswordErrorPointer = '/missingPasswordError';

  static const String nativeAuthStrategyErrorPointer =
      '/nativeAuthStrategyError';

  static const String passwordValidationErrorPointer =
      '/passwordValidationError';

  static const String successPointer = '/success';

  static ZorphyBoundaryResult<RegisterCustomerAccountResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final Object? tag = raw['kind'];
    if (tag is String) {
      switch (tag) {
        case 'register_customer_account_result_missing_password_error':
          return RegisterCustomerAccountResultMissingPasswordError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<RegisterCustomerAccountResult>>(
            (value) => BoundaryOk<RegisterCustomerAccountResult>(value),
            (error) => BoundaryErr<RegisterCustomerAccountResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'register_customer_account_result_native_auth_strategy_error':
          return RegisterCustomerAccountResultNativeAuthStrategyError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<RegisterCustomerAccountResult>>(
            (value) => BoundaryOk<RegisterCustomerAccountResult>(value),
            (error) => BoundaryErr<RegisterCustomerAccountResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'register_customer_account_result_password_validation_error':
          return RegisterCustomerAccountResultPasswordValidationError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<RegisterCustomerAccountResult>>(
            (value) => BoundaryOk<RegisterCustomerAccountResult>(value),
            (error) => BoundaryErr<RegisterCustomerAccountResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'register_customer_account_result_success':
          return RegisterCustomerAccountResultSuccess.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<RegisterCustomerAccountResult>>(
            (value) => BoundaryOk<RegisterCustomerAccountResult>(value),
            (error) => BoundaryErr<RegisterCustomerAccountResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
      }
    }
    return BoundaryErr<RegisterCustomerAccountResult>(
      targetType: 'RegisterCustomerAccountResult',
      violations: <FieldViolation>[
        FieldViolation(
          path: '/kind',
          expected: 'String (one of: register_customer_account_result_missing_password_error, register_customer_account_result_native_auth_strategy_error, register_customer_account_result_password_validation_error, register_customer_account_result_success)',
          actual: _boundaryDescribe(tag),
        ),
      ],
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64});
  static ZorphyBoundaryResult<RegisterCustomerAccountResult> fromJson(
    Map<String, dynamic> json,
  ) {
    return RegisterCustomerAccountResult.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RegisterCustomerAccountResult].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<RegisterCustomerAccountResult, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      missingPasswordErrorPointer =>
        ZorphyLens<RegisterCustomerAccountResult, Object?>(
          path: missingPasswordErrorPointer,
          get: (root) => switch (root) {
            RegisterCustomerAccountResultMissingPasswordError _node =>
              _node.missingPasswordError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            RegisterCustomerAccountResultMissingPasswordError _node =>
              _node.copyWith(
                missingPasswordError: value as MissingPasswordError,
              ),
            _ => root,
          },
        ),
      nativeAuthStrategyErrorPointer =>
        ZorphyLens<RegisterCustomerAccountResult, Object?>(
          path: nativeAuthStrategyErrorPointer,
          get: (root) => switch (root) {
            RegisterCustomerAccountResultNativeAuthStrategyError _node =>
              _node.nativeAuthStrategyError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            RegisterCustomerAccountResultNativeAuthStrategyError _node =>
              _node.copyWith(
                nativeAuthStrategyError: value as NativeAuthStrategyError,
              ),
            _ => root,
          },
        ),
      passwordValidationErrorPointer =>
        ZorphyLens<RegisterCustomerAccountResult, Object?>(
          path: passwordValidationErrorPointer,
          get: (root) => switch (root) {
            RegisterCustomerAccountResultPasswordValidationError _node =>
              _node.passwordValidationError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            RegisterCustomerAccountResultPasswordValidationError _node =>
              _node.copyWith(
                passwordValidationError: value as PasswordValidationError,
              ),
            _ => root,
          },
        ),
      successPointer => ZorphyLens<RegisterCustomerAccountResult, Object?>(
        path: successPointer,
        get: (root) => switch (root) {
          RegisterCustomerAccountResultSuccess _node => _node.success,
          _ => null,
        },
        set: (root, value) => switch (root) {
          RegisterCustomerAccountResultSuccess _node => _node.copyWith(
            success: value as Success,
          ),
          _ => root,
        },
      ),
      _ => null,
    };
  }
}

final class RegisterCustomerAccountResultMissingPasswordError
    extends RegisterCustomerAccountResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const RegisterCustomerAccountResultMissingPasswordError.fromTrusted({
    required this.missingPasswordError,
  });

  final MissingPasswordError missingPasswordError;

  static const RegisterCustomerAccountResultMissingPasswordErrorLenses lenses =
      RegisterCustomerAccountResultMissingPasswordErrorLenses();

  static const ZorphyValueDescriptor<
    RegisterCustomerAccountResultMissingPasswordError
  >
  descriptor = _RegisterCustomerAccountResultMissingPasswordErrorDescriptor._();

  static const String missingPasswordErrorPointer = '/missingPasswordError';

  RegisterCustomerAccountResultMissingPasswordErrorCopyWith get copyWith =>
      _RegisterCustomerAccountResultMissingPasswordErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RegisterCustomerAccountResultMissingPasswordError &&
        this.missingPasswordError == other.missingPasswordError;
  }

  @override
  int get hashCode => Object.hashAll([missingPasswordError]);

  @override
  String toString() =>
      'RegisterCustomerAccountResultMissingPasswordError(missingPasswordError: ${missingPasswordError})';

  static ZorphyBoundaryResult<RegisterCustomerAccountResultMissingPasswordError>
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
      return BoundaryErr<RegisterCustomerAccountResultMissingPasswordError>(
        targetType: 'RegisterCustomerAccountResultMissingPasswordError',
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
        if (!<String>{'missingPasswordError', 'kind'}.contains(key)) {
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
    final Object? raw_missingPasswordError = rawMap['missingPasswordError'];
    MissingPasswordError? _missingPasswordError;
    final map_missingPasswordError = _boundaryObject(
      raw_missingPasswordError,
      missingPasswordErrorPointer,
      violations,
    );
    if (map_missingPasswordError != null) {
      MissingPasswordError.fromWire(
        map_missingPasswordError,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _missingPasswordError = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, missingPasswordErrorPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<RegisterCustomerAccountResultMissingPasswordError>(
        targetType: 'RegisterCustomerAccountResultMissingPasswordError',
        violations: violations,
      );
    }
    return BoundaryOk<RegisterCustomerAccountResultMissingPasswordError>(
      RegisterCustomerAccountResultMissingPasswordError.fromTrusted(
        missingPasswordError: _missingPasswordError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding RegisterCustomerAccountResultMissingPasswordError',
      );
    }
    final map = <String, Object?>{
      'kind': 'register_customer_account_result_missing_password_error',
    };
    map['missingPasswordError'] = this.missingPasswordError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<RegisterCustomerAccountResultMissingPasswordError>
  fromJson(Map<String, dynamic> json) {
    return RegisterCustomerAccountResultMissingPasswordError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RegisterCustomerAccountResultMissingPasswordError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<RegisterCustomerAccountResultMissingPasswordError, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      missingPasswordErrorPointer =>
        ZorphyLens<RegisterCustomerAccountResultMissingPasswordError, Object?>(
          path: missingPasswordErrorPointer,
          get: (root) => root.missingPasswordError,
          set: (root, value) => root.copyWith(
            missingPasswordError: value as MissingPasswordError,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class RegisterCustomerAccountResultMissingPasswordErrorCopyWith {
  RegisterCustomerAccountResultMissingPasswordError call({
    MissingPasswordError? missingPasswordError,
  });
}

final class _RegisterCustomerAccountResultMissingPasswordErrorCopyWith
    implements RegisterCustomerAccountResultMissingPasswordErrorCopyWith {
  const _RegisterCustomerAccountResultMissingPasswordErrorCopyWith(this._value);

  final RegisterCustomerAccountResultMissingPasswordError _value;

  @override
  RegisterCustomerAccountResultMissingPasswordError call({
    Object? missingPasswordError,
  }) {
    _value;
    return RegisterCustomerAccountResultMissingPasswordError.fromTrusted(
      missingPasswordError: missingPasswordError == null
          ? _value.missingPasswordError
          : missingPasswordError as MissingPasswordError,
    );
  }
}

final class RegisterCustomerAccountResultNativeAuthStrategyError
    extends RegisterCustomerAccountResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const RegisterCustomerAccountResultNativeAuthStrategyError.fromTrusted({
    required this.nativeAuthStrategyError,
  });

  final NativeAuthStrategyError nativeAuthStrategyError;

  static const RegisterCustomerAccountResultNativeAuthStrategyErrorLenses
  lenses = RegisterCustomerAccountResultNativeAuthStrategyErrorLenses();

  static const ZorphyValueDescriptor<
    RegisterCustomerAccountResultNativeAuthStrategyError
  >
  descriptor =
      _RegisterCustomerAccountResultNativeAuthStrategyErrorDescriptor._();

  static const String nativeAuthStrategyErrorPointer =
      '/nativeAuthStrategyError';

  RegisterCustomerAccountResultNativeAuthStrategyErrorCopyWith get copyWith =>
      _RegisterCustomerAccountResultNativeAuthStrategyErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RegisterCustomerAccountResultNativeAuthStrategyError &&
        this.nativeAuthStrategyError == other.nativeAuthStrategyError;
  }

  @override
  int get hashCode => Object.hashAll([nativeAuthStrategyError]);

  @override
  String toString() =>
      'RegisterCustomerAccountResultNativeAuthStrategyError(nativeAuthStrategyError: ${nativeAuthStrategyError})';

  static ZorphyBoundaryResult<
    RegisterCustomerAccountResultNativeAuthStrategyError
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
      return BoundaryErr<RegisterCustomerAccountResultNativeAuthStrategyError>(
        targetType: 'RegisterCustomerAccountResultNativeAuthStrategyError',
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
      return BoundaryErr<RegisterCustomerAccountResultNativeAuthStrategyError>(
        targetType: 'RegisterCustomerAccountResultNativeAuthStrategyError',
        violations: violations,
      );
    }
    return BoundaryOk<RegisterCustomerAccountResultNativeAuthStrategyError>(
      RegisterCustomerAccountResultNativeAuthStrategyError.fromTrusted(
        nativeAuthStrategyError: _nativeAuthStrategyError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding RegisterCustomerAccountResultNativeAuthStrategyError',
      );
    }
    final map = <String, Object?>{
      'kind': 'register_customer_account_result_native_auth_strategy_error',
    };
    map['nativeAuthStrategyError'] = this.nativeAuthStrategyError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<
    RegisterCustomerAccountResultNativeAuthStrategyError
  >
  fromJson(Map<String, dynamic> json) {
    return RegisterCustomerAccountResultNativeAuthStrategyError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RegisterCustomerAccountResultNativeAuthStrategyError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    RegisterCustomerAccountResultNativeAuthStrategyError,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      nativeAuthStrategyErrorPointer =>
        ZorphyLens<
          RegisterCustomerAccountResultNativeAuthStrategyError,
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

abstract interface class RegisterCustomerAccountResultNativeAuthStrategyErrorCopyWith {
  RegisterCustomerAccountResultNativeAuthStrategyError call({
    NativeAuthStrategyError? nativeAuthStrategyError,
  });
}

final class _RegisterCustomerAccountResultNativeAuthStrategyErrorCopyWith
    implements RegisterCustomerAccountResultNativeAuthStrategyErrorCopyWith {
  const _RegisterCustomerAccountResultNativeAuthStrategyErrorCopyWith(
    this._value,
  );

  final RegisterCustomerAccountResultNativeAuthStrategyError _value;

  @override
  RegisterCustomerAccountResultNativeAuthStrategyError call({
    Object? nativeAuthStrategyError,
  }) {
    _value;
    return RegisterCustomerAccountResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: nativeAuthStrategyError == null
          ? _value.nativeAuthStrategyError
          : nativeAuthStrategyError as NativeAuthStrategyError,
    );
  }
}

final class RegisterCustomerAccountResultPasswordValidationError
    extends RegisterCustomerAccountResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const RegisterCustomerAccountResultPasswordValidationError.fromTrusted({
    required this.passwordValidationError,
  });

  final PasswordValidationError passwordValidationError;

  static const RegisterCustomerAccountResultPasswordValidationErrorLenses
  lenses = RegisterCustomerAccountResultPasswordValidationErrorLenses();

  static const ZorphyValueDescriptor<
    RegisterCustomerAccountResultPasswordValidationError
  >
  descriptor =
      _RegisterCustomerAccountResultPasswordValidationErrorDescriptor._();

  static const String passwordValidationErrorPointer =
      '/passwordValidationError';

  RegisterCustomerAccountResultPasswordValidationErrorCopyWith get copyWith =>
      _RegisterCustomerAccountResultPasswordValidationErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RegisterCustomerAccountResultPasswordValidationError &&
        this.passwordValidationError == other.passwordValidationError;
  }

  @override
  int get hashCode => Object.hashAll([passwordValidationError]);

  @override
  String toString() =>
      'RegisterCustomerAccountResultPasswordValidationError(passwordValidationError: ${passwordValidationError})';

  static ZorphyBoundaryResult<
    RegisterCustomerAccountResultPasswordValidationError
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
      return BoundaryErr<RegisterCustomerAccountResultPasswordValidationError>(
        targetType: 'RegisterCustomerAccountResultPasswordValidationError',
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
      return BoundaryErr<RegisterCustomerAccountResultPasswordValidationError>(
        targetType: 'RegisterCustomerAccountResultPasswordValidationError',
        violations: violations,
      );
    }
    return BoundaryOk<RegisterCustomerAccountResultPasswordValidationError>(
      RegisterCustomerAccountResultPasswordValidationError.fromTrusted(
        passwordValidationError: _passwordValidationError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding RegisterCustomerAccountResultPasswordValidationError',
      );
    }
    final map = <String, Object?>{
      'kind': 'register_customer_account_result_password_validation_error',
    };
    map['passwordValidationError'] = this.passwordValidationError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<
    RegisterCustomerAccountResultPasswordValidationError
  >
  fromJson(Map<String, dynamic> json) {
    return RegisterCustomerAccountResultPasswordValidationError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RegisterCustomerAccountResultPasswordValidationError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    RegisterCustomerAccountResultPasswordValidationError,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      passwordValidationErrorPointer =>
        ZorphyLens<
          RegisterCustomerAccountResultPasswordValidationError,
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

abstract interface class RegisterCustomerAccountResultPasswordValidationErrorCopyWith {
  RegisterCustomerAccountResultPasswordValidationError call({
    PasswordValidationError? passwordValidationError,
  });
}

final class _RegisterCustomerAccountResultPasswordValidationErrorCopyWith
    implements RegisterCustomerAccountResultPasswordValidationErrorCopyWith {
  const _RegisterCustomerAccountResultPasswordValidationErrorCopyWith(
    this._value,
  );

  final RegisterCustomerAccountResultPasswordValidationError _value;

  @override
  RegisterCustomerAccountResultPasswordValidationError call({
    Object? passwordValidationError,
  }) {
    _value;
    return RegisterCustomerAccountResultPasswordValidationError.fromTrusted(
      passwordValidationError: passwordValidationError == null
          ? _value.passwordValidationError
          : passwordValidationError as PasswordValidationError,
    );
  }
}

final class RegisterCustomerAccountResultSuccess
    extends RegisterCustomerAccountResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const RegisterCustomerAccountResultSuccess.fromTrusted({
    required this.success,
  });

  final Success success;

  static const RegisterCustomerAccountResultSuccessLenses lenses =
      RegisterCustomerAccountResultSuccessLenses();

  static const ZorphyValueDescriptor<RegisterCustomerAccountResultSuccess>
  descriptor = _RegisterCustomerAccountResultSuccessDescriptor._();

  static const String successPointer = '/success';

  RegisterCustomerAccountResultSuccessCopyWith get copyWith =>
      _RegisterCustomerAccountResultSuccessCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RegisterCustomerAccountResultSuccess &&
        this.success == other.success;
  }

  @override
  int get hashCode => Object.hashAll([success]);

  @override
  String toString() =>
      'RegisterCustomerAccountResultSuccess(success: ${success})';

  static ZorphyBoundaryResult<RegisterCustomerAccountResultSuccess> fromWire(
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
      return BoundaryErr<RegisterCustomerAccountResultSuccess>(
        targetType: 'RegisterCustomerAccountResultSuccess',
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
      return BoundaryErr<RegisterCustomerAccountResultSuccess>(
        targetType: 'RegisterCustomerAccountResultSuccess',
        violations: violations,
      );
    }
    return BoundaryOk<RegisterCustomerAccountResultSuccess>(
      RegisterCustomerAccountResultSuccess.fromTrusted(success: _success!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding RegisterCustomerAccountResultSuccess',
      );
    }
    final map = <String, Object?>{
      'kind': 'register_customer_account_result_success',
    };
    map['success'] = this.success.toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<RegisterCustomerAccountResultSuccess> fromJson(
    Map<String, dynamic> json,
  ) {
    return RegisterCustomerAccountResultSuccess.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RegisterCustomerAccountResultSuccess].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<RegisterCustomerAccountResultSuccess, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      successPointer =>
        ZorphyLens<RegisterCustomerAccountResultSuccess, Object?>(
          path: successPointer,
          get: (root) => root.success,
          set: (root, value) => root.copyWith(success: value as Success),
        ),
      _ => null,
    };
  }
}

abstract interface class RegisterCustomerAccountResultSuccessCopyWith {
  RegisterCustomerAccountResultSuccess call({Success? success});
}

final class _RegisterCustomerAccountResultSuccessCopyWith
    implements RegisterCustomerAccountResultSuccessCopyWith {
  const _RegisterCustomerAccountResultSuccessCopyWith(this._value);

  final RegisterCustomerAccountResultSuccess _value;

  @override
  RegisterCustomerAccountResultSuccess call({Object? success}) {
    _value;
    return RegisterCustomerAccountResultSuccess.fromTrusted(
      success: success == null ? _value.success : success as Success,
    );
  }
}

class RegisterCustomerAccountResultMockData {
  RegisterCustomerAccountResultMockData._();

  static RegisterCustomerAccountResult single({int seed = 0, int depth = 0}) {
    return switch (seed % 4) {
      0 => RegisterCustomerAccountResultMissingPasswordErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      1 => RegisterCustomerAccountResultNativeAuthStrategyErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      2 => RegisterCustomerAccountResultPasswordValidationErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      3 => RegisterCustomerAccountResultSuccessMockData.single(
        seed: seed,
        depth: depth,
      ),
      _ => throw StateError('seed outside the rotation'),
    };
  }

  static RegisterCustomerAccountResult? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RegisterCustomerAccountResult> list({int count = 10}) {
    return List<RegisterCustomerAccountResult>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class RegisterCustomerAccountResultWireFixtures {
  RegisterCustomerAccountResultWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return RegisterCustomerAccountResultMockData.single(seed: seed).toWire();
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
    maps.add(Map<String, Object?>.of(base)..remove('missingPasswordError'));
    final base1 = validMap(seed: 1);
    maps.add(Map<String, Object?>.of(base1)..remove('nativeAuthStrategyError'));
    final base2 = validMap(seed: 2);
    maps.add(Map<String, Object?>.of(base2)..remove('passwordValidationError'));
    final base3 = validMap(seed: 3);
    maps.add(Map<String, Object?>.of(base3)..remove('success'));
    return maps;
  }
}

class RegisterCustomerAccountResultMissingPasswordErrorMockData {
  RegisterCustomerAccountResultMissingPasswordErrorMockData._();

  static RegisterCustomerAccountResultMissingPasswordError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'RegisterCustomerAccountResultMissingPasswordErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return RegisterCustomerAccountResultMissingPasswordError.fromTrusted(
      missingPasswordError: MissingPasswordErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static RegisterCustomerAccountResultMissingPasswordError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RegisterCustomerAccountResultMissingPasswordError> list({
    int count = 10,
  }) {
    return List<RegisterCustomerAccountResultMissingPasswordError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class RegisterCustomerAccountResultMissingPasswordErrorWireFixtures {
  RegisterCustomerAccountResultMissingPasswordErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return RegisterCustomerAccountResultMissingPasswordErrorMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('missingPasswordError'));
    return maps;
  }
}

class RegisterCustomerAccountResultNativeAuthStrategyErrorMockData {
  RegisterCustomerAccountResultNativeAuthStrategyErrorMockData._();

  static RegisterCustomerAccountResultNativeAuthStrategyError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'RegisterCustomerAccountResultNativeAuthStrategyErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return RegisterCustomerAccountResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: NativeAuthStrategyErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static RegisterCustomerAccountResultNativeAuthStrategyError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RegisterCustomerAccountResultNativeAuthStrategyError> list({
    int count = 10,
  }) {
    return List<RegisterCustomerAccountResultNativeAuthStrategyError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class RegisterCustomerAccountResultNativeAuthStrategyErrorWireFixtures {
  RegisterCustomerAccountResultNativeAuthStrategyErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return RegisterCustomerAccountResultNativeAuthStrategyErrorMockData.single(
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

class RegisterCustomerAccountResultPasswordValidationErrorMockData {
  RegisterCustomerAccountResultPasswordValidationErrorMockData._();

  static RegisterCustomerAccountResultPasswordValidationError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'RegisterCustomerAccountResultPasswordValidationErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return RegisterCustomerAccountResultPasswordValidationError.fromTrusted(
      passwordValidationError: PasswordValidationErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static RegisterCustomerAccountResultPasswordValidationError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RegisterCustomerAccountResultPasswordValidationError> list({
    int count = 10,
  }) {
    return List<RegisterCustomerAccountResultPasswordValidationError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class RegisterCustomerAccountResultPasswordValidationErrorWireFixtures {
  RegisterCustomerAccountResultPasswordValidationErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return RegisterCustomerAccountResultPasswordValidationErrorMockData.single(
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

class RegisterCustomerAccountResultSuccessMockData {
  RegisterCustomerAccountResultSuccessMockData._();

  static RegisterCustomerAccountResultSuccess single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'RegisterCustomerAccountResultSuccessMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return RegisterCustomerAccountResultSuccess.fromTrusted(
      success: SuccessMockData.single(seed: seed, depth: depth + 1),
    );
  }

  static RegisterCustomerAccountResultSuccess? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RegisterCustomerAccountResultSuccess> list({int count = 10}) {
    return List<RegisterCustomerAccountResultSuccess>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class RegisterCustomerAccountResultSuccessWireFixtures {
  RegisterCustomerAccountResultSuccessWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return RegisterCustomerAccountResultSuccessMockData.single(seed: seed)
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

/// Typed lenses over [RegisterCustomerAccountResultMissingPasswordError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `RegisterCustomerAccountResultMissingPasswordError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RegisterCustomerAccountResultMissingPasswordErrorLenses {
  const RegisterCustomerAccountResultMissingPasswordErrorLenses();

  ZorphyLens<
    RegisterCustomerAccountResultMissingPasswordError,
    MissingPasswordError
  >
  get missingPasswordError =>
      const ZorphyLens<
        RegisterCustomerAccountResultMissingPasswordError,
        MissingPasswordError
      >(
        path: RegisterCustomerAccountResultMissingPasswordError
            .missingPasswordErrorPointer,
        get: _getMissingPasswordError,
        set: _setMissingPasswordError,
      );

  static MissingPasswordError _getMissingPasswordError(
    RegisterCustomerAccountResultMissingPasswordError root,
  ) => root.missingPasswordError;

  static RegisterCustomerAccountResultMissingPasswordError
  _setMissingPasswordError(
    RegisterCustomerAccountResultMissingPasswordError root,
    MissingPasswordError value,
  ) => root.copyWith(missingPasswordError: value);
}

/// Typed lenses over [RegisterCustomerAccountResultNativeAuthStrategyError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `RegisterCustomerAccountResultNativeAuthStrategyError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RegisterCustomerAccountResultNativeAuthStrategyErrorLenses {
  const RegisterCustomerAccountResultNativeAuthStrategyErrorLenses();

  ZorphyLens<
    RegisterCustomerAccountResultNativeAuthStrategyError,
    NativeAuthStrategyError
  >
  get nativeAuthStrategyError =>
      const ZorphyLens<
        RegisterCustomerAccountResultNativeAuthStrategyError,
        NativeAuthStrategyError
      >(
        path: RegisterCustomerAccountResultNativeAuthStrategyError
            .nativeAuthStrategyErrorPointer,
        get: _getNativeAuthStrategyError,
        set: _setNativeAuthStrategyError,
      );

  static NativeAuthStrategyError _getNativeAuthStrategyError(
    RegisterCustomerAccountResultNativeAuthStrategyError root,
  ) => root.nativeAuthStrategyError;

  static RegisterCustomerAccountResultNativeAuthStrategyError
  _setNativeAuthStrategyError(
    RegisterCustomerAccountResultNativeAuthStrategyError root,
    NativeAuthStrategyError value,
  ) => root.copyWith(nativeAuthStrategyError: value);
}

/// Typed lenses over [RegisterCustomerAccountResultPasswordValidationError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `RegisterCustomerAccountResultPasswordValidationError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RegisterCustomerAccountResultPasswordValidationErrorLenses {
  const RegisterCustomerAccountResultPasswordValidationErrorLenses();

  ZorphyLens<
    RegisterCustomerAccountResultPasswordValidationError,
    PasswordValidationError
  >
  get passwordValidationError =>
      const ZorphyLens<
        RegisterCustomerAccountResultPasswordValidationError,
        PasswordValidationError
      >(
        path: RegisterCustomerAccountResultPasswordValidationError
            .passwordValidationErrorPointer,
        get: _getPasswordValidationError,
        set: _setPasswordValidationError,
      );

  static PasswordValidationError _getPasswordValidationError(
    RegisterCustomerAccountResultPasswordValidationError root,
  ) => root.passwordValidationError;

  static RegisterCustomerAccountResultPasswordValidationError
  _setPasswordValidationError(
    RegisterCustomerAccountResultPasswordValidationError root,
    PasswordValidationError value,
  ) => root.copyWith(passwordValidationError: value);
}

/// Typed lenses over [RegisterCustomerAccountResultSuccess] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `RegisterCustomerAccountResultSuccess.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RegisterCustomerAccountResultSuccessLenses {
  const RegisterCustomerAccountResultSuccessLenses();

  ZorphyLens<RegisterCustomerAccountResultSuccess, Success> get success =>
      const ZorphyLens<RegisterCustomerAccountResultSuccess, Success>(
        path: RegisterCustomerAccountResultSuccess.successPointer,
        get: _getSuccess,
        set: _setSuccess,
      );

  static Success _getSuccess(RegisterCustomerAccountResultSuccess root) =>
      root.success;

  static RegisterCustomerAccountResultSuccess _setSuccess(
    RegisterCustomerAccountResultSuccess root,
    Success value,
  ) => root.copyWith(success: value);
}

/// Typed field descriptors over [RegisterCustomerAccountResultMissingPasswordError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RegisterCustomerAccountResultMissingPasswordErrorFields.all`.
abstract final class RegisterCustomerAccountResultMissingPasswordErrorFields {
  static const ZorphyField<
    RegisterCustomerAccountResultMissingPasswordError,
    MissingPasswordError
  >
  missingPasswordError =
      ZorphyField<
        RegisterCustomerAccountResultMissingPasswordError,
        MissingPasswordError
      >(
        name: 'missingPasswordError',
        jsonKey: 'missingPasswordError',
        pointer: RegisterCustomerAccountResultMissingPasswordError
            .missingPasswordErrorPointer,
        get: _getMissingPasswordError,
        set: _setMissingPasswordError,
      );

  static final List<
    ZorphyField<RegisterCustomerAccountResultMissingPasswordError, Object?>
  >
  all = List.unmodifiable([missingPasswordError.asObject]);

  static MissingPasswordError _getMissingPasswordError(
    RegisterCustomerAccountResultMissingPasswordError root,
  ) => root.missingPasswordError;

  static RegisterCustomerAccountResultMissingPasswordError
  _setMissingPasswordError(
    RegisterCustomerAccountResultMissingPasswordError root,
    MissingPasswordError value,
  ) => root.copyWith(missingPasswordError: value);
}

/// Typed field descriptors over [RegisterCustomerAccountResultNativeAuthStrategyError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RegisterCustomerAccountResultNativeAuthStrategyErrorFields.all`.
abstract final class RegisterCustomerAccountResultNativeAuthStrategyErrorFields {
  static const ZorphyField<
    RegisterCustomerAccountResultNativeAuthStrategyError,
    NativeAuthStrategyError
  >
  nativeAuthStrategyError =
      ZorphyField<
        RegisterCustomerAccountResultNativeAuthStrategyError,
        NativeAuthStrategyError
      >(
        name: 'nativeAuthStrategyError',
        jsonKey: 'nativeAuthStrategyError',
        pointer: RegisterCustomerAccountResultNativeAuthStrategyError
            .nativeAuthStrategyErrorPointer,
        get: _getNativeAuthStrategyError,
        set: _setNativeAuthStrategyError,
      );

  static final List<
    ZorphyField<RegisterCustomerAccountResultNativeAuthStrategyError, Object?>
  >
  all = List.unmodifiable([nativeAuthStrategyError.asObject]);

  static NativeAuthStrategyError _getNativeAuthStrategyError(
    RegisterCustomerAccountResultNativeAuthStrategyError root,
  ) => root.nativeAuthStrategyError;

  static RegisterCustomerAccountResultNativeAuthStrategyError
  _setNativeAuthStrategyError(
    RegisterCustomerAccountResultNativeAuthStrategyError root,
    NativeAuthStrategyError value,
  ) => root.copyWith(nativeAuthStrategyError: value);
}

/// Typed field descriptors over [RegisterCustomerAccountResultPasswordValidationError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RegisterCustomerAccountResultPasswordValidationErrorFields.all`.
abstract final class RegisterCustomerAccountResultPasswordValidationErrorFields {
  static const ZorphyField<
    RegisterCustomerAccountResultPasswordValidationError,
    PasswordValidationError
  >
  passwordValidationError =
      ZorphyField<
        RegisterCustomerAccountResultPasswordValidationError,
        PasswordValidationError
      >(
        name: 'passwordValidationError',
        jsonKey: 'passwordValidationError',
        pointer: RegisterCustomerAccountResultPasswordValidationError
            .passwordValidationErrorPointer,
        get: _getPasswordValidationError,
        set: _setPasswordValidationError,
      );

  static final List<
    ZorphyField<RegisterCustomerAccountResultPasswordValidationError, Object?>
  >
  all = List.unmodifiable([passwordValidationError.asObject]);

  static PasswordValidationError _getPasswordValidationError(
    RegisterCustomerAccountResultPasswordValidationError root,
  ) => root.passwordValidationError;

  static RegisterCustomerAccountResultPasswordValidationError
  _setPasswordValidationError(
    RegisterCustomerAccountResultPasswordValidationError root,
    PasswordValidationError value,
  ) => root.copyWith(passwordValidationError: value);
}

/// Typed field descriptors over [RegisterCustomerAccountResultSuccess] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RegisterCustomerAccountResultSuccessFields.all`.
abstract final class RegisterCustomerAccountResultSuccessFields {
  static const ZorphyField<RegisterCustomerAccountResultSuccess, Success>
  success = ZorphyField<RegisterCustomerAccountResultSuccess, Success>(
    name: 'success',
    jsonKey: 'success',
    pointer: RegisterCustomerAccountResultSuccess.successPointer,
    get: _getSuccess,
    set: _setSuccess,
  );

  static final List<ZorphyField<RegisterCustomerAccountResultSuccess, Object?>>
  all = List.unmodifiable([success.asObject]);

  static Success _getSuccess(RegisterCustomerAccountResultSuccess root) =>
      root.success;

  static RegisterCustomerAccountResultSuccess _setSuccess(
    RegisterCustomerAccountResultSuccess root,
    Success value,
  ) => root.copyWith(success: value);
}

/// The reflection-free value descriptor for [RegisterCustomerAccountResultMissingPasswordError] (arrrrny/zorphy#1167).
final class _RegisterCustomerAccountResultMissingPasswordErrorDescriptor
    implements
        ZorphyValueDescriptor<
          RegisterCustomerAccountResultMissingPasswordError
        > {
  const _RegisterCustomerAccountResultMissingPasswordErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<
      RegisterCustomerAccountResultMissingPasswordError,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      RegisterCustomerAccountResultMissingPasswordError,
      Object?
    >(
      'missingPasswordError',
      (entity) => entity.missingPasswordError,
      (entity, value) =>
          entity.copyWith(missingPasswordError: value as MissingPasswordError),
    )),
  ];

  static final List<String> _descriptorPointers = [
    RegisterCustomerAccountResultMissingPasswordError
        .missingPasswordErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    RegisterCustomerAccountResultMissingPasswordError
        .missingPasswordErrorPointer,
  ];

  String get typeName {
    return 'RegisterCustomerAccountResultMissingPasswordError';
  }

  List<
    ZorphyDescriptorField<
      RegisterCustomerAccountResultMissingPasswordError,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        RegisterCustomerAccountResultMissingPasswordError,
        Object?
      >(
        'missingPasswordError',
        (entity) => entity.missingPasswordError,
        (entity, value) => entity.copyWith(
          missingPasswordError: value as MissingPasswordError,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    RegisterCustomerAccountResultMissingPasswordError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<RegisterCustomerAccountResultMissingPasswordError>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return RegisterCustomerAccountResultMissingPasswordError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    RegisterCustomerAccountResultMissingPasswordError,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    RegisterCustomerAccountResultMissingPasswordError,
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

/// The reflection-free value descriptor for [RegisterCustomerAccountResultNativeAuthStrategyError] (arrrrny/zorphy#1167).
final class _RegisterCustomerAccountResultNativeAuthStrategyErrorDescriptor
    implements
        ZorphyValueDescriptor<
          RegisterCustomerAccountResultNativeAuthStrategyError
        > {
  const _RegisterCustomerAccountResultNativeAuthStrategyErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<
      RegisterCustomerAccountResultNativeAuthStrategyError,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      RegisterCustomerAccountResultNativeAuthStrategyError,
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
    RegisterCustomerAccountResultNativeAuthStrategyError
        .nativeAuthStrategyErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    RegisterCustomerAccountResultNativeAuthStrategyError
        .nativeAuthStrategyErrorPointer,
  ];

  String get typeName {
    return 'RegisterCustomerAccountResultNativeAuthStrategyError';
  }

  List<
    ZorphyDescriptorField<
      RegisterCustomerAccountResultNativeAuthStrategyError,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        RegisterCustomerAccountResultNativeAuthStrategyError,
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
    RegisterCustomerAccountResultNativeAuthStrategyError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<RegisterCustomerAccountResultNativeAuthStrategyError>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return RegisterCustomerAccountResultNativeAuthStrategyError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    RegisterCustomerAccountResultNativeAuthStrategyError,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    RegisterCustomerAccountResultNativeAuthStrategyError,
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

/// The reflection-free value descriptor for [RegisterCustomerAccountResultPasswordValidationError] (arrrrny/zorphy#1167).
final class _RegisterCustomerAccountResultPasswordValidationErrorDescriptor
    implements
        ZorphyValueDescriptor<
          RegisterCustomerAccountResultPasswordValidationError
        > {
  const _RegisterCustomerAccountResultPasswordValidationErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<
      RegisterCustomerAccountResultPasswordValidationError,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      RegisterCustomerAccountResultPasswordValidationError,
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
    RegisterCustomerAccountResultPasswordValidationError
        .passwordValidationErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    RegisterCustomerAccountResultPasswordValidationError
        .passwordValidationErrorPointer,
  ];

  String get typeName {
    return 'RegisterCustomerAccountResultPasswordValidationError';
  }

  List<
    ZorphyDescriptorField<
      RegisterCustomerAccountResultPasswordValidationError,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        RegisterCustomerAccountResultPasswordValidationError,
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
    RegisterCustomerAccountResultPasswordValidationError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<RegisterCustomerAccountResultPasswordValidationError>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return RegisterCustomerAccountResultPasswordValidationError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    RegisterCustomerAccountResultPasswordValidationError,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    RegisterCustomerAccountResultPasswordValidationError,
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

/// The reflection-free value descriptor for [RegisterCustomerAccountResultSuccess] (arrrrny/zorphy#1167).
final class _RegisterCustomerAccountResultSuccessDescriptor
    implements ZorphyValueDescriptor<RegisterCustomerAccountResultSuccess> {
  const _RegisterCustomerAccountResultSuccessDescriptor._();

  static final List<
    ZorphyDescriptorField<RegisterCustomerAccountResultSuccess, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<RegisterCustomerAccountResultSuccess, Object?>(
      'success',
      (entity) => entity.success,
      (entity, value) => entity.copyWith(success: value as Success),
    )),
  ];

  static final List<String> _descriptorPointers = [
    RegisterCustomerAccountResultSuccess.successPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    RegisterCustomerAccountResultSuccess.successPointer,
  ];

  String get typeName {
    return 'RegisterCustomerAccountResultSuccess';
  }

  List<ZorphyDescriptorField<RegisterCustomerAccountResultSuccess, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<RegisterCustomerAccountResultSuccess, Object?>(
        'success',
        (entity) => entity.success,
        (entity, value) => entity.copyWith(success: value as Success),
      ),
    ];
  }

  Map<String, Object?> toWire(RegisterCustomerAccountResultSuccess entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<RegisterCustomerAccountResultSuccess> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return RegisterCustomerAccountResultSuccess.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<RegisterCustomerAccountResultSuccess, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<RegisterCustomerAccountResultSuccess, Object?>?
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

/// The reflection-free value descriptor for [RegisterCustomerAccountResult] (arrrrny/zorphy#1167).
final class _RegisterCustomerAccountResultDescriptor
    implements ZorphyValueDescriptor<RegisterCustomerAccountResult> {
  const _RegisterCustomerAccountResultDescriptor._();

  static final List<
    ZorphyDescriptorField<RegisterCustomerAccountResult, Object?>
  >
  _descriptorAllFields = [];

  static final List<String> _descriptorPointers = [];

  static final List<String> _descriptorWirePointers = [];

  String get typeName {
    return 'RegisterCustomerAccountResult';
  }

  List<ZorphyDescriptorField<RegisterCustomerAccountResult, Object?>>
  get fields {
    return [];
  }

  Map<String, Object?> toWire(RegisterCustomerAccountResult entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<RegisterCustomerAccountResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return RegisterCustomerAccountResult.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<RegisterCustomerAccountResult, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<RegisterCustomerAccountResult, Object?>?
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

extension RegisterCustomerAccountResultWhenE on RegisterCustomerAccountResult {
  T when<T>({
    required T Function(RegisterCustomerAccountResultMissingPasswordError)
    registerCustomerAccountResultMissingPasswordError,
    required T Function(RegisterCustomerAccountResultNativeAuthStrategyError)
    registerCustomerAccountResultNativeAuthStrategyError,
    required T Function(RegisterCustomerAccountResultPasswordValidationError)
    registerCustomerAccountResultPasswordValidationError,
    required T Function(RegisterCustomerAccountResultSuccess)
    registerCustomerAccountResultSuccess,
  }) {
    return switch (this) {
      RegisterCustomerAccountResultMissingPasswordError value =>
        registerCustomerAccountResultMissingPasswordError(value),
      RegisterCustomerAccountResultNativeAuthStrategyError value =>
        registerCustomerAccountResultNativeAuthStrategyError(value),
      RegisterCustomerAccountResultPasswordValidationError value =>
        registerCustomerAccountResultPasswordValidationError(value),
      RegisterCustomerAccountResultSuccess value =>
        registerCustomerAccountResultSuccess(value),
    };
  }

  T maybeWhen<T>({
    T Function(RegisterCustomerAccountResultMissingPasswordError)?
    registerCustomerAccountResultMissingPasswordError,
    T Function(RegisterCustomerAccountResultNativeAuthStrategyError)?
    registerCustomerAccountResultNativeAuthStrategyError,
    T Function(RegisterCustomerAccountResultPasswordValidationError)?
    registerCustomerAccountResultPasswordValidationError,
    T Function(RegisterCustomerAccountResultSuccess)?
    registerCustomerAccountResultSuccess,
    required T Function() orElse,
  }) {
    final self = this;
    if (self is RegisterCustomerAccountResultMissingPasswordError) {
      final callback = registerCustomerAccountResultMissingPasswordError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is RegisterCustomerAccountResultNativeAuthStrategyError) {
      final callback = registerCustomerAccountResultNativeAuthStrategyError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is RegisterCustomerAccountResultPasswordValidationError) {
      final callback = registerCustomerAccountResultPasswordValidationError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is RegisterCustomerAccountResultSuccess) {
      final callback = registerCustomerAccountResultSuccess;
      return callback == null ? orElse() : callback(self);
    }
    return orElse();
  }
}

extension RegisterCustomerAccountResultMissingPasswordErrorMorphing
    on RegisterCustomerAccountResultMissingPasswordError {
  RegisterCustomerAccountResultNativeAuthStrategyError
  changeToRegisterCustomerAccountResultNativeAuthStrategyError({
    required NativeAuthStrategyError nativeAuthStrategyError,
  }) {
    return RegisterCustomerAccountResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: nativeAuthStrategyError,
    );
  }

  RegisterCustomerAccountResultPasswordValidationError
  changeToRegisterCustomerAccountResultPasswordValidationError({
    required PasswordValidationError passwordValidationError,
  }) {
    return RegisterCustomerAccountResultPasswordValidationError.fromTrusted(
      passwordValidationError: passwordValidationError,
    );
  }

  RegisterCustomerAccountResultSuccess
  changeToRegisterCustomerAccountResultSuccess({required Success success}) {
    return RegisterCustomerAccountResultSuccess.fromTrusted(success: success);
  }
}

extension RegisterCustomerAccountResultNativeAuthStrategyErrorMorphing
    on RegisterCustomerAccountResultNativeAuthStrategyError {
  RegisterCustomerAccountResultMissingPasswordError
  changeToRegisterCustomerAccountResultMissingPasswordError({
    required MissingPasswordError missingPasswordError,
  }) {
    return RegisterCustomerAccountResultMissingPasswordError.fromTrusted(
      missingPasswordError: missingPasswordError,
    );
  }

  RegisterCustomerAccountResultPasswordValidationError
  changeToRegisterCustomerAccountResultPasswordValidationError({
    required PasswordValidationError passwordValidationError,
  }) {
    return RegisterCustomerAccountResultPasswordValidationError.fromTrusted(
      passwordValidationError: passwordValidationError,
    );
  }

  RegisterCustomerAccountResultSuccess
  changeToRegisterCustomerAccountResultSuccess({required Success success}) {
    return RegisterCustomerAccountResultSuccess.fromTrusted(success: success);
  }
}

extension RegisterCustomerAccountResultPasswordValidationErrorMorphing
    on RegisterCustomerAccountResultPasswordValidationError {
  RegisterCustomerAccountResultMissingPasswordError
  changeToRegisterCustomerAccountResultMissingPasswordError({
    required MissingPasswordError missingPasswordError,
  }) {
    return RegisterCustomerAccountResultMissingPasswordError.fromTrusted(
      missingPasswordError: missingPasswordError,
    );
  }

  RegisterCustomerAccountResultNativeAuthStrategyError
  changeToRegisterCustomerAccountResultNativeAuthStrategyError({
    required NativeAuthStrategyError nativeAuthStrategyError,
  }) {
    return RegisterCustomerAccountResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: nativeAuthStrategyError,
    );
  }

  RegisterCustomerAccountResultSuccess
  changeToRegisterCustomerAccountResultSuccess({required Success success}) {
    return RegisterCustomerAccountResultSuccess.fromTrusted(success: success);
  }
}

extension RegisterCustomerAccountResultSuccessMorphing
    on RegisterCustomerAccountResultSuccess {
  RegisterCustomerAccountResultMissingPasswordError
  changeToRegisterCustomerAccountResultMissingPasswordError({
    required MissingPasswordError missingPasswordError,
  }) {
    return RegisterCustomerAccountResultMissingPasswordError.fromTrusted(
      missingPasswordError: missingPasswordError,
    );
  }

  RegisterCustomerAccountResultNativeAuthStrategyError
  changeToRegisterCustomerAccountResultNativeAuthStrategyError({
    required NativeAuthStrategyError nativeAuthStrategyError,
  }) {
    return RegisterCustomerAccountResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: nativeAuthStrategyError,
    );
  }

  RegisterCustomerAccountResultPasswordValidationError
  changeToRegisterCustomerAccountResultPasswordValidationError({
    required PasswordValidationError passwordValidationError,
  }) {
    return RegisterCustomerAccountResultPasswordValidationError.fromTrusted(
      passwordValidationError: passwordValidationError,
    );
  }
}

final class RegisterCustomerAccountResultWireCodecs {
  RegisterCustomerAccountResultWireCodecs._();

  static final ZorphyWireCodecTable<RegisterCustomerAccountResult>
  table = ZorphyWireCodecTable<RegisterCustomerAccountResult>(<
    ZorphyWireCodecEntry<RegisterCustomerAccountResult>
  >[
    ZorphyWireCodecEntry<RegisterCustomerAccountResult>(
      typeName: 'register_customer_account_result_missing_password_error',
      matches: (Object? value) =>
          value is RegisterCustomerAccountResultMissingPasswordError,
      encode: (RegisterCustomerAccountResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          RegisterCustomerAccountResultMissingPasswordError.fromWire(wire)
              .valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              RegisterCustomerAccountResultMissingPasswordError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<RegisterCustomerAccountResult>(
      typeName: 'register_customer_account_result_native_auth_strategy_error',
      matches: (Object? value) =>
          value is RegisterCustomerAccountResultNativeAuthStrategyError,
      encode: (RegisterCustomerAccountResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          RegisterCustomerAccountResultNativeAuthStrategyError.fromWire(wire)
              .valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              RegisterCustomerAccountResultNativeAuthStrategyError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<RegisterCustomerAccountResult>(
      typeName: 'register_customer_account_result_password_validation_error',
      matches: (Object? value) =>
          value is RegisterCustomerAccountResultPasswordValidationError,
      encode: (RegisterCustomerAccountResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          RegisterCustomerAccountResultPasswordValidationError.fromWire(wire)
              .valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              RegisterCustomerAccountResultPasswordValidationError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<RegisterCustomerAccountResult>(
      typeName: 'register_customer_account_result_success',
      matches: (Object? value) => value is RegisterCustomerAccountResultSuccess,
      encode: (RegisterCustomerAccountResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          RegisterCustomerAccountResultSuccess.fromWire(wire).valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              RegisterCustomerAccountResultSuccess.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
  ]);
}
