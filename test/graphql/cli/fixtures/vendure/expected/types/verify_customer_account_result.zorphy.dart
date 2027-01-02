// dart format width=80
part of 'verify_customer_account_result.dart';

// ignore_for_file: type=lint
sealed class VerifyCustomerAccountResult
    implements
        ZorphyUnionBase,
        ZorphyBoundedWireEncodable,
        VerifyCustomerAccountResultGraphqlWire {
  const VerifyCustomerAccountResult();

  static const ZorphyValueDescriptor<VerifyCustomerAccountResult> descriptor =
      _VerifyCustomerAccountResultDescriptor._();

  static const String currentUserPointer = '/currentUser';

  static const String missingPasswordErrorPointer = '/missingPasswordError';

  static const String nativeAuthStrategyErrorPointer =
      '/nativeAuthStrategyError';

  static const String passwordAlreadySetErrorPointer =
      '/passwordAlreadySetError';

  static const String passwordValidationErrorPointer =
      '/passwordValidationError';

  static const String verificationTokenExpiredErrorPointer =
      '/verificationTokenExpiredError';

  static const String verificationTokenInvalidErrorPointer =
      '/verificationTokenInvalidError';

  static ZorphyBoundaryResult<VerifyCustomerAccountResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final Object? tag = raw['kind'];
    if (tag is String) {
      switch (tag) {
        case 'verify_customer_account_result_current_user':
          return VerifyCustomerAccountResultCurrentUser.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<VerifyCustomerAccountResult>>(
            (value) => BoundaryOk<VerifyCustomerAccountResult>(value),
            (error) => BoundaryErr<VerifyCustomerAccountResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'verify_customer_account_result_missing_password_error':
          return VerifyCustomerAccountResultMissingPasswordError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<VerifyCustomerAccountResult>>(
            (value) => BoundaryOk<VerifyCustomerAccountResult>(value),
            (error) => BoundaryErr<VerifyCustomerAccountResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'verify_customer_account_result_native_auth_strategy_error':
          return VerifyCustomerAccountResultNativeAuthStrategyError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<VerifyCustomerAccountResult>>(
            (value) => BoundaryOk<VerifyCustomerAccountResult>(value),
            (error) => BoundaryErr<VerifyCustomerAccountResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'verify_customer_account_result_password_already_set_error':
          return VerifyCustomerAccountResultPasswordAlreadySetError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<VerifyCustomerAccountResult>>(
            (value) => BoundaryOk<VerifyCustomerAccountResult>(value),
            (error) => BoundaryErr<VerifyCustomerAccountResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'verify_customer_account_result_password_validation_error':
          return VerifyCustomerAccountResultPasswordValidationError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<VerifyCustomerAccountResult>>(
            (value) => BoundaryOk<VerifyCustomerAccountResult>(value),
            (error) => BoundaryErr<VerifyCustomerAccountResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'verify_customer_account_result_verification_token_expired_error':
          return VerifyCustomerAccountResultVerificationTokenExpiredError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<VerifyCustomerAccountResult>>(
            (value) => BoundaryOk<VerifyCustomerAccountResult>(value),
            (error) => BoundaryErr<VerifyCustomerAccountResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'verify_customer_account_result_verification_token_invalid_error':
          return VerifyCustomerAccountResultVerificationTokenInvalidError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<VerifyCustomerAccountResult>>(
            (value) => BoundaryOk<VerifyCustomerAccountResult>(value),
            (error) => BoundaryErr<VerifyCustomerAccountResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
      }
    }
    return BoundaryErr<VerifyCustomerAccountResult>(
      targetType: 'VerifyCustomerAccountResult',
      violations: <FieldViolation>[
        FieldViolation(
          path: '/kind',
          expected: 'String (one of: verify_customer_account_result_current_user, verify_customer_account_result_missing_password_error, verify_customer_account_result_native_auth_strategy_error, verify_customer_account_result_password_already_set_error, verify_customer_account_result_password_validation_error, verify_customer_account_result_verification_token_expired_error, verify_customer_account_result_verification_token_invalid_error)',
          actual: _boundaryDescribe(tag),
        ),
      ],
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64});
  static ZorphyBoundaryResult<VerifyCustomerAccountResult> fromJson(
    Map<String, dynamic> json,
  ) {
    return VerifyCustomerAccountResult.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [VerifyCustomerAccountResult].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<VerifyCustomerAccountResult, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      currentUserPointer => ZorphyLens<VerifyCustomerAccountResult, Object?>(
        path: currentUserPointer,
        get: (root) => switch (root) {
          VerifyCustomerAccountResultCurrentUser _node => _node.currentUser,
          _ => null,
        },
        set: (root, value) => switch (root) {
          VerifyCustomerAccountResultCurrentUser _node => _node.copyWith(
            currentUser: value as CurrentUser,
          ),
          _ => root,
        },
      ),
      missingPasswordErrorPointer =>
        ZorphyLens<VerifyCustomerAccountResult, Object?>(
          path: missingPasswordErrorPointer,
          get: (root) => switch (root) {
            VerifyCustomerAccountResultMissingPasswordError _node =>
              _node.missingPasswordError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            VerifyCustomerAccountResultMissingPasswordError _node =>
              _node.copyWith(
                missingPasswordError: value as MissingPasswordError,
              ),
            _ => root,
          },
        ),
      nativeAuthStrategyErrorPointer =>
        ZorphyLens<VerifyCustomerAccountResult, Object?>(
          path: nativeAuthStrategyErrorPointer,
          get: (root) => switch (root) {
            VerifyCustomerAccountResultNativeAuthStrategyError _node =>
              _node.nativeAuthStrategyError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            VerifyCustomerAccountResultNativeAuthStrategyError _node =>
              _node.copyWith(
                nativeAuthStrategyError: value as NativeAuthStrategyError,
              ),
            _ => root,
          },
        ),
      passwordAlreadySetErrorPointer =>
        ZorphyLens<VerifyCustomerAccountResult, Object?>(
          path: passwordAlreadySetErrorPointer,
          get: (root) => switch (root) {
            VerifyCustomerAccountResultPasswordAlreadySetError _node =>
              _node.passwordAlreadySetError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            VerifyCustomerAccountResultPasswordAlreadySetError _node =>
              _node.copyWith(
                passwordAlreadySetError: value as PasswordAlreadySetError,
              ),
            _ => root,
          },
        ),
      passwordValidationErrorPointer =>
        ZorphyLens<VerifyCustomerAccountResult, Object?>(
          path: passwordValidationErrorPointer,
          get: (root) => switch (root) {
            VerifyCustomerAccountResultPasswordValidationError _node =>
              _node.passwordValidationError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            VerifyCustomerAccountResultPasswordValidationError _node =>
              _node.copyWith(
                passwordValidationError: value as PasswordValidationError,
              ),
            _ => root,
          },
        ),
      verificationTokenExpiredErrorPointer =>
        ZorphyLens<VerifyCustomerAccountResult, Object?>(
          path: verificationTokenExpiredErrorPointer,
          get: (root) => switch (root) {
            VerifyCustomerAccountResultVerificationTokenExpiredError _node =>
              _node.verificationTokenExpiredError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            VerifyCustomerAccountResultVerificationTokenExpiredError _node =>
              _node.copyWith(
                verificationTokenExpiredError:
                    value as VerificationTokenExpiredError,
              ),
            _ => root,
          },
        ),
      verificationTokenInvalidErrorPointer =>
        ZorphyLens<VerifyCustomerAccountResult, Object?>(
          path: verificationTokenInvalidErrorPointer,
          get: (root) => switch (root) {
            VerifyCustomerAccountResultVerificationTokenInvalidError _node =>
              _node.verificationTokenInvalidError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            VerifyCustomerAccountResultVerificationTokenInvalidError _node =>
              _node.copyWith(
                verificationTokenInvalidError:
                    value as VerificationTokenInvalidError,
              ),
            _ => root,
          },
        ),
      _ => null,
    };
  }
}

final class VerifyCustomerAccountResultCurrentUser
    extends VerifyCustomerAccountResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const VerifyCustomerAccountResultCurrentUser.fromTrusted({
    required this.currentUser,
  });

  final CurrentUser currentUser;

  static const VerifyCustomerAccountResultCurrentUserLenses lenses =
      VerifyCustomerAccountResultCurrentUserLenses();

  static const ZorphyValueDescriptor<VerifyCustomerAccountResultCurrentUser>
  descriptor = _VerifyCustomerAccountResultCurrentUserDescriptor._();

  static const String currentUserPointer = '/currentUser';

  VerifyCustomerAccountResultCurrentUserCopyWith get copyWith =>
      _VerifyCustomerAccountResultCurrentUserCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VerifyCustomerAccountResultCurrentUser &&
        this.currentUser == other.currentUser;
  }

  @override
  int get hashCode => Object.hashAll([currentUser]);

  @override
  String toString() =>
      'VerifyCustomerAccountResultCurrentUser(currentUser: ${currentUser})';

  static ZorphyBoundaryResult<VerifyCustomerAccountResultCurrentUser> fromWire(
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
      return BoundaryErr<VerifyCustomerAccountResultCurrentUser>(
        targetType: 'VerifyCustomerAccountResultCurrentUser',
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
        if (!<String>{'currentUser', 'kind'}.contains(key)) {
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
    final Object? raw_currentUser = rawMap['currentUser'];
    CurrentUser? _currentUser;
    final map_currentUser = _boundaryObject(
      raw_currentUser,
      currentUserPointer,
      violations,
    );
    if (map_currentUser != null) {
      CurrentUser.fromWire(
        map_currentUser,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _currentUser = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, currentUserPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<VerifyCustomerAccountResultCurrentUser>(
        targetType: 'VerifyCustomerAccountResultCurrentUser',
        violations: violations,
      );
    }
    return BoundaryOk<VerifyCustomerAccountResultCurrentUser>(
      VerifyCustomerAccountResultCurrentUser.fromTrusted(
        currentUser: _currentUser!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding VerifyCustomerAccountResultCurrentUser',
      );
    }
    final map = <String, Object?>{
      'kind': 'verify_customer_account_result_current_user',
    };
    map['currentUser'] = this.currentUser.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<VerifyCustomerAccountResultCurrentUser> fromJson(
    Map<String, dynamic> json,
  ) {
    return VerifyCustomerAccountResultCurrentUser.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [VerifyCustomerAccountResultCurrentUser].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<VerifyCustomerAccountResultCurrentUser, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      currentUserPointer =>
        ZorphyLens<VerifyCustomerAccountResultCurrentUser, Object?>(
          path: currentUserPointer,
          get: (root) => root.currentUser,
          set: (root, value) =>
              root.copyWith(currentUser: value as CurrentUser),
        ),
      _ => null,
    };
  }
}

abstract interface class VerifyCustomerAccountResultCurrentUserCopyWith {
  VerifyCustomerAccountResultCurrentUser call({CurrentUser? currentUser});
}

final class _VerifyCustomerAccountResultCurrentUserCopyWith
    implements VerifyCustomerAccountResultCurrentUserCopyWith {
  const _VerifyCustomerAccountResultCurrentUserCopyWith(this._value);

  final VerifyCustomerAccountResultCurrentUser _value;

  @override
  VerifyCustomerAccountResultCurrentUser call({Object? currentUser}) {
    _value;
    return VerifyCustomerAccountResultCurrentUser.fromTrusted(
      currentUser: currentUser == null
          ? _value.currentUser
          : currentUser as CurrentUser,
    );
  }
}

final class VerifyCustomerAccountResultMissingPasswordError
    extends VerifyCustomerAccountResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const VerifyCustomerAccountResultMissingPasswordError.fromTrusted({
    required this.missingPasswordError,
  });

  final MissingPasswordError missingPasswordError;

  static const VerifyCustomerAccountResultMissingPasswordErrorLenses lenses =
      VerifyCustomerAccountResultMissingPasswordErrorLenses();

  static const ZorphyValueDescriptor<
    VerifyCustomerAccountResultMissingPasswordError
  >
  descriptor = _VerifyCustomerAccountResultMissingPasswordErrorDescriptor._();

  static const String missingPasswordErrorPointer = '/missingPasswordError';

  VerifyCustomerAccountResultMissingPasswordErrorCopyWith get copyWith =>
      _VerifyCustomerAccountResultMissingPasswordErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VerifyCustomerAccountResultMissingPasswordError &&
        this.missingPasswordError == other.missingPasswordError;
  }

  @override
  int get hashCode => Object.hashAll([missingPasswordError]);

  @override
  String toString() =>
      'VerifyCustomerAccountResultMissingPasswordError(missingPasswordError: ${missingPasswordError})';

  static ZorphyBoundaryResult<VerifyCustomerAccountResultMissingPasswordError>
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
      return BoundaryErr<VerifyCustomerAccountResultMissingPasswordError>(
        targetType: 'VerifyCustomerAccountResultMissingPasswordError',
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
      return BoundaryErr<VerifyCustomerAccountResultMissingPasswordError>(
        targetType: 'VerifyCustomerAccountResultMissingPasswordError',
        violations: violations,
      );
    }
    return BoundaryOk<VerifyCustomerAccountResultMissingPasswordError>(
      VerifyCustomerAccountResultMissingPasswordError.fromTrusted(
        missingPasswordError: _missingPasswordError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding VerifyCustomerAccountResultMissingPasswordError',
      );
    }
    final map = <String, Object?>{
      'kind': 'verify_customer_account_result_missing_password_error',
    };
    map['missingPasswordError'] = this.missingPasswordError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<VerifyCustomerAccountResultMissingPasswordError>
  fromJson(Map<String, dynamic> json) {
    return VerifyCustomerAccountResultMissingPasswordError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [VerifyCustomerAccountResultMissingPasswordError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<VerifyCustomerAccountResultMissingPasswordError, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      missingPasswordErrorPointer =>
        ZorphyLens<VerifyCustomerAccountResultMissingPasswordError, Object?>(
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

abstract interface class VerifyCustomerAccountResultMissingPasswordErrorCopyWith {
  VerifyCustomerAccountResultMissingPasswordError call({
    MissingPasswordError? missingPasswordError,
  });
}

final class _VerifyCustomerAccountResultMissingPasswordErrorCopyWith
    implements VerifyCustomerAccountResultMissingPasswordErrorCopyWith {
  const _VerifyCustomerAccountResultMissingPasswordErrorCopyWith(this._value);

  final VerifyCustomerAccountResultMissingPasswordError _value;

  @override
  VerifyCustomerAccountResultMissingPasswordError call({
    Object? missingPasswordError,
  }) {
    _value;
    return VerifyCustomerAccountResultMissingPasswordError.fromTrusted(
      missingPasswordError: missingPasswordError == null
          ? _value.missingPasswordError
          : missingPasswordError as MissingPasswordError,
    );
  }
}

final class VerifyCustomerAccountResultNativeAuthStrategyError
    extends VerifyCustomerAccountResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const VerifyCustomerAccountResultNativeAuthStrategyError.fromTrusted({
    required this.nativeAuthStrategyError,
  });

  final NativeAuthStrategyError nativeAuthStrategyError;

  static const VerifyCustomerAccountResultNativeAuthStrategyErrorLenses lenses =
      VerifyCustomerAccountResultNativeAuthStrategyErrorLenses();

  static const ZorphyValueDescriptor<
    VerifyCustomerAccountResultNativeAuthStrategyError
  >
  descriptor =
      _VerifyCustomerAccountResultNativeAuthStrategyErrorDescriptor._();

  static const String nativeAuthStrategyErrorPointer =
      '/nativeAuthStrategyError';

  VerifyCustomerAccountResultNativeAuthStrategyErrorCopyWith get copyWith =>
      _VerifyCustomerAccountResultNativeAuthStrategyErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VerifyCustomerAccountResultNativeAuthStrategyError &&
        this.nativeAuthStrategyError == other.nativeAuthStrategyError;
  }

  @override
  int get hashCode => Object.hashAll([nativeAuthStrategyError]);

  @override
  String toString() =>
      'VerifyCustomerAccountResultNativeAuthStrategyError(nativeAuthStrategyError: ${nativeAuthStrategyError})';

  static ZorphyBoundaryResult<
    VerifyCustomerAccountResultNativeAuthStrategyError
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
      return BoundaryErr<VerifyCustomerAccountResultNativeAuthStrategyError>(
        targetType: 'VerifyCustomerAccountResultNativeAuthStrategyError',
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
      return BoundaryErr<VerifyCustomerAccountResultNativeAuthStrategyError>(
        targetType: 'VerifyCustomerAccountResultNativeAuthStrategyError',
        violations: violations,
      );
    }
    return BoundaryOk<VerifyCustomerAccountResultNativeAuthStrategyError>(
      VerifyCustomerAccountResultNativeAuthStrategyError.fromTrusted(
        nativeAuthStrategyError: _nativeAuthStrategyError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding VerifyCustomerAccountResultNativeAuthStrategyError',
      );
    }
    final map = <String, Object?>{
      'kind': 'verify_customer_account_result_native_auth_strategy_error',
    };
    map['nativeAuthStrategyError'] = this.nativeAuthStrategyError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<
    VerifyCustomerAccountResultNativeAuthStrategyError
  >
  fromJson(Map<String, dynamic> json) {
    return VerifyCustomerAccountResultNativeAuthStrategyError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [VerifyCustomerAccountResultNativeAuthStrategyError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    VerifyCustomerAccountResultNativeAuthStrategyError,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      nativeAuthStrategyErrorPointer =>
        ZorphyLens<VerifyCustomerAccountResultNativeAuthStrategyError, Object?>(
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

abstract interface class VerifyCustomerAccountResultNativeAuthStrategyErrorCopyWith {
  VerifyCustomerAccountResultNativeAuthStrategyError call({
    NativeAuthStrategyError? nativeAuthStrategyError,
  });
}

final class _VerifyCustomerAccountResultNativeAuthStrategyErrorCopyWith
    implements VerifyCustomerAccountResultNativeAuthStrategyErrorCopyWith {
  const _VerifyCustomerAccountResultNativeAuthStrategyErrorCopyWith(
    this._value,
  );

  final VerifyCustomerAccountResultNativeAuthStrategyError _value;

  @override
  VerifyCustomerAccountResultNativeAuthStrategyError call({
    Object? nativeAuthStrategyError,
  }) {
    _value;
    return VerifyCustomerAccountResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: nativeAuthStrategyError == null
          ? _value.nativeAuthStrategyError
          : nativeAuthStrategyError as NativeAuthStrategyError,
    );
  }
}

final class VerifyCustomerAccountResultPasswordAlreadySetError
    extends VerifyCustomerAccountResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const VerifyCustomerAccountResultPasswordAlreadySetError.fromTrusted({
    required this.passwordAlreadySetError,
  });

  final PasswordAlreadySetError passwordAlreadySetError;

  static const VerifyCustomerAccountResultPasswordAlreadySetErrorLenses lenses =
      VerifyCustomerAccountResultPasswordAlreadySetErrorLenses();

  static const ZorphyValueDescriptor<
    VerifyCustomerAccountResultPasswordAlreadySetError
  >
  descriptor =
      _VerifyCustomerAccountResultPasswordAlreadySetErrorDescriptor._();

  static const String passwordAlreadySetErrorPointer =
      '/passwordAlreadySetError';

  VerifyCustomerAccountResultPasswordAlreadySetErrorCopyWith get copyWith =>
      _VerifyCustomerAccountResultPasswordAlreadySetErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VerifyCustomerAccountResultPasswordAlreadySetError &&
        this.passwordAlreadySetError == other.passwordAlreadySetError;
  }

  @override
  int get hashCode => Object.hashAll([passwordAlreadySetError]);

  @override
  String toString() =>
      'VerifyCustomerAccountResultPasswordAlreadySetError(passwordAlreadySetError: ${passwordAlreadySetError})';

  static ZorphyBoundaryResult<
    VerifyCustomerAccountResultPasswordAlreadySetError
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
      return BoundaryErr<VerifyCustomerAccountResultPasswordAlreadySetError>(
        targetType: 'VerifyCustomerAccountResultPasswordAlreadySetError',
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
        if (!<String>{'passwordAlreadySetError', 'kind'}.contains(key)) {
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
    final Object? raw_passwordAlreadySetError =
        rawMap['passwordAlreadySetError'];
    PasswordAlreadySetError? _passwordAlreadySetError;
    final map_passwordAlreadySetError = _boundaryObject(
      raw_passwordAlreadySetError,
      passwordAlreadySetErrorPointer,
      violations,
    );
    if (map_passwordAlreadySetError != null) {
      PasswordAlreadySetError.fromWire(
        map_passwordAlreadySetError,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _passwordAlreadySetError = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, passwordAlreadySetErrorPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<VerifyCustomerAccountResultPasswordAlreadySetError>(
        targetType: 'VerifyCustomerAccountResultPasswordAlreadySetError',
        violations: violations,
      );
    }
    return BoundaryOk<VerifyCustomerAccountResultPasswordAlreadySetError>(
      VerifyCustomerAccountResultPasswordAlreadySetError.fromTrusted(
        passwordAlreadySetError: _passwordAlreadySetError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding VerifyCustomerAccountResultPasswordAlreadySetError',
      );
    }
    final map = <String, Object?>{
      'kind': 'verify_customer_account_result_password_already_set_error',
    };
    map['passwordAlreadySetError'] = this.passwordAlreadySetError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<
    VerifyCustomerAccountResultPasswordAlreadySetError
  >
  fromJson(Map<String, dynamic> json) {
    return VerifyCustomerAccountResultPasswordAlreadySetError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [VerifyCustomerAccountResultPasswordAlreadySetError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    VerifyCustomerAccountResultPasswordAlreadySetError,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      passwordAlreadySetErrorPointer =>
        ZorphyLens<VerifyCustomerAccountResultPasswordAlreadySetError, Object?>(
          path: passwordAlreadySetErrorPointer,
          get: (root) => root.passwordAlreadySetError,
          set: (root, value) => root.copyWith(
            passwordAlreadySetError: value as PasswordAlreadySetError,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class VerifyCustomerAccountResultPasswordAlreadySetErrorCopyWith {
  VerifyCustomerAccountResultPasswordAlreadySetError call({
    PasswordAlreadySetError? passwordAlreadySetError,
  });
}

final class _VerifyCustomerAccountResultPasswordAlreadySetErrorCopyWith
    implements VerifyCustomerAccountResultPasswordAlreadySetErrorCopyWith {
  const _VerifyCustomerAccountResultPasswordAlreadySetErrorCopyWith(
    this._value,
  );

  final VerifyCustomerAccountResultPasswordAlreadySetError _value;

  @override
  VerifyCustomerAccountResultPasswordAlreadySetError call({
    Object? passwordAlreadySetError,
  }) {
    _value;
    return VerifyCustomerAccountResultPasswordAlreadySetError.fromTrusted(
      passwordAlreadySetError: passwordAlreadySetError == null
          ? _value.passwordAlreadySetError
          : passwordAlreadySetError as PasswordAlreadySetError,
    );
  }
}

final class VerifyCustomerAccountResultPasswordValidationError
    extends VerifyCustomerAccountResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const VerifyCustomerAccountResultPasswordValidationError.fromTrusted({
    required this.passwordValidationError,
  });

  final PasswordValidationError passwordValidationError;

  static const VerifyCustomerAccountResultPasswordValidationErrorLenses lenses =
      VerifyCustomerAccountResultPasswordValidationErrorLenses();

  static const ZorphyValueDescriptor<
    VerifyCustomerAccountResultPasswordValidationError
  >
  descriptor =
      _VerifyCustomerAccountResultPasswordValidationErrorDescriptor._();

  static const String passwordValidationErrorPointer =
      '/passwordValidationError';

  VerifyCustomerAccountResultPasswordValidationErrorCopyWith get copyWith =>
      _VerifyCustomerAccountResultPasswordValidationErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VerifyCustomerAccountResultPasswordValidationError &&
        this.passwordValidationError == other.passwordValidationError;
  }

  @override
  int get hashCode => Object.hashAll([passwordValidationError]);

  @override
  String toString() =>
      'VerifyCustomerAccountResultPasswordValidationError(passwordValidationError: ${passwordValidationError})';

  static ZorphyBoundaryResult<
    VerifyCustomerAccountResultPasswordValidationError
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
      return BoundaryErr<VerifyCustomerAccountResultPasswordValidationError>(
        targetType: 'VerifyCustomerAccountResultPasswordValidationError',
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
      return BoundaryErr<VerifyCustomerAccountResultPasswordValidationError>(
        targetType: 'VerifyCustomerAccountResultPasswordValidationError',
        violations: violations,
      );
    }
    return BoundaryOk<VerifyCustomerAccountResultPasswordValidationError>(
      VerifyCustomerAccountResultPasswordValidationError.fromTrusted(
        passwordValidationError: _passwordValidationError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding VerifyCustomerAccountResultPasswordValidationError',
      );
    }
    final map = <String, Object?>{
      'kind': 'verify_customer_account_result_password_validation_error',
    };
    map['passwordValidationError'] = this.passwordValidationError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<
    VerifyCustomerAccountResultPasswordValidationError
  >
  fromJson(Map<String, dynamic> json) {
    return VerifyCustomerAccountResultPasswordValidationError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [VerifyCustomerAccountResultPasswordValidationError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    VerifyCustomerAccountResultPasswordValidationError,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      passwordValidationErrorPointer =>
        ZorphyLens<VerifyCustomerAccountResultPasswordValidationError, Object?>(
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

abstract interface class VerifyCustomerAccountResultPasswordValidationErrorCopyWith {
  VerifyCustomerAccountResultPasswordValidationError call({
    PasswordValidationError? passwordValidationError,
  });
}

final class _VerifyCustomerAccountResultPasswordValidationErrorCopyWith
    implements VerifyCustomerAccountResultPasswordValidationErrorCopyWith {
  const _VerifyCustomerAccountResultPasswordValidationErrorCopyWith(
    this._value,
  );

  final VerifyCustomerAccountResultPasswordValidationError _value;

  @override
  VerifyCustomerAccountResultPasswordValidationError call({
    Object? passwordValidationError,
  }) {
    _value;
    return VerifyCustomerAccountResultPasswordValidationError.fromTrusted(
      passwordValidationError: passwordValidationError == null
          ? _value.passwordValidationError
          : passwordValidationError as PasswordValidationError,
    );
  }
}

final class VerifyCustomerAccountResultVerificationTokenExpiredError
    extends VerifyCustomerAccountResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const VerifyCustomerAccountResultVerificationTokenExpiredError.fromTrusted({
    required this.verificationTokenExpiredError,
  });

  final VerificationTokenExpiredError verificationTokenExpiredError;

  static const VerifyCustomerAccountResultVerificationTokenExpiredErrorLenses
  lenses = VerifyCustomerAccountResultVerificationTokenExpiredErrorLenses();

  static const ZorphyValueDescriptor<
    VerifyCustomerAccountResultVerificationTokenExpiredError
  >
  descriptor =
      _VerifyCustomerAccountResultVerificationTokenExpiredErrorDescriptor._();

  static const String verificationTokenExpiredErrorPointer =
      '/verificationTokenExpiredError';

  VerifyCustomerAccountResultVerificationTokenExpiredErrorCopyWith
  get copyWith =>
      _VerifyCustomerAccountResultVerificationTokenExpiredErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VerifyCustomerAccountResultVerificationTokenExpiredError &&
        this.verificationTokenExpiredError ==
            other.verificationTokenExpiredError;
  }

  @override
  int get hashCode => Object.hashAll([verificationTokenExpiredError]);

  @override
  String toString() =>
      'VerifyCustomerAccountResultVerificationTokenExpiredError(verificationTokenExpiredError: ${verificationTokenExpiredError})';

  static ZorphyBoundaryResult<
    VerifyCustomerAccountResultVerificationTokenExpiredError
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
        VerifyCustomerAccountResultVerificationTokenExpiredError
      >(
        targetType: 'VerifyCustomerAccountResultVerificationTokenExpiredError',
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
        if (!<String>{'verificationTokenExpiredError', 'kind'}.contains(key)) {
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
    final Object? raw_verificationTokenExpiredError =
        rawMap['verificationTokenExpiredError'];
    VerificationTokenExpiredError? _verificationTokenExpiredError;
    final map_verificationTokenExpiredError = _boundaryObject(
      raw_verificationTokenExpiredError,
      verificationTokenExpiredErrorPointer,
      violations,
    );
    if (map_verificationTokenExpiredError != null) {
      VerificationTokenExpiredError.fromWire(
        map_verificationTokenExpiredError,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _verificationTokenExpiredError = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(
            error.violations,
            verificationTokenExpiredErrorPointer,
          ),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<
        VerifyCustomerAccountResultVerificationTokenExpiredError
      >(
        targetType: 'VerifyCustomerAccountResultVerificationTokenExpiredError',
        violations: violations,
      );
    }
    return BoundaryOk<VerifyCustomerAccountResultVerificationTokenExpiredError>(
      VerifyCustomerAccountResultVerificationTokenExpiredError.fromTrusted(
        verificationTokenExpiredError: _verificationTokenExpiredError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding VerifyCustomerAccountResultVerificationTokenExpiredError',
      );
    }
    final map = <String, Object?>{
      'kind': 'verify_customer_account_result_verification_token_expired_error',
    };
    map['verificationTokenExpiredError'] = this.verificationTokenExpiredError
        .toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<
    VerifyCustomerAccountResultVerificationTokenExpiredError
  >
  fromJson(Map<String, dynamic> json) {
    return VerifyCustomerAccountResultVerificationTokenExpiredError.fromWire(
      json,
    );
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [VerifyCustomerAccountResultVerificationTokenExpiredError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    VerifyCustomerAccountResultVerificationTokenExpiredError,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      verificationTokenExpiredErrorPointer =>
        ZorphyLens<
          VerifyCustomerAccountResultVerificationTokenExpiredError,
          Object?
        >(
          path: verificationTokenExpiredErrorPointer,
          get: (root) => root.verificationTokenExpiredError,
          set: (root, value) => root.copyWith(
            verificationTokenExpiredError:
                value as VerificationTokenExpiredError,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class VerifyCustomerAccountResultVerificationTokenExpiredErrorCopyWith {
  VerifyCustomerAccountResultVerificationTokenExpiredError call({
    VerificationTokenExpiredError? verificationTokenExpiredError,
  });
}

final class _VerifyCustomerAccountResultVerificationTokenExpiredErrorCopyWith
    implements
        VerifyCustomerAccountResultVerificationTokenExpiredErrorCopyWith {
  const _VerifyCustomerAccountResultVerificationTokenExpiredErrorCopyWith(
    this._value,
  );

  final VerifyCustomerAccountResultVerificationTokenExpiredError _value;

  @override
  VerifyCustomerAccountResultVerificationTokenExpiredError call({
    Object? verificationTokenExpiredError,
  }) {
    _value;
    return VerifyCustomerAccountResultVerificationTokenExpiredError.fromTrusted(
      verificationTokenExpiredError: verificationTokenExpiredError == null
          ? _value.verificationTokenExpiredError
          : verificationTokenExpiredError as VerificationTokenExpiredError,
    );
  }
}

final class VerifyCustomerAccountResultVerificationTokenInvalidError
    extends VerifyCustomerAccountResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const VerifyCustomerAccountResultVerificationTokenInvalidError.fromTrusted({
    required this.verificationTokenInvalidError,
  });

  final VerificationTokenInvalidError verificationTokenInvalidError;

  static const VerifyCustomerAccountResultVerificationTokenInvalidErrorLenses
  lenses = VerifyCustomerAccountResultVerificationTokenInvalidErrorLenses();

  static const ZorphyValueDescriptor<
    VerifyCustomerAccountResultVerificationTokenInvalidError
  >
  descriptor =
      _VerifyCustomerAccountResultVerificationTokenInvalidErrorDescriptor._();

  static const String verificationTokenInvalidErrorPointer =
      '/verificationTokenInvalidError';

  VerifyCustomerAccountResultVerificationTokenInvalidErrorCopyWith
  get copyWith =>
      _VerifyCustomerAccountResultVerificationTokenInvalidErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VerifyCustomerAccountResultVerificationTokenInvalidError &&
        this.verificationTokenInvalidError ==
            other.verificationTokenInvalidError;
  }

  @override
  int get hashCode => Object.hashAll([verificationTokenInvalidError]);

  @override
  String toString() =>
      'VerifyCustomerAccountResultVerificationTokenInvalidError(verificationTokenInvalidError: ${verificationTokenInvalidError})';

  static ZorphyBoundaryResult<
    VerifyCustomerAccountResultVerificationTokenInvalidError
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
        VerifyCustomerAccountResultVerificationTokenInvalidError
      >(
        targetType: 'VerifyCustomerAccountResultVerificationTokenInvalidError',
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
        if (!<String>{'verificationTokenInvalidError', 'kind'}.contains(key)) {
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
    final Object? raw_verificationTokenInvalidError =
        rawMap['verificationTokenInvalidError'];
    VerificationTokenInvalidError? _verificationTokenInvalidError;
    final map_verificationTokenInvalidError = _boundaryObject(
      raw_verificationTokenInvalidError,
      verificationTokenInvalidErrorPointer,
      violations,
    );
    if (map_verificationTokenInvalidError != null) {
      VerificationTokenInvalidError.fromWire(
        map_verificationTokenInvalidError,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _verificationTokenInvalidError = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(
            error.violations,
            verificationTokenInvalidErrorPointer,
          ),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<
        VerifyCustomerAccountResultVerificationTokenInvalidError
      >(
        targetType: 'VerifyCustomerAccountResultVerificationTokenInvalidError',
        violations: violations,
      );
    }
    return BoundaryOk<VerifyCustomerAccountResultVerificationTokenInvalidError>(
      VerifyCustomerAccountResultVerificationTokenInvalidError.fromTrusted(
        verificationTokenInvalidError: _verificationTokenInvalidError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding VerifyCustomerAccountResultVerificationTokenInvalidError',
      );
    }
    final map = <String, Object?>{
      'kind': 'verify_customer_account_result_verification_token_invalid_error',
    };
    map['verificationTokenInvalidError'] = this.verificationTokenInvalidError
        .toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<
    VerifyCustomerAccountResultVerificationTokenInvalidError
  >
  fromJson(Map<String, dynamic> json) {
    return VerifyCustomerAccountResultVerificationTokenInvalidError.fromWire(
      json,
    );
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [VerifyCustomerAccountResultVerificationTokenInvalidError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    VerifyCustomerAccountResultVerificationTokenInvalidError,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      verificationTokenInvalidErrorPointer =>
        ZorphyLens<
          VerifyCustomerAccountResultVerificationTokenInvalidError,
          Object?
        >(
          path: verificationTokenInvalidErrorPointer,
          get: (root) => root.verificationTokenInvalidError,
          set: (root, value) => root.copyWith(
            verificationTokenInvalidError:
                value as VerificationTokenInvalidError,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class VerifyCustomerAccountResultVerificationTokenInvalidErrorCopyWith {
  VerifyCustomerAccountResultVerificationTokenInvalidError call({
    VerificationTokenInvalidError? verificationTokenInvalidError,
  });
}

final class _VerifyCustomerAccountResultVerificationTokenInvalidErrorCopyWith
    implements
        VerifyCustomerAccountResultVerificationTokenInvalidErrorCopyWith {
  const _VerifyCustomerAccountResultVerificationTokenInvalidErrorCopyWith(
    this._value,
  );

  final VerifyCustomerAccountResultVerificationTokenInvalidError _value;

  @override
  VerifyCustomerAccountResultVerificationTokenInvalidError call({
    Object? verificationTokenInvalidError,
  }) {
    _value;
    return VerifyCustomerAccountResultVerificationTokenInvalidError.fromTrusted(
      verificationTokenInvalidError: verificationTokenInvalidError == null
          ? _value.verificationTokenInvalidError
          : verificationTokenInvalidError as VerificationTokenInvalidError,
    );
  }
}

class VerifyCustomerAccountResultMockData {
  VerifyCustomerAccountResultMockData._();

  static VerifyCustomerAccountResult single({int seed = 0, int depth = 0}) {
    return switch (seed % 7) {
      0 => VerifyCustomerAccountResultCurrentUserMockData.single(
        seed: seed,
        depth: depth,
      ),
      1 => VerifyCustomerAccountResultMissingPasswordErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      2 => VerifyCustomerAccountResultNativeAuthStrategyErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      3 => VerifyCustomerAccountResultPasswordAlreadySetErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      4 => VerifyCustomerAccountResultPasswordValidationErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      5 =>
        VerifyCustomerAccountResultVerificationTokenExpiredErrorMockData.single(
          seed: seed,
          depth: depth,
        ),
      6 =>
        VerifyCustomerAccountResultVerificationTokenInvalidErrorMockData.single(
          seed: seed,
          depth: depth,
        ),
      _ => throw StateError('seed outside the rotation'),
    };
  }

  static VerifyCustomerAccountResult? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<VerifyCustomerAccountResult> list({int count = 10}) {
    return List<VerifyCustomerAccountResult>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class VerifyCustomerAccountResultWireFixtures {
  VerifyCustomerAccountResultWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return VerifyCustomerAccountResultMockData.single(seed: seed).toWire();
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
    maps.add(Map<String, Object?>.of(base)..remove('currentUser'));
    final base1 = validMap(seed: 1);
    maps.add(Map<String, Object?>.of(base1)..remove('missingPasswordError'));
    final base2 = validMap(seed: 2);
    maps.add(Map<String, Object?>.of(base2)..remove('nativeAuthStrategyError'));
    final base3 = validMap(seed: 3);
    maps.add(Map<String, Object?>.of(base3)..remove('passwordAlreadySetError'));
    final base4 = validMap(seed: 4);
    maps.add(Map<String, Object?>.of(base4)..remove('passwordValidationError'));
    final base5 = validMap(seed: 5);
    maps.add(
      Map<String, Object?>.of(base5)..remove('verificationTokenExpiredError'),
    );
    final base6 = validMap(seed: 6);
    maps.add(
      Map<String, Object?>.of(base6)..remove('verificationTokenInvalidError'),
    );
    return maps;
  }
}

class VerifyCustomerAccountResultCurrentUserMockData {
  VerifyCustomerAccountResultCurrentUserMockData._();

  static VerifyCustomerAccountResultCurrentUser single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'VerifyCustomerAccountResultCurrentUserMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return VerifyCustomerAccountResultCurrentUser.fromTrusted(
      currentUser: CurrentUserMockData.single(seed: seed, depth: depth + 1),
    );
  }

  static VerifyCustomerAccountResultCurrentUser? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<VerifyCustomerAccountResultCurrentUser> list({int count = 10}) {
    return List<VerifyCustomerAccountResultCurrentUser>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class VerifyCustomerAccountResultCurrentUserWireFixtures {
  VerifyCustomerAccountResultCurrentUserWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return VerifyCustomerAccountResultCurrentUserMockData.single(seed: seed)
        .toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('currentUser'));
    return maps;
  }
}

class VerifyCustomerAccountResultMissingPasswordErrorMockData {
  VerifyCustomerAccountResultMissingPasswordErrorMockData._();

  static VerifyCustomerAccountResultMissingPasswordError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'VerifyCustomerAccountResultMissingPasswordErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return VerifyCustomerAccountResultMissingPasswordError.fromTrusted(
      missingPasswordError: MissingPasswordErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static VerifyCustomerAccountResultMissingPasswordError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<VerifyCustomerAccountResultMissingPasswordError> list({
    int count = 10,
  }) {
    return List<VerifyCustomerAccountResultMissingPasswordError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class VerifyCustomerAccountResultMissingPasswordErrorWireFixtures {
  VerifyCustomerAccountResultMissingPasswordErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return VerifyCustomerAccountResultMissingPasswordErrorMockData.single(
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

class VerifyCustomerAccountResultNativeAuthStrategyErrorMockData {
  VerifyCustomerAccountResultNativeAuthStrategyErrorMockData._();

  static VerifyCustomerAccountResultNativeAuthStrategyError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'VerifyCustomerAccountResultNativeAuthStrategyErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return VerifyCustomerAccountResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: NativeAuthStrategyErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static VerifyCustomerAccountResultNativeAuthStrategyError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<VerifyCustomerAccountResultNativeAuthStrategyError> list({
    int count = 10,
  }) {
    return List<VerifyCustomerAccountResultNativeAuthStrategyError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class VerifyCustomerAccountResultNativeAuthStrategyErrorWireFixtures {
  VerifyCustomerAccountResultNativeAuthStrategyErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return VerifyCustomerAccountResultNativeAuthStrategyErrorMockData.single(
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

class VerifyCustomerAccountResultPasswordAlreadySetErrorMockData {
  VerifyCustomerAccountResultPasswordAlreadySetErrorMockData._();

  static VerifyCustomerAccountResultPasswordAlreadySetError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'VerifyCustomerAccountResultPasswordAlreadySetErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return VerifyCustomerAccountResultPasswordAlreadySetError.fromTrusted(
      passwordAlreadySetError: PasswordAlreadySetErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static VerifyCustomerAccountResultPasswordAlreadySetError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<VerifyCustomerAccountResultPasswordAlreadySetError> list({
    int count = 10,
  }) {
    return List<VerifyCustomerAccountResultPasswordAlreadySetError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class VerifyCustomerAccountResultPasswordAlreadySetErrorWireFixtures {
  VerifyCustomerAccountResultPasswordAlreadySetErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return VerifyCustomerAccountResultPasswordAlreadySetErrorMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('passwordAlreadySetError'));
    return maps;
  }
}

class VerifyCustomerAccountResultPasswordValidationErrorMockData {
  VerifyCustomerAccountResultPasswordValidationErrorMockData._();

  static VerifyCustomerAccountResultPasswordValidationError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'VerifyCustomerAccountResultPasswordValidationErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return VerifyCustomerAccountResultPasswordValidationError.fromTrusted(
      passwordValidationError: PasswordValidationErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static VerifyCustomerAccountResultPasswordValidationError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<VerifyCustomerAccountResultPasswordValidationError> list({
    int count = 10,
  }) {
    return List<VerifyCustomerAccountResultPasswordValidationError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class VerifyCustomerAccountResultPasswordValidationErrorWireFixtures {
  VerifyCustomerAccountResultPasswordValidationErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return VerifyCustomerAccountResultPasswordValidationErrorMockData.single(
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

class VerifyCustomerAccountResultVerificationTokenExpiredErrorMockData {
  VerifyCustomerAccountResultVerificationTokenExpiredErrorMockData._();

  static VerifyCustomerAccountResultVerificationTokenExpiredError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'VerifyCustomerAccountResultVerificationTokenExpiredErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return VerifyCustomerAccountResultVerificationTokenExpiredError.fromTrusted(
      verificationTokenExpiredError:
          VerificationTokenExpiredErrorMockData.single(
            seed: seed,
            depth: depth + 1,
          ),
    );
  }

  static VerifyCustomerAccountResultVerificationTokenExpiredError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<VerifyCustomerAccountResultVerificationTokenExpiredError> list({
    int count = 10,
  }) {
    return List<
      VerifyCustomerAccountResultVerificationTokenExpiredError
    >.generate(count, (index) => single(seed: index));
  }
}

class VerifyCustomerAccountResultVerificationTokenExpiredErrorWireFixtures {
  VerifyCustomerAccountResultVerificationTokenExpiredErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return VerifyCustomerAccountResultVerificationTokenExpiredErrorMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(
      Map<String, Object?>.of(base)..remove('verificationTokenExpiredError'),
    );
    return maps;
  }
}

class VerifyCustomerAccountResultVerificationTokenInvalidErrorMockData {
  VerifyCustomerAccountResultVerificationTokenInvalidErrorMockData._();

  static VerifyCustomerAccountResultVerificationTokenInvalidError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'VerifyCustomerAccountResultVerificationTokenInvalidErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return VerifyCustomerAccountResultVerificationTokenInvalidError.fromTrusted(
      verificationTokenInvalidError:
          VerificationTokenInvalidErrorMockData.single(
            seed: seed,
            depth: depth + 1,
          ),
    );
  }

  static VerifyCustomerAccountResultVerificationTokenInvalidError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<VerifyCustomerAccountResultVerificationTokenInvalidError> list({
    int count = 10,
  }) {
    return List<
      VerifyCustomerAccountResultVerificationTokenInvalidError
    >.generate(count, (index) => single(seed: index));
  }
}

class VerifyCustomerAccountResultVerificationTokenInvalidErrorWireFixtures {
  VerifyCustomerAccountResultVerificationTokenInvalidErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return VerifyCustomerAccountResultVerificationTokenInvalidErrorMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(
      Map<String, Object?>.of(base)..remove('verificationTokenInvalidError'),
    );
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

/// Typed lenses over [VerifyCustomerAccountResultCurrentUser] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `VerifyCustomerAccountResultCurrentUser.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class VerifyCustomerAccountResultCurrentUserLenses {
  const VerifyCustomerAccountResultCurrentUserLenses();

  ZorphyLens<VerifyCustomerAccountResultCurrentUser, CurrentUser>
  get currentUser =>
      const ZorphyLens<VerifyCustomerAccountResultCurrentUser, CurrentUser>(
        path: VerifyCustomerAccountResultCurrentUser.currentUserPointer,
        get: _getCurrentUser,
        set: _setCurrentUser,
      );

  static CurrentUser _getCurrentUser(
    VerifyCustomerAccountResultCurrentUser root,
  ) => root.currentUser;

  static VerifyCustomerAccountResultCurrentUser _setCurrentUser(
    VerifyCustomerAccountResultCurrentUser root,
    CurrentUser value,
  ) => root.copyWith(currentUser: value);
}

/// Typed lenses over [VerifyCustomerAccountResultMissingPasswordError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `VerifyCustomerAccountResultMissingPasswordError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class VerifyCustomerAccountResultMissingPasswordErrorLenses {
  const VerifyCustomerAccountResultMissingPasswordErrorLenses();

  ZorphyLens<
    VerifyCustomerAccountResultMissingPasswordError,
    MissingPasswordError
  >
  get missingPasswordError =>
      const ZorphyLens<
        VerifyCustomerAccountResultMissingPasswordError,
        MissingPasswordError
      >(
        path: VerifyCustomerAccountResultMissingPasswordError
            .missingPasswordErrorPointer,
        get: _getMissingPasswordError,
        set: _setMissingPasswordError,
      );

  static MissingPasswordError _getMissingPasswordError(
    VerifyCustomerAccountResultMissingPasswordError root,
  ) => root.missingPasswordError;

  static VerifyCustomerAccountResultMissingPasswordError
  _setMissingPasswordError(
    VerifyCustomerAccountResultMissingPasswordError root,
    MissingPasswordError value,
  ) => root.copyWith(missingPasswordError: value);
}

/// Typed lenses over [VerifyCustomerAccountResultNativeAuthStrategyError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `VerifyCustomerAccountResultNativeAuthStrategyError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class VerifyCustomerAccountResultNativeAuthStrategyErrorLenses {
  const VerifyCustomerAccountResultNativeAuthStrategyErrorLenses();

  ZorphyLens<
    VerifyCustomerAccountResultNativeAuthStrategyError,
    NativeAuthStrategyError
  >
  get nativeAuthStrategyError =>
      const ZorphyLens<
        VerifyCustomerAccountResultNativeAuthStrategyError,
        NativeAuthStrategyError
      >(
        path: VerifyCustomerAccountResultNativeAuthStrategyError
            .nativeAuthStrategyErrorPointer,
        get: _getNativeAuthStrategyError,
        set: _setNativeAuthStrategyError,
      );

  static NativeAuthStrategyError _getNativeAuthStrategyError(
    VerifyCustomerAccountResultNativeAuthStrategyError root,
  ) => root.nativeAuthStrategyError;

  static VerifyCustomerAccountResultNativeAuthStrategyError
  _setNativeAuthStrategyError(
    VerifyCustomerAccountResultNativeAuthStrategyError root,
    NativeAuthStrategyError value,
  ) => root.copyWith(nativeAuthStrategyError: value);
}

/// Typed lenses over [VerifyCustomerAccountResultPasswordAlreadySetError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `VerifyCustomerAccountResultPasswordAlreadySetError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class VerifyCustomerAccountResultPasswordAlreadySetErrorLenses {
  const VerifyCustomerAccountResultPasswordAlreadySetErrorLenses();

  ZorphyLens<
    VerifyCustomerAccountResultPasswordAlreadySetError,
    PasswordAlreadySetError
  >
  get passwordAlreadySetError =>
      const ZorphyLens<
        VerifyCustomerAccountResultPasswordAlreadySetError,
        PasswordAlreadySetError
      >(
        path: VerifyCustomerAccountResultPasswordAlreadySetError
            .passwordAlreadySetErrorPointer,
        get: _getPasswordAlreadySetError,
        set: _setPasswordAlreadySetError,
      );

  static PasswordAlreadySetError _getPasswordAlreadySetError(
    VerifyCustomerAccountResultPasswordAlreadySetError root,
  ) => root.passwordAlreadySetError;

  static VerifyCustomerAccountResultPasswordAlreadySetError
  _setPasswordAlreadySetError(
    VerifyCustomerAccountResultPasswordAlreadySetError root,
    PasswordAlreadySetError value,
  ) => root.copyWith(passwordAlreadySetError: value);
}

/// Typed lenses over [VerifyCustomerAccountResultPasswordValidationError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `VerifyCustomerAccountResultPasswordValidationError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class VerifyCustomerAccountResultPasswordValidationErrorLenses {
  const VerifyCustomerAccountResultPasswordValidationErrorLenses();

  ZorphyLens<
    VerifyCustomerAccountResultPasswordValidationError,
    PasswordValidationError
  >
  get passwordValidationError =>
      const ZorphyLens<
        VerifyCustomerAccountResultPasswordValidationError,
        PasswordValidationError
      >(
        path: VerifyCustomerAccountResultPasswordValidationError
            .passwordValidationErrorPointer,
        get: _getPasswordValidationError,
        set: _setPasswordValidationError,
      );

  static PasswordValidationError _getPasswordValidationError(
    VerifyCustomerAccountResultPasswordValidationError root,
  ) => root.passwordValidationError;

  static VerifyCustomerAccountResultPasswordValidationError
  _setPasswordValidationError(
    VerifyCustomerAccountResultPasswordValidationError root,
    PasswordValidationError value,
  ) => root.copyWith(passwordValidationError: value);
}

/// Typed lenses over [VerifyCustomerAccountResultVerificationTokenExpiredError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `VerifyCustomerAccountResultVerificationTokenExpiredError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class VerifyCustomerAccountResultVerificationTokenExpiredErrorLenses {
  const VerifyCustomerAccountResultVerificationTokenExpiredErrorLenses();

  ZorphyLens<
    VerifyCustomerAccountResultVerificationTokenExpiredError,
    VerificationTokenExpiredError
  >
  get verificationTokenExpiredError =>
      const ZorphyLens<
        VerifyCustomerAccountResultVerificationTokenExpiredError,
        VerificationTokenExpiredError
      >(
        path: VerifyCustomerAccountResultVerificationTokenExpiredError
            .verificationTokenExpiredErrorPointer,
        get: _getVerificationTokenExpiredError,
        set: _setVerificationTokenExpiredError,
      );

  static VerificationTokenExpiredError _getVerificationTokenExpiredError(
    VerifyCustomerAccountResultVerificationTokenExpiredError root,
  ) => root.verificationTokenExpiredError;

  static VerifyCustomerAccountResultVerificationTokenExpiredError
  _setVerificationTokenExpiredError(
    VerifyCustomerAccountResultVerificationTokenExpiredError root,
    VerificationTokenExpiredError value,
  ) => root.copyWith(verificationTokenExpiredError: value);
}

/// Typed lenses over [VerifyCustomerAccountResultVerificationTokenInvalidError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `VerifyCustomerAccountResultVerificationTokenInvalidError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class VerifyCustomerAccountResultVerificationTokenInvalidErrorLenses {
  const VerifyCustomerAccountResultVerificationTokenInvalidErrorLenses();

  ZorphyLens<
    VerifyCustomerAccountResultVerificationTokenInvalidError,
    VerificationTokenInvalidError
  >
  get verificationTokenInvalidError =>
      const ZorphyLens<
        VerifyCustomerAccountResultVerificationTokenInvalidError,
        VerificationTokenInvalidError
      >(
        path: VerifyCustomerAccountResultVerificationTokenInvalidError
            .verificationTokenInvalidErrorPointer,
        get: _getVerificationTokenInvalidError,
        set: _setVerificationTokenInvalidError,
      );

  static VerificationTokenInvalidError _getVerificationTokenInvalidError(
    VerifyCustomerAccountResultVerificationTokenInvalidError root,
  ) => root.verificationTokenInvalidError;

  static VerifyCustomerAccountResultVerificationTokenInvalidError
  _setVerificationTokenInvalidError(
    VerifyCustomerAccountResultVerificationTokenInvalidError root,
    VerificationTokenInvalidError value,
  ) => root.copyWith(verificationTokenInvalidError: value);
}

/// Typed field descriptors over [VerifyCustomerAccountResultCurrentUser] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `VerifyCustomerAccountResultCurrentUserFields.all`.
abstract final class VerifyCustomerAccountResultCurrentUserFields {
  static const ZorphyField<VerifyCustomerAccountResultCurrentUser, CurrentUser>
  currentUser =
      ZorphyField<VerifyCustomerAccountResultCurrentUser, CurrentUser>(
        name: 'currentUser',
        jsonKey: 'currentUser',
        pointer: VerifyCustomerAccountResultCurrentUser.currentUserPointer,
        get: _getCurrentUser,
        set: _setCurrentUser,
      );

  static final List<
    ZorphyField<VerifyCustomerAccountResultCurrentUser, Object?>
  >
  all = List.unmodifiable([currentUser.asObject]);

  static CurrentUser _getCurrentUser(
    VerifyCustomerAccountResultCurrentUser root,
  ) => root.currentUser;

  static VerifyCustomerAccountResultCurrentUser _setCurrentUser(
    VerifyCustomerAccountResultCurrentUser root,
    CurrentUser value,
  ) => root.copyWith(currentUser: value);
}

/// Typed field descriptors over [VerifyCustomerAccountResultMissingPasswordError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `VerifyCustomerAccountResultMissingPasswordErrorFields.all`.
abstract final class VerifyCustomerAccountResultMissingPasswordErrorFields {
  static const ZorphyField<
    VerifyCustomerAccountResultMissingPasswordError,
    MissingPasswordError
  >
  missingPasswordError =
      ZorphyField<
        VerifyCustomerAccountResultMissingPasswordError,
        MissingPasswordError
      >(
        name: 'missingPasswordError',
        jsonKey: 'missingPasswordError',
        pointer: VerifyCustomerAccountResultMissingPasswordError
            .missingPasswordErrorPointer,
        get: _getMissingPasswordError,
        set: _setMissingPasswordError,
      );

  static final List<
    ZorphyField<VerifyCustomerAccountResultMissingPasswordError, Object?>
  >
  all = List.unmodifiable([missingPasswordError.asObject]);

  static MissingPasswordError _getMissingPasswordError(
    VerifyCustomerAccountResultMissingPasswordError root,
  ) => root.missingPasswordError;

  static VerifyCustomerAccountResultMissingPasswordError
  _setMissingPasswordError(
    VerifyCustomerAccountResultMissingPasswordError root,
    MissingPasswordError value,
  ) => root.copyWith(missingPasswordError: value);
}

/// Typed field descriptors over [VerifyCustomerAccountResultNativeAuthStrategyError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `VerifyCustomerAccountResultNativeAuthStrategyErrorFields.all`.
abstract final class VerifyCustomerAccountResultNativeAuthStrategyErrorFields {
  static const ZorphyField<
    VerifyCustomerAccountResultNativeAuthStrategyError,
    NativeAuthStrategyError
  >
  nativeAuthStrategyError =
      ZorphyField<
        VerifyCustomerAccountResultNativeAuthStrategyError,
        NativeAuthStrategyError
      >(
        name: 'nativeAuthStrategyError',
        jsonKey: 'nativeAuthStrategyError',
        pointer: VerifyCustomerAccountResultNativeAuthStrategyError
            .nativeAuthStrategyErrorPointer,
        get: _getNativeAuthStrategyError,
        set: _setNativeAuthStrategyError,
      );

  static final List<
    ZorphyField<VerifyCustomerAccountResultNativeAuthStrategyError, Object?>
  >
  all = List.unmodifiable([nativeAuthStrategyError.asObject]);

  static NativeAuthStrategyError _getNativeAuthStrategyError(
    VerifyCustomerAccountResultNativeAuthStrategyError root,
  ) => root.nativeAuthStrategyError;

  static VerifyCustomerAccountResultNativeAuthStrategyError
  _setNativeAuthStrategyError(
    VerifyCustomerAccountResultNativeAuthStrategyError root,
    NativeAuthStrategyError value,
  ) => root.copyWith(nativeAuthStrategyError: value);
}

/// Typed field descriptors over [VerifyCustomerAccountResultPasswordAlreadySetError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `VerifyCustomerAccountResultPasswordAlreadySetErrorFields.all`.
abstract final class VerifyCustomerAccountResultPasswordAlreadySetErrorFields {
  static const ZorphyField<
    VerifyCustomerAccountResultPasswordAlreadySetError,
    PasswordAlreadySetError
  >
  passwordAlreadySetError =
      ZorphyField<
        VerifyCustomerAccountResultPasswordAlreadySetError,
        PasswordAlreadySetError
      >(
        name: 'passwordAlreadySetError',
        jsonKey: 'passwordAlreadySetError',
        pointer: VerifyCustomerAccountResultPasswordAlreadySetError
            .passwordAlreadySetErrorPointer,
        get: _getPasswordAlreadySetError,
        set: _setPasswordAlreadySetError,
      );

  static final List<
    ZorphyField<VerifyCustomerAccountResultPasswordAlreadySetError, Object?>
  >
  all = List.unmodifiable([passwordAlreadySetError.asObject]);

  static PasswordAlreadySetError _getPasswordAlreadySetError(
    VerifyCustomerAccountResultPasswordAlreadySetError root,
  ) => root.passwordAlreadySetError;

  static VerifyCustomerAccountResultPasswordAlreadySetError
  _setPasswordAlreadySetError(
    VerifyCustomerAccountResultPasswordAlreadySetError root,
    PasswordAlreadySetError value,
  ) => root.copyWith(passwordAlreadySetError: value);
}

/// Typed field descriptors over [VerifyCustomerAccountResultPasswordValidationError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `VerifyCustomerAccountResultPasswordValidationErrorFields.all`.
abstract final class VerifyCustomerAccountResultPasswordValidationErrorFields {
  static const ZorphyField<
    VerifyCustomerAccountResultPasswordValidationError,
    PasswordValidationError
  >
  passwordValidationError =
      ZorphyField<
        VerifyCustomerAccountResultPasswordValidationError,
        PasswordValidationError
      >(
        name: 'passwordValidationError',
        jsonKey: 'passwordValidationError',
        pointer: VerifyCustomerAccountResultPasswordValidationError
            .passwordValidationErrorPointer,
        get: _getPasswordValidationError,
        set: _setPasswordValidationError,
      );

  static final List<
    ZorphyField<VerifyCustomerAccountResultPasswordValidationError, Object?>
  >
  all = List.unmodifiable([passwordValidationError.asObject]);

  static PasswordValidationError _getPasswordValidationError(
    VerifyCustomerAccountResultPasswordValidationError root,
  ) => root.passwordValidationError;

  static VerifyCustomerAccountResultPasswordValidationError
  _setPasswordValidationError(
    VerifyCustomerAccountResultPasswordValidationError root,
    PasswordValidationError value,
  ) => root.copyWith(passwordValidationError: value);
}

/// Typed field descriptors over [VerifyCustomerAccountResultVerificationTokenExpiredError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `VerifyCustomerAccountResultVerificationTokenExpiredErrorFields.all`.
abstract final class VerifyCustomerAccountResultVerificationTokenExpiredErrorFields {
  static const ZorphyField<
    VerifyCustomerAccountResultVerificationTokenExpiredError,
    VerificationTokenExpiredError
  >
  verificationTokenExpiredError =
      ZorphyField<
        VerifyCustomerAccountResultVerificationTokenExpiredError,
        VerificationTokenExpiredError
      >(
        name: 'verificationTokenExpiredError',
        jsonKey: 'verificationTokenExpiredError',
        pointer: VerifyCustomerAccountResultVerificationTokenExpiredError
            .verificationTokenExpiredErrorPointer,
        get: _getVerificationTokenExpiredError,
        set: _setVerificationTokenExpiredError,
      );

  static final List<
    ZorphyField<
      VerifyCustomerAccountResultVerificationTokenExpiredError,
      Object?
    >
  >
  all = List.unmodifiable([verificationTokenExpiredError.asObject]);

  static VerificationTokenExpiredError _getVerificationTokenExpiredError(
    VerifyCustomerAccountResultVerificationTokenExpiredError root,
  ) => root.verificationTokenExpiredError;

  static VerifyCustomerAccountResultVerificationTokenExpiredError
  _setVerificationTokenExpiredError(
    VerifyCustomerAccountResultVerificationTokenExpiredError root,
    VerificationTokenExpiredError value,
  ) => root.copyWith(verificationTokenExpiredError: value);
}

/// Typed field descriptors over [VerifyCustomerAccountResultVerificationTokenInvalidError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `VerifyCustomerAccountResultVerificationTokenInvalidErrorFields.all`.
abstract final class VerifyCustomerAccountResultVerificationTokenInvalidErrorFields {
  static const ZorphyField<
    VerifyCustomerAccountResultVerificationTokenInvalidError,
    VerificationTokenInvalidError
  >
  verificationTokenInvalidError =
      ZorphyField<
        VerifyCustomerAccountResultVerificationTokenInvalidError,
        VerificationTokenInvalidError
      >(
        name: 'verificationTokenInvalidError',
        jsonKey: 'verificationTokenInvalidError',
        pointer: VerifyCustomerAccountResultVerificationTokenInvalidError
            .verificationTokenInvalidErrorPointer,
        get: _getVerificationTokenInvalidError,
        set: _setVerificationTokenInvalidError,
      );

  static final List<
    ZorphyField<
      VerifyCustomerAccountResultVerificationTokenInvalidError,
      Object?
    >
  >
  all = List.unmodifiable([verificationTokenInvalidError.asObject]);

  static VerificationTokenInvalidError _getVerificationTokenInvalidError(
    VerifyCustomerAccountResultVerificationTokenInvalidError root,
  ) => root.verificationTokenInvalidError;

  static VerifyCustomerAccountResultVerificationTokenInvalidError
  _setVerificationTokenInvalidError(
    VerifyCustomerAccountResultVerificationTokenInvalidError root,
    VerificationTokenInvalidError value,
  ) => root.copyWith(verificationTokenInvalidError: value);
}

/// The reflection-free value descriptor for [VerifyCustomerAccountResultCurrentUser] (arrrrny/zorphy#1167).
final class _VerifyCustomerAccountResultCurrentUserDescriptor
    implements ZorphyValueDescriptor<VerifyCustomerAccountResultCurrentUser> {
  const _VerifyCustomerAccountResultCurrentUserDescriptor._();

  static final List<
    ZorphyDescriptorField<VerifyCustomerAccountResultCurrentUser, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<VerifyCustomerAccountResultCurrentUser, Object?>(
      'currentUser',
      (entity) => entity.currentUser,
      (entity, value) => entity.copyWith(currentUser: value as CurrentUser),
    )),
  ];

  static final List<String> _descriptorPointers = [
    VerifyCustomerAccountResultCurrentUser.currentUserPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    VerifyCustomerAccountResultCurrentUser.currentUserPointer,
  ];

  String get typeName {
    return 'VerifyCustomerAccountResultCurrentUser';
  }

  List<ZorphyDescriptorField<VerifyCustomerAccountResultCurrentUser, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<VerifyCustomerAccountResultCurrentUser, Object?>(
        'currentUser',
        (entity) => entity.currentUser,
        (entity, value) => entity.copyWith(currentUser: value as CurrentUser),
      ),
    ];
  }

  Map<String, Object?> toWire(VerifyCustomerAccountResultCurrentUser entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<VerifyCustomerAccountResultCurrentUser> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return VerifyCustomerAccountResultCurrentUser.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<VerifyCustomerAccountResultCurrentUser, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<VerifyCustomerAccountResultCurrentUser, Object?>?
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

/// The reflection-free value descriptor for [VerifyCustomerAccountResultMissingPasswordError] (arrrrny/zorphy#1167).
final class _VerifyCustomerAccountResultMissingPasswordErrorDescriptor
    implements
        ZorphyValueDescriptor<VerifyCustomerAccountResultMissingPasswordError> {
  const _VerifyCustomerAccountResultMissingPasswordErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<
      VerifyCustomerAccountResultMissingPasswordError,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      VerifyCustomerAccountResultMissingPasswordError,
      Object?
    >(
      'missingPasswordError',
      (entity) => entity.missingPasswordError,
      (entity, value) =>
          entity.copyWith(missingPasswordError: value as MissingPasswordError),
    )),
  ];

  static final List<String> _descriptorPointers = [
    VerifyCustomerAccountResultMissingPasswordError.missingPasswordErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    VerifyCustomerAccountResultMissingPasswordError.missingPasswordErrorPointer,
  ];

  String get typeName {
    return 'VerifyCustomerAccountResultMissingPasswordError';
  }

  List<
    ZorphyDescriptorField<
      VerifyCustomerAccountResultMissingPasswordError,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        VerifyCustomerAccountResultMissingPasswordError,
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
    VerifyCustomerAccountResultMissingPasswordError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<VerifyCustomerAccountResultMissingPasswordError>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return VerifyCustomerAccountResultMissingPasswordError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    VerifyCustomerAccountResultMissingPasswordError,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    VerifyCustomerAccountResultMissingPasswordError,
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

/// The reflection-free value descriptor for [VerifyCustomerAccountResultNativeAuthStrategyError] (arrrrny/zorphy#1167).
final class _VerifyCustomerAccountResultNativeAuthStrategyErrorDescriptor
    implements
        ZorphyValueDescriptor<
          VerifyCustomerAccountResultNativeAuthStrategyError
        > {
  const _VerifyCustomerAccountResultNativeAuthStrategyErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<
      VerifyCustomerAccountResultNativeAuthStrategyError,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      VerifyCustomerAccountResultNativeAuthStrategyError,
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
    VerifyCustomerAccountResultNativeAuthStrategyError
        .nativeAuthStrategyErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    VerifyCustomerAccountResultNativeAuthStrategyError
        .nativeAuthStrategyErrorPointer,
  ];

  String get typeName {
    return 'VerifyCustomerAccountResultNativeAuthStrategyError';
  }

  List<
    ZorphyDescriptorField<
      VerifyCustomerAccountResultNativeAuthStrategyError,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        VerifyCustomerAccountResultNativeAuthStrategyError,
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
    VerifyCustomerAccountResultNativeAuthStrategyError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<VerifyCustomerAccountResultNativeAuthStrategyError>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return VerifyCustomerAccountResultNativeAuthStrategyError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    VerifyCustomerAccountResultNativeAuthStrategyError,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    VerifyCustomerAccountResultNativeAuthStrategyError,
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

/// The reflection-free value descriptor for [VerifyCustomerAccountResultPasswordAlreadySetError] (arrrrny/zorphy#1167).
final class _VerifyCustomerAccountResultPasswordAlreadySetErrorDescriptor
    implements
        ZorphyValueDescriptor<
          VerifyCustomerAccountResultPasswordAlreadySetError
        > {
  const _VerifyCustomerAccountResultPasswordAlreadySetErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<
      VerifyCustomerAccountResultPasswordAlreadySetError,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      VerifyCustomerAccountResultPasswordAlreadySetError,
      Object?
    >(
      'passwordAlreadySetError',
      (entity) => entity.passwordAlreadySetError,
      (entity, value) => entity.copyWith(
        passwordAlreadySetError: value as PasswordAlreadySetError,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    VerifyCustomerAccountResultPasswordAlreadySetError
        .passwordAlreadySetErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    VerifyCustomerAccountResultPasswordAlreadySetError
        .passwordAlreadySetErrorPointer,
  ];

  String get typeName {
    return 'VerifyCustomerAccountResultPasswordAlreadySetError';
  }

  List<
    ZorphyDescriptorField<
      VerifyCustomerAccountResultPasswordAlreadySetError,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        VerifyCustomerAccountResultPasswordAlreadySetError,
        Object?
      >(
        'passwordAlreadySetError',
        (entity) => entity.passwordAlreadySetError,
        (entity, value) => entity.copyWith(
          passwordAlreadySetError: value as PasswordAlreadySetError,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    VerifyCustomerAccountResultPasswordAlreadySetError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<VerifyCustomerAccountResultPasswordAlreadySetError>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return VerifyCustomerAccountResultPasswordAlreadySetError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    VerifyCustomerAccountResultPasswordAlreadySetError,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    VerifyCustomerAccountResultPasswordAlreadySetError,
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

/// The reflection-free value descriptor for [VerifyCustomerAccountResultPasswordValidationError] (arrrrny/zorphy#1167).
final class _VerifyCustomerAccountResultPasswordValidationErrorDescriptor
    implements
        ZorphyValueDescriptor<
          VerifyCustomerAccountResultPasswordValidationError
        > {
  const _VerifyCustomerAccountResultPasswordValidationErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<
      VerifyCustomerAccountResultPasswordValidationError,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      VerifyCustomerAccountResultPasswordValidationError,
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
    VerifyCustomerAccountResultPasswordValidationError
        .passwordValidationErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    VerifyCustomerAccountResultPasswordValidationError
        .passwordValidationErrorPointer,
  ];

  String get typeName {
    return 'VerifyCustomerAccountResultPasswordValidationError';
  }

  List<
    ZorphyDescriptorField<
      VerifyCustomerAccountResultPasswordValidationError,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        VerifyCustomerAccountResultPasswordValidationError,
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
    VerifyCustomerAccountResultPasswordValidationError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<VerifyCustomerAccountResultPasswordValidationError>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return VerifyCustomerAccountResultPasswordValidationError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    VerifyCustomerAccountResultPasswordValidationError,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    VerifyCustomerAccountResultPasswordValidationError,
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

/// The reflection-free value descriptor for [VerifyCustomerAccountResultVerificationTokenExpiredError] (arrrrny/zorphy#1167).
final class _VerifyCustomerAccountResultVerificationTokenExpiredErrorDescriptor
    implements
        ZorphyValueDescriptor<
          VerifyCustomerAccountResultVerificationTokenExpiredError
        > {
  const _VerifyCustomerAccountResultVerificationTokenExpiredErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<
      VerifyCustomerAccountResultVerificationTokenExpiredError,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      VerifyCustomerAccountResultVerificationTokenExpiredError,
      Object?
    >(
      'verificationTokenExpiredError',
      (entity) => entity.verificationTokenExpiredError,
      (entity, value) => entity.copyWith(
        verificationTokenExpiredError: value as VerificationTokenExpiredError,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    VerifyCustomerAccountResultVerificationTokenExpiredError
        .verificationTokenExpiredErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    VerifyCustomerAccountResultVerificationTokenExpiredError
        .verificationTokenExpiredErrorPointer,
  ];

  String get typeName {
    return 'VerifyCustomerAccountResultVerificationTokenExpiredError';
  }

  List<
    ZorphyDescriptorField<
      VerifyCustomerAccountResultVerificationTokenExpiredError,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        VerifyCustomerAccountResultVerificationTokenExpiredError,
        Object?
      >(
        'verificationTokenExpiredError',
        (entity) => entity.verificationTokenExpiredError,
        (entity, value) => entity.copyWith(
          verificationTokenExpiredError: value as VerificationTokenExpiredError,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    VerifyCustomerAccountResultVerificationTokenExpiredError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<VerifyCustomerAccountResultVerificationTokenExpiredError>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return VerifyCustomerAccountResultVerificationTokenExpiredError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    VerifyCustomerAccountResultVerificationTokenExpiredError,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    VerifyCustomerAccountResultVerificationTokenExpiredError,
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

/// The reflection-free value descriptor for [VerifyCustomerAccountResultVerificationTokenInvalidError] (arrrrny/zorphy#1167).
final class _VerifyCustomerAccountResultVerificationTokenInvalidErrorDescriptor
    implements
        ZorphyValueDescriptor<
          VerifyCustomerAccountResultVerificationTokenInvalidError
        > {
  const _VerifyCustomerAccountResultVerificationTokenInvalidErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<
      VerifyCustomerAccountResultVerificationTokenInvalidError,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      VerifyCustomerAccountResultVerificationTokenInvalidError,
      Object?
    >(
      'verificationTokenInvalidError',
      (entity) => entity.verificationTokenInvalidError,
      (entity, value) => entity.copyWith(
        verificationTokenInvalidError: value as VerificationTokenInvalidError,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    VerifyCustomerAccountResultVerificationTokenInvalidError
        .verificationTokenInvalidErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    VerifyCustomerAccountResultVerificationTokenInvalidError
        .verificationTokenInvalidErrorPointer,
  ];

  String get typeName {
    return 'VerifyCustomerAccountResultVerificationTokenInvalidError';
  }

  List<
    ZorphyDescriptorField<
      VerifyCustomerAccountResultVerificationTokenInvalidError,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        VerifyCustomerAccountResultVerificationTokenInvalidError,
        Object?
      >(
        'verificationTokenInvalidError',
        (entity) => entity.verificationTokenInvalidError,
        (entity, value) => entity.copyWith(
          verificationTokenInvalidError: value as VerificationTokenInvalidError,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    VerifyCustomerAccountResultVerificationTokenInvalidError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<VerifyCustomerAccountResultVerificationTokenInvalidError>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return VerifyCustomerAccountResultVerificationTokenInvalidError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    VerifyCustomerAccountResultVerificationTokenInvalidError,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    VerifyCustomerAccountResultVerificationTokenInvalidError,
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

/// The reflection-free value descriptor for [VerifyCustomerAccountResult] (arrrrny/zorphy#1167).
final class _VerifyCustomerAccountResultDescriptor
    implements ZorphyValueDescriptor<VerifyCustomerAccountResult> {
  const _VerifyCustomerAccountResultDescriptor._();

  static final List<ZorphyDescriptorField<VerifyCustomerAccountResult, Object?>>
  _descriptorAllFields = [];

  static final List<String> _descriptorPointers = [];

  static final List<String> _descriptorWirePointers = [];

  String get typeName {
    return 'VerifyCustomerAccountResult';
  }

  List<ZorphyDescriptorField<VerifyCustomerAccountResult, Object?>> get fields {
    return [];
  }

  Map<String, Object?> toWire(VerifyCustomerAccountResult entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<VerifyCustomerAccountResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return VerifyCustomerAccountResult.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<VerifyCustomerAccountResult, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<VerifyCustomerAccountResult, Object?>?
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

extension VerifyCustomerAccountResultWhenE on VerifyCustomerAccountResult {
  T when<T>({
    required T Function(VerifyCustomerAccountResultCurrentUser)
    verifyCustomerAccountResultCurrentUser,
    required T Function(VerifyCustomerAccountResultMissingPasswordError)
    verifyCustomerAccountResultMissingPasswordError,
    required T Function(VerifyCustomerAccountResultNativeAuthStrategyError)
    verifyCustomerAccountResultNativeAuthStrategyError,
    required T Function(VerifyCustomerAccountResultPasswordAlreadySetError)
    verifyCustomerAccountResultPasswordAlreadySetError,
    required T Function(VerifyCustomerAccountResultPasswordValidationError)
    verifyCustomerAccountResultPasswordValidationError,
    required T Function(
      VerifyCustomerAccountResultVerificationTokenExpiredError,
    )
    verifyCustomerAccountResultVerificationTokenExpiredError,
    required T Function(
      VerifyCustomerAccountResultVerificationTokenInvalidError,
    )
    verifyCustomerAccountResultVerificationTokenInvalidError,
  }) {
    return switch (this) {
      VerifyCustomerAccountResultCurrentUser value =>
        verifyCustomerAccountResultCurrentUser(value),
      VerifyCustomerAccountResultMissingPasswordError value =>
        verifyCustomerAccountResultMissingPasswordError(value),
      VerifyCustomerAccountResultNativeAuthStrategyError value =>
        verifyCustomerAccountResultNativeAuthStrategyError(value),
      VerifyCustomerAccountResultPasswordAlreadySetError value =>
        verifyCustomerAccountResultPasswordAlreadySetError(value),
      VerifyCustomerAccountResultPasswordValidationError value =>
        verifyCustomerAccountResultPasswordValidationError(value),
      VerifyCustomerAccountResultVerificationTokenExpiredError value =>
        verifyCustomerAccountResultVerificationTokenExpiredError(value),
      VerifyCustomerAccountResultVerificationTokenInvalidError value =>
        verifyCustomerAccountResultVerificationTokenInvalidError(value),
    };
  }

  T maybeWhen<T>({
    T Function(VerifyCustomerAccountResultCurrentUser)?
    verifyCustomerAccountResultCurrentUser,
    T Function(VerifyCustomerAccountResultMissingPasswordError)?
    verifyCustomerAccountResultMissingPasswordError,
    T Function(VerifyCustomerAccountResultNativeAuthStrategyError)?
    verifyCustomerAccountResultNativeAuthStrategyError,
    T Function(VerifyCustomerAccountResultPasswordAlreadySetError)?
    verifyCustomerAccountResultPasswordAlreadySetError,
    T Function(VerifyCustomerAccountResultPasswordValidationError)?
    verifyCustomerAccountResultPasswordValidationError,
    T Function(VerifyCustomerAccountResultVerificationTokenExpiredError)?
    verifyCustomerAccountResultVerificationTokenExpiredError,
    T Function(VerifyCustomerAccountResultVerificationTokenInvalidError)?
    verifyCustomerAccountResultVerificationTokenInvalidError,
    required T Function() orElse,
  }) {
    final self = this;
    if (self is VerifyCustomerAccountResultCurrentUser) {
      final callback = verifyCustomerAccountResultCurrentUser;
      return callback == null ? orElse() : callback(self);
    }
    if (self is VerifyCustomerAccountResultMissingPasswordError) {
      final callback = verifyCustomerAccountResultMissingPasswordError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is VerifyCustomerAccountResultNativeAuthStrategyError) {
      final callback = verifyCustomerAccountResultNativeAuthStrategyError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is VerifyCustomerAccountResultPasswordAlreadySetError) {
      final callback = verifyCustomerAccountResultPasswordAlreadySetError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is VerifyCustomerAccountResultPasswordValidationError) {
      final callback = verifyCustomerAccountResultPasswordValidationError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is VerifyCustomerAccountResultVerificationTokenExpiredError) {
      final callback = verifyCustomerAccountResultVerificationTokenExpiredError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is VerifyCustomerAccountResultVerificationTokenInvalidError) {
      final callback = verifyCustomerAccountResultVerificationTokenInvalidError;
      return callback == null ? orElse() : callback(self);
    }
    return orElse();
  }
}

extension VerifyCustomerAccountResultCurrentUserMorphing
    on VerifyCustomerAccountResultCurrentUser {
  VerifyCustomerAccountResultMissingPasswordError
  changeToVerifyCustomerAccountResultMissingPasswordError({
    required MissingPasswordError missingPasswordError,
  }) {
    return VerifyCustomerAccountResultMissingPasswordError.fromTrusted(
      missingPasswordError: missingPasswordError,
    );
  }

  VerifyCustomerAccountResultNativeAuthStrategyError
  changeToVerifyCustomerAccountResultNativeAuthStrategyError({
    required NativeAuthStrategyError nativeAuthStrategyError,
  }) {
    return VerifyCustomerAccountResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: nativeAuthStrategyError,
    );
  }

  VerifyCustomerAccountResultPasswordAlreadySetError
  changeToVerifyCustomerAccountResultPasswordAlreadySetError({
    required PasswordAlreadySetError passwordAlreadySetError,
  }) {
    return VerifyCustomerAccountResultPasswordAlreadySetError.fromTrusted(
      passwordAlreadySetError: passwordAlreadySetError,
    );
  }

  VerifyCustomerAccountResultPasswordValidationError
  changeToVerifyCustomerAccountResultPasswordValidationError({
    required PasswordValidationError passwordValidationError,
  }) {
    return VerifyCustomerAccountResultPasswordValidationError.fromTrusted(
      passwordValidationError: passwordValidationError,
    );
  }

  VerifyCustomerAccountResultVerificationTokenExpiredError
  changeToVerifyCustomerAccountResultVerificationTokenExpiredError({
    required VerificationTokenExpiredError verificationTokenExpiredError,
  }) {
    return VerifyCustomerAccountResultVerificationTokenExpiredError.fromTrusted(
      verificationTokenExpiredError: verificationTokenExpiredError,
    );
  }

  VerifyCustomerAccountResultVerificationTokenInvalidError
  changeToVerifyCustomerAccountResultVerificationTokenInvalidError({
    required VerificationTokenInvalidError verificationTokenInvalidError,
  }) {
    return VerifyCustomerAccountResultVerificationTokenInvalidError.fromTrusted(
      verificationTokenInvalidError: verificationTokenInvalidError,
    );
  }
}

extension VerifyCustomerAccountResultMissingPasswordErrorMorphing
    on VerifyCustomerAccountResultMissingPasswordError {
  VerifyCustomerAccountResultCurrentUser
  changeToVerifyCustomerAccountResultCurrentUser({
    required CurrentUser currentUser,
  }) {
    return VerifyCustomerAccountResultCurrentUser.fromTrusted(
      currentUser: currentUser,
    );
  }

  VerifyCustomerAccountResultNativeAuthStrategyError
  changeToVerifyCustomerAccountResultNativeAuthStrategyError({
    required NativeAuthStrategyError nativeAuthStrategyError,
  }) {
    return VerifyCustomerAccountResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: nativeAuthStrategyError,
    );
  }

  VerifyCustomerAccountResultPasswordAlreadySetError
  changeToVerifyCustomerAccountResultPasswordAlreadySetError({
    required PasswordAlreadySetError passwordAlreadySetError,
  }) {
    return VerifyCustomerAccountResultPasswordAlreadySetError.fromTrusted(
      passwordAlreadySetError: passwordAlreadySetError,
    );
  }

  VerifyCustomerAccountResultPasswordValidationError
  changeToVerifyCustomerAccountResultPasswordValidationError({
    required PasswordValidationError passwordValidationError,
  }) {
    return VerifyCustomerAccountResultPasswordValidationError.fromTrusted(
      passwordValidationError: passwordValidationError,
    );
  }

  VerifyCustomerAccountResultVerificationTokenExpiredError
  changeToVerifyCustomerAccountResultVerificationTokenExpiredError({
    required VerificationTokenExpiredError verificationTokenExpiredError,
  }) {
    return VerifyCustomerAccountResultVerificationTokenExpiredError.fromTrusted(
      verificationTokenExpiredError: verificationTokenExpiredError,
    );
  }

  VerifyCustomerAccountResultVerificationTokenInvalidError
  changeToVerifyCustomerAccountResultVerificationTokenInvalidError({
    required VerificationTokenInvalidError verificationTokenInvalidError,
  }) {
    return VerifyCustomerAccountResultVerificationTokenInvalidError.fromTrusted(
      verificationTokenInvalidError: verificationTokenInvalidError,
    );
  }
}

extension VerifyCustomerAccountResultNativeAuthStrategyErrorMorphing
    on VerifyCustomerAccountResultNativeAuthStrategyError {
  VerifyCustomerAccountResultCurrentUser
  changeToVerifyCustomerAccountResultCurrentUser({
    required CurrentUser currentUser,
  }) {
    return VerifyCustomerAccountResultCurrentUser.fromTrusted(
      currentUser: currentUser,
    );
  }

  VerifyCustomerAccountResultMissingPasswordError
  changeToVerifyCustomerAccountResultMissingPasswordError({
    required MissingPasswordError missingPasswordError,
  }) {
    return VerifyCustomerAccountResultMissingPasswordError.fromTrusted(
      missingPasswordError: missingPasswordError,
    );
  }

  VerifyCustomerAccountResultPasswordAlreadySetError
  changeToVerifyCustomerAccountResultPasswordAlreadySetError({
    required PasswordAlreadySetError passwordAlreadySetError,
  }) {
    return VerifyCustomerAccountResultPasswordAlreadySetError.fromTrusted(
      passwordAlreadySetError: passwordAlreadySetError,
    );
  }

  VerifyCustomerAccountResultPasswordValidationError
  changeToVerifyCustomerAccountResultPasswordValidationError({
    required PasswordValidationError passwordValidationError,
  }) {
    return VerifyCustomerAccountResultPasswordValidationError.fromTrusted(
      passwordValidationError: passwordValidationError,
    );
  }

  VerifyCustomerAccountResultVerificationTokenExpiredError
  changeToVerifyCustomerAccountResultVerificationTokenExpiredError({
    required VerificationTokenExpiredError verificationTokenExpiredError,
  }) {
    return VerifyCustomerAccountResultVerificationTokenExpiredError.fromTrusted(
      verificationTokenExpiredError: verificationTokenExpiredError,
    );
  }

  VerifyCustomerAccountResultVerificationTokenInvalidError
  changeToVerifyCustomerAccountResultVerificationTokenInvalidError({
    required VerificationTokenInvalidError verificationTokenInvalidError,
  }) {
    return VerifyCustomerAccountResultVerificationTokenInvalidError.fromTrusted(
      verificationTokenInvalidError: verificationTokenInvalidError,
    );
  }
}

extension VerifyCustomerAccountResultPasswordAlreadySetErrorMorphing
    on VerifyCustomerAccountResultPasswordAlreadySetError {
  VerifyCustomerAccountResultCurrentUser
  changeToVerifyCustomerAccountResultCurrentUser({
    required CurrentUser currentUser,
  }) {
    return VerifyCustomerAccountResultCurrentUser.fromTrusted(
      currentUser: currentUser,
    );
  }

  VerifyCustomerAccountResultMissingPasswordError
  changeToVerifyCustomerAccountResultMissingPasswordError({
    required MissingPasswordError missingPasswordError,
  }) {
    return VerifyCustomerAccountResultMissingPasswordError.fromTrusted(
      missingPasswordError: missingPasswordError,
    );
  }

  VerifyCustomerAccountResultNativeAuthStrategyError
  changeToVerifyCustomerAccountResultNativeAuthStrategyError({
    required NativeAuthStrategyError nativeAuthStrategyError,
  }) {
    return VerifyCustomerAccountResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: nativeAuthStrategyError,
    );
  }

  VerifyCustomerAccountResultPasswordValidationError
  changeToVerifyCustomerAccountResultPasswordValidationError({
    required PasswordValidationError passwordValidationError,
  }) {
    return VerifyCustomerAccountResultPasswordValidationError.fromTrusted(
      passwordValidationError: passwordValidationError,
    );
  }

  VerifyCustomerAccountResultVerificationTokenExpiredError
  changeToVerifyCustomerAccountResultVerificationTokenExpiredError({
    required VerificationTokenExpiredError verificationTokenExpiredError,
  }) {
    return VerifyCustomerAccountResultVerificationTokenExpiredError.fromTrusted(
      verificationTokenExpiredError: verificationTokenExpiredError,
    );
  }

  VerifyCustomerAccountResultVerificationTokenInvalidError
  changeToVerifyCustomerAccountResultVerificationTokenInvalidError({
    required VerificationTokenInvalidError verificationTokenInvalidError,
  }) {
    return VerifyCustomerAccountResultVerificationTokenInvalidError.fromTrusted(
      verificationTokenInvalidError: verificationTokenInvalidError,
    );
  }
}

extension VerifyCustomerAccountResultPasswordValidationErrorMorphing
    on VerifyCustomerAccountResultPasswordValidationError {
  VerifyCustomerAccountResultCurrentUser
  changeToVerifyCustomerAccountResultCurrentUser({
    required CurrentUser currentUser,
  }) {
    return VerifyCustomerAccountResultCurrentUser.fromTrusted(
      currentUser: currentUser,
    );
  }

  VerifyCustomerAccountResultMissingPasswordError
  changeToVerifyCustomerAccountResultMissingPasswordError({
    required MissingPasswordError missingPasswordError,
  }) {
    return VerifyCustomerAccountResultMissingPasswordError.fromTrusted(
      missingPasswordError: missingPasswordError,
    );
  }

  VerifyCustomerAccountResultNativeAuthStrategyError
  changeToVerifyCustomerAccountResultNativeAuthStrategyError({
    required NativeAuthStrategyError nativeAuthStrategyError,
  }) {
    return VerifyCustomerAccountResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: nativeAuthStrategyError,
    );
  }

  VerifyCustomerAccountResultPasswordAlreadySetError
  changeToVerifyCustomerAccountResultPasswordAlreadySetError({
    required PasswordAlreadySetError passwordAlreadySetError,
  }) {
    return VerifyCustomerAccountResultPasswordAlreadySetError.fromTrusted(
      passwordAlreadySetError: passwordAlreadySetError,
    );
  }

  VerifyCustomerAccountResultVerificationTokenExpiredError
  changeToVerifyCustomerAccountResultVerificationTokenExpiredError({
    required VerificationTokenExpiredError verificationTokenExpiredError,
  }) {
    return VerifyCustomerAccountResultVerificationTokenExpiredError.fromTrusted(
      verificationTokenExpiredError: verificationTokenExpiredError,
    );
  }

  VerifyCustomerAccountResultVerificationTokenInvalidError
  changeToVerifyCustomerAccountResultVerificationTokenInvalidError({
    required VerificationTokenInvalidError verificationTokenInvalidError,
  }) {
    return VerifyCustomerAccountResultVerificationTokenInvalidError.fromTrusted(
      verificationTokenInvalidError: verificationTokenInvalidError,
    );
  }
}

extension VerifyCustomerAccountResultVerificationTokenExpiredErrorMorphing
    on VerifyCustomerAccountResultVerificationTokenExpiredError {
  VerifyCustomerAccountResultCurrentUser
  changeToVerifyCustomerAccountResultCurrentUser({
    required CurrentUser currentUser,
  }) {
    return VerifyCustomerAccountResultCurrentUser.fromTrusted(
      currentUser: currentUser,
    );
  }

  VerifyCustomerAccountResultMissingPasswordError
  changeToVerifyCustomerAccountResultMissingPasswordError({
    required MissingPasswordError missingPasswordError,
  }) {
    return VerifyCustomerAccountResultMissingPasswordError.fromTrusted(
      missingPasswordError: missingPasswordError,
    );
  }

  VerifyCustomerAccountResultNativeAuthStrategyError
  changeToVerifyCustomerAccountResultNativeAuthStrategyError({
    required NativeAuthStrategyError nativeAuthStrategyError,
  }) {
    return VerifyCustomerAccountResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: nativeAuthStrategyError,
    );
  }

  VerifyCustomerAccountResultPasswordAlreadySetError
  changeToVerifyCustomerAccountResultPasswordAlreadySetError({
    required PasswordAlreadySetError passwordAlreadySetError,
  }) {
    return VerifyCustomerAccountResultPasswordAlreadySetError.fromTrusted(
      passwordAlreadySetError: passwordAlreadySetError,
    );
  }

  VerifyCustomerAccountResultPasswordValidationError
  changeToVerifyCustomerAccountResultPasswordValidationError({
    required PasswordValidationError passwordValidationError,
  }) {
    return VerifyCustomerAccountResultPasswordValidationError.fromTrusted(
      passwordValidationError: passwordValidationError,
    );
  }

  VerifyCustomerAccountResultVerificationTokenInvalidError
  changeToVerifyCustomerAccountResultVerificationTokenInvalidError({
    required VerificationTokenInvalidError verificationTokenInvalidError,
  }) {
    return VerifyCustomerAccountResultVerificationTokenInvalidError.fromTrusted(
      verificationTokenInvalidError: verificationTokenInvalidError,
    );
  }
}

extension VerifyCustomerAccountResultVerificationTokenInvalidErrorMorphing
    on VerifyCustomerAccountResultVerificationTokenInvalidError {
  VerifyCustomerAccountResultCurrentUser
  changeToVerifyCustomerAccountResultCurrentUser({
    required CurrentUser currentUser,
  }) {
    return VerifyCustomerAccountResultCurrentUser.fromTrusted(
      currentUser: currentUser,
    );
  }

  VerifyCustomerAccountResultMissingPasswordError
  changeToVerifyCustomerAccountResultMissingPasswordError({
    required MissingPasswordError missingPasswordError,
  }) {
    return VerifyCustomerAccountResultMissingPasswordError.fromTrusted(
      missingPasswordError: missingPasswordError,
    );
  }

  VerifyCustomerAccountResultNativeAuthStrategyError
  changeToVerifyCustomerAccountResultNativeAuthStrategyError({
    required NativeAuthStrategyError nativeAuthStrategyError,
  }) {
    return VerifyCustomerAccountResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: nativeAuthStrategyError,
    );
  }

  VerifyCustomerAccountResultPasswordAlreadySetError
  changeToVerifyCustomerAccountResultPasswordAlreadySetError({
    required PasswordAlreadySetError passwordAlreadySetError,
  }) {
    return VerifyCustomerAccountResultPasswordAlreadySetError.fromTrusted(
      passwordAlreadySetError: passwordAlreadySetError,
    );
  }

  VerifyCustomerAccountResultPasswordValidationError
  changeToVerifyCustomerAccountResultPasswordValidationError({
    required PasswordValidationError passwordValidationError,
  }) {
    return VerifyCustomerAccountResultPasswordValidationError.fromTrusted(
      passwordValidationError: passwordValidationError,
    );
  }

  VerifyCustomerAccountResultVerificationTokenExpiredError
  changeToVerifyCustomerAccountResultVerificationTokenExpiredError({
    required VerificationTokenExpiredError verificationTokenExpiredError,
  }) {
    return VerifyCustomerAccountResultVerificationTokenExpiredError.fromTrusted(
      verificationTokenExpiredError: verificationTokenExpiredError,
    );
  }
}

final class VerifyCustomerAccountResultWireCodecs {
  VerifyCustomerAccountResultWireCodecs._();

  static final ZorphyWireCodecTable<VerifyCustomerAccountResult>
  table = ZorphyWireCodecTable<VerifyCustomerAccountResult>(<
    ZorphyWireCodecEntry<VerifyCustomerAccountResult>
  >[
    ZorphyWireCodecEntry<VerifyCustomerAccountResult>(
      typeName: 'verify_customer_account_result_current_user',
      matches: (Object? value) =>
          value is VerifyCustomerAccountResultCurrentUser,
      encode: (VerifyCustomerAccountResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          VerifyCustomerAccountResultCurrentUser.fromWire(wire).valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              VerifyCustomerAccountResultCurrentUser.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<VerifyCustomerAccountResult>(
      typeName: 'verify_customer_account_result_missing_password_error',
      matches: (Object? value) =>
          value is VerifyCustomerAccountResultMissingPasswordError,
      encode: (VerifyCustomerAccountResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          VerifyCustomerAccountResultMissingPasswordError.fromWire(wire)
              .valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              VerifyCustomerAccountResultMissingPasswordError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<VerifyCustomerAccountResult>(
      typeName: 'verify_customer_account_result_native_auth_strategy_error',
      matches: (Object? value) =>
          value is VerifyCustomerAccountResultNativeAuthStrategyError,
      encode: (VerifyCustomerAccountResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          VerifyCustomerAccountResultNativeAuthStrategyError.fromWire(wire)
              .valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              VerifyCustomerAccountResultNativeAuthStrategyError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<VerifyCustomerAccountResult>(
      typeName: 'verify_customer_account_result_password_already_set_error',
      matches: (Object? value) =>
          value is VerifyCustomerAccountResultPasswordAlreadySetError,
      encode: (VerifyCustomerAccountResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          VerifyCustomerAccountResultPasswordAlreadySetError.fromWire(wire)
              .valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              VerifyCustomerAccountResultPasswordAlreadySetError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<VerifyCustomerAccountResult>(
      typeName: 'verify_customer_account_result_password_validation_error',
      matches: (Object? value) =>
          value is VerifyCustomerAccountResultPasswordValidationError,
      encode: (VerifyCustomerAccountResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          VerifyCustomerAccountResultPasswordValidationError.fromWire(wire)
              .valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              VerifyCustomerAccountResultPasswordValidationError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<VerifyCustomerAccountResult>(
      typeName:
          'verify_customer_account_result_verification_token_expired_error',
      matches: (Object? value) =>
          value is VerifyCustomerAccountResultVerificationTokenExpiredError,
      encode: (VerifyCustomerAccountResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          VerifyCustomerAccountResultVerificationTokenExpiredError.fromWire(
            wire,
          ).valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              VerifyCustomerAccountResultVerificationTokenExpiredError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<VerifyCustomerAccountResult>(
      typeName:
          'verify_customer_account_result_verification_token_invalid_error',
      matches: (Object? value) =>
          value is VerifyCustomerAccountResultVerificationTokenInvalidError,
      encode: (VerifyCustomerAccountResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          VerifyCustomerAccountResultVerificationTokenInvalidError.fromWire(
            wire,
          ).valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              VerifyCustomerAccountResultVerificationTokenInvalidError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
  ]);
}
