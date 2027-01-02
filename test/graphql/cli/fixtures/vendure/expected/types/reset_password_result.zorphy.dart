// dart format width=80
part of 'reset_password_result.dart';

// ignore_for_file: type=lint
sealed class ResetPasswordResult
    implements
        ZorphyUnionBase,
        ZorphyBoundedWireEncodable,
        ResetPasswordResultGraphqlWire {
  const ResetPasswordResult();

  static const ZorphyValueDescriptor<ResetPasswordResult> descriptor =
      _ResetPasswordResultDescriptor._();

  static const String currentUserPointer = '/currentUser';

  static const String nativeAuthStrategyErrorPointer =
      '/nativeAuthStrategyError';

  static const String notVerifiedErrorPointer = '/notVerifiedError';

  static const String passwordResetTokenExpiredErrorPointer =
      '/passwordResetTokenExpiredError';

  static const String passwordResetTokenInvalidErrorPointer =
      '/passwordResetTokenInvalidError';

  static const String passwordValidationErrorPointer =
      '/passwordValidationError';

  static ZorphyBoundaryResult<ResetPasswordResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final Object? tag = raw['kind'];
    if (tag is String) {
      switch (tag) {
        case 'reset_password_result_current_user':
          return ResetPasswordResultCurrentUser.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ResetPasswordResult>>(
            (value) => BoundaryOk<ResetPasswordResult>(value),
            (error) => BoundaryErr<ResetPasswordResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'reset_password_result_native_auth_strategy_error':
          return ResetPasswordResultNativeAuthStrategyError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ResetPasswordResult>>(
            (value) => BoundaryOk<ResetPasswordResult>(value),
            (error) => BoundaryErr<ResetPasswordResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'reset_password_result_not_verified_error':
          return ResetPasswordResultNotVerifiedError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ResetPasswordResult>>(
            (value) => BoundaryOk<ResetPasswordResult>(value),
            (error) => BoundaryErr<ResetPasswordResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'reset_password_result_password_reset_token_expired_error':
          return ResetPasswordResultPasswordResetTokenExpiredError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ResetPasswordResult>>(
            (value) => BoundaryOk<ResetPasswordResult>(value),
            (error) => BoundaryErr<ResetPasswordResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'reset_password_result_password_reset_token_invalid_error':
          return ResetPasswordResultPasswordResetTokenInvalidError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ResetPasswordResult>>(
            (value) => BoundaryOk<ResetPasswordResult>(value),
            (error) => BoundaryErr<ResetPasswordResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'reset_password_result_password_validation_error':
          return ResetPasswordResultPasswordValidationError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ResetPasswordResult>>(
            (value) => BoundaryOk<ResetPasswordResult>(value),
            (error) => BoundaryErr<ResetPasswordResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
      }
    }
    return BoundaryErr<ResetPasswordResult>(
      targetType: 'ResetPasswordResult',
      violations: <FieldViolation>[
        FieldViolation(
          path: '/kind',
          expected: 'String (one of: reset_password_result_current_user, reset_password_result_native_auth_strategy_error, reset_password_result_not_verified_error, reset_password_result_password_reset_token_expired_error, reset_password_result_password_reset_token_invalid_error, reset_password_result_password_validation_error)',
          actual: _boundaryDescribe(tag),
        ),
      ],
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64});
  static ZorphyBoundaryResult<ResetPasswordResult> fromJson(
    Map<String, dynamic> json,
  ) {
    return ResetPasswordResult.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ResetPasswordResult].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ResetPasswordResult, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      currentUserPointer => ZorphyLens<ResetPasswordResult, Object?>(
        path: currentUserPointer,
        get: (root) => switch (root) {
          ResetPasswordResultCurrentUser _node => _node.currentUser,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ResetPasswordResultCurrentUser _node => _node.copyWith(
            currentUser: value as CurrentUser,
          ),
          _ => root,
        },
      ),
      nativeAuthStrategyErrorPointer =>
        ZorphyLens<ResetPasswordResult, Object?>(
          path: nativeAuthStrategyErrorPointer,
          get: (root) => switch (root) {
            ResetPasswordResultNativeAuthStrategyError _node =>
              _node.nativeAuthStrategyError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            ResetPasswordResultNativeAuthStrategyError _node => _node.copyWith(
              nativeAuthStrategyError: value as NativeAuthStrategyError,
            ),
            _ => root,
          },
        ),
      notVerifiedErrorPointer => ZorphyLens<ResetPasswordResult, Object?>(
        path: notVerifiedErrorPointer,
        get: (root) => switch (root) {
          ResetPasswordResultNotVerifiedError _node => _node.notVerifiedError,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ResetPasswordResultNotVerifiedError _node => _node.copyWith(
            notVerifiedError: value as NotVerifiedError,
          ),
          _ => root,
        },
      ),
      passwordResetTokenExpiredErrorPointer =>
        ZorphyLens<ResetPasswordResult, Object?>(
          path: passwordResetTokenExpiredErrorPointer,
          get: (root) => switch (root) {
            ResetPasswordResultPasswordResetTokenExpiredError _node =>
              _node.passwordResetTokenExpiredError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            ResetPasswordResultPasswordResetTokenExpiredError _node =>
              _node.copyWith(
                passwordResetTokenExpiredError:
                    value as PasswordResetTokenExpiredError,
              ),
            _ => root,
          },
        ),
      passwordResetTokenInvalidErrorPointer =>
        ZorphyLens<ResetPasswordResult, Object?>(
          path: passwordResetTokenInvalidErrorPointer,
          get: (root) => switch (root) {
            ResetPasswordResultPasswordResetTokenInvalidError _node =>
              _node.passwordResetTokenInvalidError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            ResetPasswordResultPasswordResetTokenInvalidError _node =>
              _node.copyWith(
                passwordResetTokenInvalidError:
                    value as PasswordResetTokenInvalidError,
              ),
            _ => root,
          },
        ),
      passwordValidationErrorPointer =>
        ZorphyLens<ResetPasswordResult, Object?>(
          path: passwordValidationErrorPointer,
          get: (root) => switch (root) {
            ResetPasswordResultPasswordValidationError _node =>
              _node.passwordValidationError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            ResetPasswordResultPasswordValidationError _node => _node.copyWith(
              passwordValidationError: value as PasswordValidationError,
            ),
            _ => root,
          },
        ),
      _ => null,
    };
  }
}

final class ResetPasswordResultCurrentUser extends ResetPasswordResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const ResetPasswordResultCurrentUser.fromTrusted({required this.currentUser});

  final CurrentUser currentUser;

  static const ResetPasswordResultCurrentUserLenses lenses =
      ResetPasswordResultCurrentUserLenses();

  static const ZorphyValueDescriptor<ResetPasswordResultCurrentUser>
  descriptor = _ResetPasswordResultCurrentUserDescriptor._();

  static const String currentUserPointer = '/currentUser';

  ResetPasswordResultCurrentUserCopyWith get copyWith =>
      _ResetPasswordResultCurrentUserCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ResetPasswordResultCurrentUser &&
        this.currentUser == other.currentUser;
  }

  @override
  int get hashCode => Object.hashAll([currentUser]);

  @override
  String toString() =>
      'ResetPasswordResultCurrentUser(currentUser: ${currentUser})';

  static ZorphyBoundaryResult<ResetPasswordResultCurrentUser> fromWire(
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
      return BoundaryErr<ResetPasswordResultCurrentUser>(
        targetType: 'ResetPasswordResultCurrentUser',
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
      return BoundaryErr<ResetPasswordResultCurrentUser>(
        targetType: 'ResetPasswordResultCurrentUser',
        violations: violations,
      );
    }
    return BoundaryOk<ResetPasswordResultCurrentUser>(
      ResetPasswordResultCurrentUser.fromTrusted(currentUser: _currentUser!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ResetPasswordResultCurrentUser',
      );
    }
    final map = <String, Object?>{'kind': 'reset_password_result_current_user'};
    map['currentUser'] = this.currentUser.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<ResetPasswordResultCurrentUser> fromJson(
    Map<String, dynamic> json,
  ) {
    return ResetPasswordResultCurrentUser.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ResetPasswordResultCurrentUser].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ResetPasswordResultCurrentUser, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      currentUserPointer => ZorphyLens<ResetPasswordResultCurrentUser, Object?>(
        path: currentUserPointer,
        get: (root) => root.currentUser,
        set: (root, value) => root.copyWith(currentUser: value as CurrentUser),
      ),
      _ => null,
    };
  }
}

abstract interface class ResetPasswordResultCurrentUserCopyWith {
  ResetPasswordResultCurrentUser call({CurrentUser? currentUser});
}

final class _ResetPasswordResultCurrentUserCopyWith
    implements ResetPasswordResultCurrentUserCopyWith {
  const _ResetPasswordResultCurrentUserCopyWith(this._value);

  final ResetPasswordResultCurrentUser _value;

  @override
  ResetPasswordResultCurrentUser call({Object? currentUser}) {
    _value;
    return ResetPasswordResultCurrentUser.fromTrusted(
      currentUser: currentUser == null
          ? _value.currentUser
          : currentUser as CurrentUser,
    );
  }
}

final class ResetPasswordResultNativeAuthStrategyError
    extends ResetPasswordResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const ResetPasswordResultNativeAuthStrategyError.fromTrusted({
    required this.nativeAuthStrategyError,
  });

  final NativeAuthStrategyError nativeAuthStrategyError;

  static const ResetPasswordResultNativeAuthStrategyErrorLenses lenses =
      ResetPasswordResultNativeAuthStrategyErrorLenses();

  static const ZorphyValueDescriptor<ResetPasswordResultNativeAuthStrategyError>
  descriptor = _ResetPasswordResultNativeAuthStrategyErrorDescriptor._();

  static const String nativeAuthStrategyErrorPointer =
      '/nativeAuthStrategyError';

  ResetPasswordResultNativeAuthStrategyErrorCopyWith get copyWith =>
      _ResetPasswordResultNativeAuthStrategyErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ResetPasswordResultNativeAuthStrategyError &&
        this.nativeAuthStrategyError == other.nativeAuthStrategyError;
  }

  @override
  int get hashCode => Object.hashAll([nativeAuthStrategyError]);

  @override
  String toString() =>
      'ResetPasswordResultNativeAuthStrategyError(nativeAuthStrategyError: ${nativeAuthStrategyError})';

  static ZorphyBoundaryResult<ResetPasswordResultNativeAuthStrategyError>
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
      return BoundaryErr<ResetPasswordResultNativeAuthStrategyError>(
        targetType: 'ResetPasswordResultNativeAuthStrategyError',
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
      return BoundaryErr<ResetPasswordResultNativeAuthStrategyError>(
        targetType: 'ResetPasswordResultNativeAuthStrategyError',
        violations: violations,
      );
    }
    return BoundaryOk<ResetPasswordResultNativeAuthStrategyError>(
      ResetPasswordResultNativeAuthStrategyError.fromTrusted(
        nativeAuthStrategyError: _nativeAuthStrategyError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ResetPasswordResultNativeAuthStrategyError',
      );
    }
    final map = <String, Object?>{
      'kind': 'reset_password_result_native_auth_strategy_error',
    };
    map['nativeAuthStrategyError'] = this.nativeAuthStrategyError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<ResetPasswordResultNativeAuthStrategyError>
  fromJson(Map<String, dynamic> json) {
    return ResetPasswordResultNativeAuthStrategyError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ResetPasswordResultNativeAuthStrategyError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ResetPasswordResultNativeAuthStrategyError, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      nativeAuthStrategyErrorPointer =>
        ZorphyLens<ResetPasswordResultNativeAuthStrategyError, Object?>(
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

abstract interface class ResetPasswordResultNativeAuthStrategyErrorCopyWith {
  ResetPasswordResultNativeAuthStrategyError call({
    NativeAuthStrategyError? nativeAuthStrategyError,
  });
}

final class _ResetPasswordResultNativeAuthStrategyErrorCopyWith
    implements ResetPasswordResultNativeAuthStrategyErrorCopyWith {
  const _ResetPasswordResultNativeAuthStrategyErrorCopyWith(this._value);

  final ResetPasswordResultNativeAuthStrategyError _value;

  @override
  ResetPasswordResultNativeAuthStrategyError call({
    Object? nativeAuthStrategyError,
  }) {
    _value;
    return ResetPasswordResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: nativeAuthStrategyError == null
          ? _value.nativeAuthStrategyError
          : nativeAuthStrategyError as NativeAuthStrategyError,
    );
  }
}

final class ResetPasswordResultNotVerifiedError extends ResetPasswordResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const ResetPasswordResultNotVerifiedError.fromTrusted({
    required this.notVerifiedError,
  });

  final NotVerifiedError notVerifiedError;

  static const ResetPasswordResultNotVerifiedErrorLenses lenses =
      ResetPasswordResultNotVerifiedErrorLenses();

  static const ZorphyValueDescriptor<ResetPasswordResultNotVerifiedError>
  descriptor = _ResetPasswordResultNotVerifiedErrorDescriptor._();

  static const String notVerifiedErrorPointer = '/notVerifiedError';

  ResetPasswordResultNotVerifiedErrorCopyWith get copyWith =>
      _ResetPasswordResultNotVerifiedErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ResetPasswordResultNotVerifiedError &&
        this.notVerifiedError == other.notVerifiedError;
  }

  @override
  int get hashCode => Object.hashAll([notVerifiedError]);

  @override
  String toString() =>
      'ResetPasswordResultNotVerifiedError(notVerifiedError: ${notVerifiedError})';

  static ZorphyBoundaryResult<ResetPasswordResultNotVerifiedError> fromWire(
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
      return BoundaryErr<ResetPasswordResultNotVerifiedError>(
        targetType: 'ResetPasswordResultNotVerifiedError',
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
        if (!<String>{'notVerifiedError', 'kind'}.contains(key)) {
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
    final Object? raw_notVerifiedError = rawMap['notVerifiedError'];
    NotVerifiedError? _notVerifiedError;
    final map_notVerifiedError = _boundaryObject(
      raw_notVerifiedError,
      notVerifiedErrorPointer,
      violations,
    );
    if (map_notVerifiedError != null) {
      NotVerifiedError.fromWire(
        map_notVerifiedError,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _notVerifiedError = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, notVerifiedErrorPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ResetPasswordResultNotVerifiedError>(
        targetType: 'ResetPasswordResultNotVerifiedError',
        violations: violations,
      );
    }
    return BoundaryOk<ResetPasswordResultNotVerifiedError>(
      ResetPasswordResultNotVerifiedError.fromTrusted(
        notVerifiedError: _notVerifiedError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ResetPasswordResultNotVerifiedError',
      );
    }
    final map = <String, Object?>{
      'kind': 'reset_password_result_not_verified_error',
    };
    map['notVerifiedError'] = this.notVerifiedError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<ResetPasswordResultNotVerifiedError> fromJson(
    Map<String, dynamic> json,
  ) {
    return ResetPasswordResultNotVerifiedError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ResetPasswordResultNotVerifiedError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ResetPasswordResultNotVerifiedError, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      notVerifiedErrorPointer =>
        ZorphyLens<ResetPasswordResultNotVerifiedError, Object?>(
          path: notVerifiedErrorPointer,
          get: (root) => root.notVerifiedError,
          set: (root, value) =>
              root.copyWith(notVerifiedError: value as NotVerifiedError),
        ),
      _ => null,
    };
  }
}

abstract interface class ResetPasswordResultNotVerifiedErrorCopyWith {
  ResetPasswordResultNotVerifiedError call({
    NotVerifiedError? notVerifiedError,
  });
}

final class _ResetPasswordResultNotVerifiedErrorCopyWith
    implements ResetPasswordResultNotVerifiedErrorCopyWith {
  const _ResetPasswordResultNotVerifiedErrorCopyWith(this._value);

  final ResetPasswordResultNotVerifiedError _value;

  @override
  ResetPasswordResultNotVerifiedError call({Object? notVerifiedError}) {
    _value;
    return ResetPasswordResultNotVerifiedError.fromTrusted(
      notVerifiedError: notVerifiedError == null
          ? _value.notVerifiedError
          : notVerifiedError as NotVerifiedError,
    );
  }
}

final class ResetPasswordResultPasswordResetTokenExpiredError
    extends ResetPasswordResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const ResetPasswordResultPasswordResetTokenExpiredError.fromTrusted({
    required this.passwordResetTokenExpiredError,
  });

  final PasswordResetTokenExpiredError passwordResetTokenExpiredError;

  static const ResetPasswordResultPasswordResetTokenExpiredErrorLenses lenses =
      ResetPasswordResultPasswordResetTokenExpiredErrorLenses();

  static const ZorphyValueDescriptor<
    ResetPasswordResultPasswordResetTokenExpiredError
  >
  descriptor = _ResetPasswordResultPasswordResetTokenExpiredErrorDescriptor._();

  static const String passwordResetTokenExpiredErrorPointer =
      '/passwordResetTokenExpiredError';

  ResetPasswordResultPasswordResetTokenExpiredErrorCopyWith get copyWith =>
      _ResetPasswordResultPasswordResetTokenExpiredErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ResetPasswordResultPasswordResetTokenExpiredError &&
        this.passwordResetTokenExpiredError ==
            other.passwordResetTokenExpiredError;
  }

  @override
  int get hashCode => Object.hashAll([passwordResetTokenExpiredError]);

  @override
  String toString() =>
      'ResetPasswordResultPasswordResetTokenExpiredError(passwordResetTokenExpiredError: ${passwordResetTokenExpiredError})';

  static ZorphyBoundaryResult<ResetPasswordResultPasswordResetTokenExpiredError>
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
      return BoundaryErr<ResetPasswordResultPasswordResetTokenExpiredError>(
        targetType: 'ResetPasswordResultPasswordResetTokenExpiredError',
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
        if (!<String>{'passwordResetTokenExpiredError', 'kind'}.contains(key)) {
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
    final Object? raw_passwordResetTokenExpiredError =
        rawMap['passwordResetTokenExpiredError'];
    PasswordResetTokenExpiredError? _passwordResetTokenExpiredError;
    final map_passwordResetTokenExpiredError = _boundaryObject(
      raw_passwordResetTokenExpiredError,
      passwordResetTokenExpiredErrorPointer,
      violations,
    );
    if (map_passwordResetTokenExpiredError != null) {
      PasswordResetTokenExpiredError.fromWire(
        map_passwordResetTokenExpiredError,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _passwordResetTokenExpiredError = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(
            error.violations,
            passwordResetTokenExpiredErrorPointer,
          ),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ResetPasswordResultPasswordResetTokenExpiredError>(
        targetType: 'ResetPasswordResultPasswordResetTokenExpiredError',
        violations: violations,
      );
    }
    return BoundaryOk<ResetPasswordResultPasswordResetTokenExpiredError>(
      ResetPasswordResultPasswordResetTokenExpiredError.fromTrusted(
        passwordResetTokenExpiredError: _passwordResetTokenExpiredError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ResetPasswordResultPasswordResetTokenExpiredError',
      );
    }
    final map = <String, Object?>{
      'kind': 'reset_password_result_password_reset_token_expired_error',
    };
    map['passwordResetTokenExpiredError'] = this.passwordResetTokenExpiredError
        .toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<ResetPasswordResultPasswordResetTokenExpiredError>
  fromJson(Map<String, dynamic> json) {
    return ResetPasswordResultPasswordResetTokenExpiredError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ResetPasswordResultPasswordResetTokenExpiredError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ResetPasswordResultPasswordResetTokenExpiredError, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      passwordResetTokenExpiredErrorPointer =>
        ZorphyLens<ResetPasswordResultPasswordResetTokenExpiredError, Object?>(
          path: passwordResetTokenExpiredErrorPointer,
          get: (root) => root.passwordResetTokenExpiredError,
          set: (root, value) => root.copyWith(
            passwordResetTokenExpiredError:
                value as PasswordResetTokenExpiredError,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class ResetPasswordResultPasswordResetTokenExpiredErrorCopyWith {
  ResetPasswordResultPasswordResetTokenExpiredError call({
    PasswordResetTokenExpiredError? passwordResetTokenExpiredError,
  });
}

final class _ResetPasswordResultPasswordResetTokenExpiredErrorCopyWith
    implements ResetPasswordResultPasswordResetTokenExpiredErrorCopyWith {
  const _ResetPasswordResultPasswordResetTokenExpiredErrorCopyWith(this._value);

  final ResetPasswordResultPasswordResetTokenExpiredError _value;

  @override
  ResetPasswordResultPasswordResetTokenExpiredError call({
    Object? passwordResetTokenExpiredError,
  }) {
    _value;
    return ResetPasswordResultPasswordResetTokenExpiredError.fromTrusted(
      passwordResetTokenExpiredError: passwordResetTokenExpiredError == null
          ? _value.passwordResetTokenExpiredError
          : passwordResetTokenExpiredError as PasswordResetTokenExpiredError,
    );
  }
}

final class ResetPasswordResultPasswordResetTokenInvalidError
    extends ResetPasswordResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const ResetPasswordResultPasswordResetTokenInvalidError.fromTrusted({
    required this.passwordResetTokenInvalidError,
  });

  final PasswordResetTokenInvalidError passwordResetTokenInvalidError;

  static const ResetPasswordResultPasswordResetTokenInvalidErrorLenses lenses =
      ResetPasswordResultPasswordResetTokenInvalidErrorLenses();

  static const ZorphyValueDescriptor<
    ResetPasswordResultPasswordResetTokenInvalidError
  >
  descriptor = _ResetPasswordResultPasswordResetTokenInvalidErrorDescriptor._();

  static const String passwordResetTokenInvalidErrorPointer =
      '/passwordResetTokenInvalidError';

  ResetPasswordResultPasswordResetTokenInvalidErrorCopyWith get copyWith =>
      _ResetPasswordResultPasswordResetTokenInvalidErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ResetPasswordResultPasswordResetTokenInvalidError &&
        this.passwordResetTokenInvalidError ==
            other.passwordResetTokenInvalidError;
  }

  @override
  int get hashCode => Object.hashAll([passwordResetTokenInvalidError]);

  @override
  String toString() =>
      'ResetPasswordResultPasswordResetTokenInvalidError(passwordResetTokenInvalidError: ${passwordResetTokenInvalidError})';

  static ZorphyBoundaryResult<ResetPasswordResultPasswordResetTokenInvalidError>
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
      return BoundaryErr<ResetPasswordResultPasswordResetTokenInvalidError>(
        targetType: 'ResetPasswordResultPasswordResetTokenInvalidError',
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
        if (!<String>{'passwordResetTokenInvalidError', 'kind'}.contains(key)) {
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
    final Object? raw_passwordResetTokenInvalidError =
        rawMap['passwordResetTokenInvalidError'];
    PasswordResetTokenInvalidError? _passwordResetTokenInvalidError;
    final map_passwordResetTokenInvalidError = _boundaryObject(
      raw_passwordResetTokenInvalidError,
      passwordResetTokenInvalidErrorPointer,
      violations,
    );
    if (map_passwordResetTokenInvalidError != null) {
      PasswordResetTokenInvalidError.fromWire(
        map_passwordResetTokenInvalidError,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _passwordResetTokenInvalidError = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(
            error.violations,
            passwordResetTokenInvalidErrorPointer,
          ),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ResetPasswordResultPasswordResetTokenInvalidError>(
        targetType: 'ResetPasswordResultPasswordResetTokenInvalidError',
        violations: violations,
      );
    }
    return BoundaryOk<ResetPasswordResultPasswordResetTokenInvalidError>(
      ResetPasswordResultPasswordResetTokenInvalidError.fromTrusted(
        passwordResetTokenInvalidError: _passwordResetTokenInvalidError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ResetPasswordResultPasswordResetTokenInvalidError',
      );
    }
    final map = <String, Object?>{
      'kind': 'reset_password_result_password_reset_token_invalid_error',
    };
    map['passwordResetTokenInvalidError'] = this.passwordResetTokenInvalidError
        .toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<ResetPasswordResultPasswordResetTokenInvalidError>
  fromJson(Map<String, dynamic> json) {
    return ResetPasswordResultPasswordResetTokenInvalidError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ResetPasswordResultPasswordResetTokenInvalidError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ResetPasswordResultPasswordResetTokenInvalidError, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      passwordResetTokenInvalidErrorPointer =>
        ZorphyLens<ResetPasswordResultPasswordResetTokenInvalidError, Object?>(
          path: passwordResetTokenInvalidErrorPointer,
          get: (root) => root.passwordResetTokenInvalidError,
          set: (root, value) => root.copyWith(
            passwordResetTokenInvalidError:
                value as PasswordResetTokenInvalidError,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class ResetPasswordResultPasswordResetTokenInvalidErrorCopyWith {
  ResetPasswordResultPasswordResetTokenInvalidError call({
    PasswordResetTokenInvalidError? passwordResetTokenInvalidError,
  });
}

final class _ResetPasswordResultPasswordResetTokenInvalidErrorCopyWith
    implements ResetPasswordResultPasswordResetTokenInvalidErrorCopyWith {
  const _ResetPasswordResultPasswordResetTokenInvalidErrorCopyWith(this._value);

  final ResetPasswordResultPasswordResetTokenInvalidError _value;

  @override
  ResetPasswordResultPasswordResetTokenInvalidError call({
    Object? passwordResetTokenInvalidError,
  }) {
    _value;
    return ResetPasswordResultPasswordResetTokenInvalidError.fromTrusted(
      passwordResetTokenInvalidError: passwordResetTokenInvalidError == null
          ? _value.passwordResetTokenInvalidError
          : passwordResetTokenInvalidError as PasswordResetTokenInvalidError,
    );
  }
}

final class ResetPasswordResultPasswordValidationError
    extends ResetPasswordResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const ResetPasswordResultPasswordValidationError.fromTrusted({
    required this.passwordValidationError,
  });

  final PasswordValidationError passwordValidationError;

  static const ResetPasswordResultPasswordValidationErrorLenses lenses =
      ResetPasswordResultPasswordValidationErrorLenses();

  static const ZorphyValueDescriptor<ResetPasswordResultPasswordValidationError>
  descriptor = _ResetPasswordResultPasswordValidationErrorDescriptor._();

  static const String passwordValidationErrorPointer =
      '/passwordValidationError';

  ResetPasswordResultPasswordValidationErrorCopyWith get copyWith =>
      _ResetPasswordResultPasswordValidationErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ResetPasswordResultPasswordValidationError &&
        this.passwordValidationError == other.passwordValidationError;
  }

  @override
  int get hashCode => Object.hashAll([passwordValidationError]);

  @override
  String toString() =>
      'ResetPasswordResultPasswordValidationError(passwordValidationError: ${passwordValidationError})';

  static ZorphyBoundaryResult<ResetPasswordResultPasswordValidationError>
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
      return BoundaryErr<ResetPasswordResultPasswordValidationError>(
        targetType: 'ResetPasswordResultPasswordValidationError',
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
      return BoundaryErr<ResetPasswordResultPasswordValidationError>(
        targetType: 'ResetPasswordResultPasswordValidationError',
        violations: violations,
      );
    }
    return BoundaryOk<ResetPasswordResultPasswordValidationError>(
      ResetPasswordResultPasswordValidationError.fromTrusted(
        passwordValidationError: _passwordValidationError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ResetPasswordResultPasswordValidationError',
      );
    }
    final map = <String, Object?>{
      'kind': 'reset_password_result_password_validation_error',
    };
    map['passwordValidationError'] = this.passwordValidationError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<ResetPasswordResultPasswordValidationError>
  fromJson(Map<String, dynamic> json) {
    return ResetPasswordResultPasswordValidationError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ResetPasswordResultPasswordValidationError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ResetPasswordResultPasswordValidationError, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      passwordValidationErrorPointer =>
        ZorphyLens<ResetPasswordResultPasswordValidationError, Object?>(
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

abstract interface class ResetPasswordResultPasswordValidationErrorCopyWith {
  ResetPasswordResultPasswordValidationError call({
    PasswordValidationError? passwordValidationError,
  });
}

final class _ResetPasswordResultPasswordValidationErrorCopyWith
    implements ResetPasswordResultPasswordValidationErrorCopyWith {
  const _ResetPasswordResultPasswordValidationErrorCopyWith(this._value);

  final ResetPasswordResultPasswordValidationError _value;

  @override
  ResetPasswordResultPasswordValidationError call({
    Object? passwordValidationError,
  }) {
    _value;
    return ResetPasswordResultPasswordValidationError.fromTrusted(
      passwordValidationError: passwordValidationError == null
          ? _value.passwordValidationError
          : passwordValidationError as PasswordValidationError,
    );
  }
}

class ResetPasswordResultMockData {
  ResetPasswordResultMockData._();

  static ResetPasswordResult single({int seed = 0, int depth = 0}) {
    return switch (seed % 6) {
      0 => ResetPasswordResultCurrentUserMockData.single(
        seed: seed,
        depth: depth,
      ),
      1 => ResetPasswordResultNativeAuthStrategyErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      2 => ResetPasswordResultNotVerifiedErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      3 => ResetPasswordResultPasswordResetTokenExpiredErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      4 => ResetPasswordResultPasswordResetTokenInvalidErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      5 => ResetPasswordResultPasswordValidationErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      _ => throw StateError('seed outside the rotation'),
    };
  }

  static ResetPasswordResult? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ResetPasswordResult> list({int count = 10}) {
    return List<ResetPasswordResult>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ResetPasswordResultWireFixtures {
  ResetPasswordResultWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ResetPasswordResultMockData.single(seed: seed).toWire();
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
    maps.add(Map<String, Object?>.of(base1)..remove('nativeAuthStrategyError'));
    final base2 = validMap(seed: 2);
    maps.add(Map<String, Object?>.of(base2)..remove('notVerifiedError'));
    final base3 = validMap(seed: 3);
    maps.add(
      Map<String, Object?>.of(base3)..remove('passwordResetTokenExpiredError'),
    );
    final base4 = validMap(seed: 4);
    maps.add(
      Map<String, Object?>.of(base4)..remove('passwordResetTokenInvalidError'),
    );
    final base5 = validMap(seed: 5);
    maps.add(Map<String, Object?>.of(base5)..remove('passwordValidationError'));
    return maps;
  }
}

class ResetPasswordResultCurrentUserMockData {
  ResetPasswordResultCurrentUserMockData._();

  static ResetPasswordResultCurrentUser single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ResetPasswordResultCurrentUserMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ResetPasswordResultCurrentUser.fromTrusted(
      currentUser: CurrentUserMockData.single(seed: seed, depth: depth + 1),
    );
  }

  static ResetPasswordResultCurrentUser? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ResetPasswordResultCurrentUser> list({int count = 10}) {
    return List<ResetPasswordResultCurrentUser>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ResetPasswordResultCurrentUserWireFixtures {
  ResetPasswordResultCurrentUserWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ResetPasswordResultCurrentUserMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('currentUser'));
    return maps;
  }
}

class ResetPasswordResultNativeAuthStrategyErrorMockData {
  ResetPasswordResultNativeAuthStrategyErrorMockData._();

  static ResetPasswordResultNativeAuthStrategyError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'ResetPasswordResultNativeAuthStrategyErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ResetPasswordResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: NativeAuthStrategyErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static ResetPasswordResultNativeAuthStrategyError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ResetPasswordResultNativeAuthStrategyError> list({
    int count = 10,
  }) {
    return List<ResetPasswordResultNativeAuthStrategyError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ResetPasswordResultNativeAuthStrategyErrorWireFixtures {
  ResetPasswordResultNativeAuthStrategyErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ResetPasswordResultNativeAuthStrategyErrorMockData.single(seed: seed)
        .toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('nativeAuthStrategyError'));
    return maps;
  }
}

class ResetPasswordResultNotVerifiedErrorMockData {
  ResetPasswordResultNotVerifiedErrorMockData._();

  static ResetPasswordResultNotVerifiedError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'ResetPasswordResultNotVerifiedErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ResetPasswordResultNotVerifiedError.fromTrusted(
      notVerifiedError: NotVerifiedErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static ResetPasswordResultNotVerifiedError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ResetPasswordResultNotVerifiedError> list({int count = 10}) {
    return List<ResetPasswordResultNotVerifiedError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ResetPasswordResultNotVerifiedErrorWireFixtures {
  ResetPasswordResultNotVerifiedErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ResetPasswordResultNotVerifiedErrorMockData.single(seed: seed)
        .toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('notVerifiedError'));
    return maps;
  }
}

class ResetPasswordResultPasswordResetTokenExpiredErrorMockData {
  ResetPasswordResultPasswordResetTokenExpiredErrorMockData._();

  static ResetPasswordResultPasswordResetTokenExpiredError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'ResetPasswordResultPasswordResetTokenExpiredErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ResetPasswordResultPasswordResetTokenExpiredError.fromTrusted(
      passwordResetTokenExpiredError:
          PasswordResetTokenExpiredErrorMockData.single(
            seed: seed,
            depth: depth + 1,
          ),
    );
  }

  static ResetPasswordResultPasswordResetTokenExpiredError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ResetPasswordResultPasswordResetTokenExpiredError> list({
    int count = 10,
  }) {
    return List<ResetPasswordResultPasswordResetTokenExpiredError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ResetPasswordResultPasswordResetTokenExpiredErrorWireFixtures {
  ResetPasswordResultPasswordResetTokenExpiredErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ResetPasswordResultPasswordResetTokenExpiredErrorMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(
      Map<String, Object?>.of(base)..remove('passwordResetTokenExpiredError'),
    );
    return maps;
  }
}

class ResetPasswordResultPasswordResetTokenInvalidErrorMockData {
  ResetPasswordResultPasswordResetTokenInvalidErrorMockData._();

  static ResetPasswordResultPasswordResetTokenInvalidError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'ResetPasswordResultPasswordResetTokenInvalidErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ResetPasswordResultPasswordResetTokenInvalidError.fromTrusted(
      passwordResetTokenInvalidError:
          PasswordResetTokenInvalidErrorMockData.single(
            seed: seed,
            depth: depth + 1,
          ),
    );
  }

  static ResetPasswordResultPasswordResetTokenInvalidError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ResetPasswordResultPasswordResetTokenInvalidError> list({
    int count = 10,
  }) {
    return List<ResetPasswordResultPasswordResetTokenInvalidError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ResetPasswordResultPasswordResetTokenInvalidErrorWireFixtures {
  ResetPasswordResultPasswordResetTokenInvalidErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ResetPasswordResultPasswordResetTokenInvalidErrorMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(
      Map<String, Object?>.of(base)..remove('passwordResetTokenInvalidError'),
    );
    return maps;
  }
}

class ResetPasswordResultPasswordValidationErrorMockData {
  ResetPasswordResultPasswordValidationErrorMockData._();

  static ResetPasswordResultPasswordValidationError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'ResetPasswordResultPasswordValidationErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ResetPasswordResultPasswordValidationError.fromTrusted(
      passwordValidationError: PasswordValidationErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static ResetPasswordResultPasswordValidationError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ResetPasswordResultPasswordValidationError> list({
    int count = 10,
  }) {
    return List<ResetPasswordResultPasswordValidationError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ResetPasswordResultPasswordValidationErrorWireFixtures {
  ResetPasswordResultPasswordValidationErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ResetPasswordResultPasswordValidationErrorMockData.single(seed: seed)
        .toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('passwordValidationError'));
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

/// Typed lenses over [ResetPasswordResultCurrentUser] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ResetPasswordResultCurrentUser.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ResetPasswordResultCurrentUserLenses {
  const ResetPasswordResultCurrentUserLenses();

  ZorphyLens<ResetPasswordResultCurrentUser, CurrentUser> get currentUser =>
      const ZorphyLens<ResetPasswordResultCurrentUser, CurrentUser>(
        path: ResetPasswordResultCurrentUser.currentUserPointer,
        get: _getCurrentUser,
        set: _setCurrentUser,
      );

  static CurrentUser _getCurrentUser(ResetPasswordResultCurrentUser root) =>
      root.currentUser;

  static ResetPasswordResultCurrentUser _setCurrentUser(
    ResetPasswordResultCurrentUser root,
    CurrentUser value,
  ) => root.copyWith(currentUser: value);
}

/// Typed lenses over [ResetPasswordResultNativeAuthStrategyError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ResetPasswordResultNativeAuthStrategyError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ResetPasswordResultNativeAuthStrategyErrorLenses {
  const ResetPasswordResultNativeAuthStrategyErrorLenses();

  ZorphyLens<
    ResetPasswordResultNativeAuthStrategyError,
    NativeAuthStrategyError
  >
  get nativeAuthStrategyError =>
      const ZorphyLens<
        ResetPasswordResultNativeAuthStrategyError,
        NativeAuthStrategyError
      >(
        path: ResetPasswordResultNativeAuthStrategyError
            .nativeAuthStrategyErrorPointer,
        get: _getNativeAuthStrategyError,
        set: _setNativeAuthStrategyError,
      );

  static NativeAuthStrategyError _getNativeAuthStrategyError(
    ResetPasswordResultNativeAuthStrategyError root,
  ) => root.nativeAuthStrategyError;

  static ResetPasswordResultNativeAuthStrategyError _setNativeAuthStrategyError(
    ResetPasswordResultNativeAuthStrategyError root,
    NativeAuthStrategyError value,
  ) => root.copyWith(nativeAuthStrategyError: value);
}

/// Typed lenses over [ResetPasswordResultNotVerifiedError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ResetPasswordResultNotVerifiedError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ResetPasswordResultNotVerifiedErrorLenses {
  const ResetPasswordResultNotVerifiedErrorLenses();

  ZorphyLens<ResetPasswordResultNotVerifiedError, NotVerifiedError>
  get notVerifiedError =>
      const ZorphyLens<ResetPasswordResultNotVerifiedError, NotVerifiedError>(
        path: ResetPasswordResultNotVerifiedError.notVerifiedErrorPointer,
        get: _getNotVerifiedError,
        set: _setNotVerifiedError,
      );

  static NotVerifiedError _getNotVerifiedError(
    ResetPasswordResultNotVerifiedError root,
  ) => root.notVerifiedError;

  static ResetPasswordResultNotVerifiedError _setNotVerifiedError(
    ResetPasswordResultNotVerifiedError root,
    NotVerifiedError value,
  ) => root.copyWith(notVerifiedError: value);
}

/// Typed lenses over [ResetPasswordResultPasswordResetTokenExpiredError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ResetPasswordResultPasswordResetTokenExpiredError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ResetPasswordResultPasswordResetTokenExpiredErrorLenses {
  const ResetPasswordResultPasswordResetTokenExpiredErrorLenses();

  ZorphyLens<
    ResetPasswordResultPasswordResetTokenExpiredError,
    PasswordResetTokenExpiredError
  >
  get passwordResetTokenExpiredError =>
      const ZorphyLens<
        ResetPasswordResultPasswordResetTokenExpiredError,
        PasswordResetTokenExpiredError
      >(
        path: ResetPasswordResultPasswordResetTokenExpiredError
            .passwordResetTokenExpiredErrorPointer,
        get: _getPasswordResetTokenExpiredError,
        set: _setPasswordResetTokenExpiredError,
      );

  static PasswordResetTokenExpiredError _getPasswordResetTokenExpiredError(
    ResetPasswordResultPasswordResetTokenExpiredError root,
  ) => root.passwordResetTokenExpiredError;

  static ResetPasswordResultPasswordResetTokenExpiredError
  _setPasswordResetTokenExpiredError(
    ResetPasswordResultPasswordResetTokenExpiredError root,
    PasswordResetTokenExpiredError value,
  ) => root.copyWith(passwordResetTokenExpiredError: value);
}

/// Typed lenses over [ResetPasswordResultPasswordResetTokenInvalidError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ResetPasswordResultPasswordResetTokenInvalidError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ResetPasswordResultPasswordResetTokenInvalidErrorLenses {
  const ResetPasswordResultPasswordResetTokenInvalidErrorLenses();

  ZorphyLens<
    ResetPasswordResultPasswordResetTokenInvalidError,
    PasswordResetTokenInvalidError
  >
  get passwordResetTokenInvalidError =>
      const ZorphyLens<
        ResetPasswordResultPasswordResetTokenInvalidError,
        PasswordResetTokenInvalidError
      >(
        path: ResetPasswordResultPasswordResetTokenInvalidError
            .passwordResetTokenInvalidErrorPointer,
        get: _getPasswordResetTokenInvalidError,
        set: _setPasswordResetTokenInvalidError,
      );

  static PasswordResetTokenInvalidError _getPasswordResetTokenInvalidError(
    ResetPasswordResultPasswordResetTokenInvalidError root,
  ) => root.passwordResetTokenInvalidError;

  static ResetPasswordResultPasswordResetTokenInvalidError
  _setPasswordResetTokenInvalidError(
    ResetPasswordResultPasswordResetTokenInvalidError root,
    PasswordResetTokenInvalidError value,
  ) => root.copyWith(passwordResetTokenInvalidError: value);
}

/// Typed lenses over [ResetPasswordResultPasswordValidationError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ResetPasswordResultPasswordValidationError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ResetPasswordResultPasswordValidationErrorLenses {
  const ResetPasswordResultPasswordValidationErrorLenses();

  ZorphyLens<
    ResetPasswordResultPasswordValidationError,
    PasswordValidationError
  >
  get passwordValidationError =>
      const ZorphyLens<
        ResetPasswordResultPasswordValidationError,
        PasswordValidationError
      >(
        path: ResetPasswordResultPasswordValidationError
            .passwordValidationErrorPointer,
        get: _getPasswordValidationError,
        set: _setPasswordValidationError,
      );

  static PasswordValidationError _getPasswordValidationError(
    ResetPasswordResultPasswordValidationError root,
  ) => root.passwordValidationError;

  static ResetPasswordResultPasswordValidationError _setPasswordValidationError(
    ResetPasswordResultPasswordValidationError root,
    PasswordValidationError value,
  ) => root.copyWith(passwordValidationError: value);
}

/// Typed field descriptors over [ResetPasswordResultCurrentUser] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ResetPasswordResultCurrentUserFields.all`.
abstract final class ResetPasswordResultCurrentUserFields {
  static const ZorphyField<ResetPasswordResultCurrentUser, CurrentUser>
  currentUser = ZorphyField<ResetPasswordResultCurrentUser, CurrentUser>(
    name: 'currentUser',
    jsonKey: 'currentUser',
    pointer: ResetPasswordResultCurrentUser.currentUserPointer,
    get: _getCurrentUser,
    set: _setCurrentUser,
  );

  static final List<ZorphyField<ResetPasswordResultCurrentUser, Object?>> all =
      List.unmodifiable([currentUser.asObject]);

  static CurrentUser _getCurrentUser(ResetPasswordResultCurrentUser root) =>
      root.currentUser;

  static ResetPasswordResultCurrentUser _setCurrentUser(
    ResetPasswordResultCurrentUser root,
    CurrentUser value,
  ) => root.copyWith(currentUser: value);
}

/// Typed field descriptors over [ResetPasswordResultNativeAuthStrategyError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ResetPasswordResultNativeAuthStrategyErrorFields.all`.
abstract final class ResetPasswordResultNativeAuthStrategyErrorFields {
  static const ZorphyField<
    ResetPasswordResultNativeAuthStrategyError,
    NativeAuthStrategyError
  >
  nativeAuthStrategyError =
      ZorphyField<
        ResetPasswordResultNativeAuthStrategyError,
        NativeAuthStrategyError
      >(
        name: 'nativeAuthStrategyError',
        jsonKey: 'nativeAuthStrategyError',
        pointer: ResetPasswordResultNativeAuthStrategyError
            .nativeAuthStrategyErrorPointer,
        get: _getNativeAuthStrategyError,
        set: _setNativeAuthStrategyError,
      );

  static final List<
    ZorphyField<ResetPasswordResultNativeAuthStrategyError, Object?>
  >
  all = List.unmodifiable([nativeAuthStrategyError.asObject]);

  static NativeAuthStrategyError _getNativeAuthStrategyError(
    ResetPasswordResultNativeAuthStrategyError root,
  ) => root.nativeAuthStrategyError;

  static ResetPasswordResultNativeAuthStrategyError _setNativeAuthStrategyError(
    ResetPasswordResultNativeAuthStrategyError root,
    NativeAuthStrategyError value,
  ) => root.copyWith(nativeAuthStrategyError: value);
}

/// Typed field descriptors over [ResetPasswordResultNotVerifiedError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ResetPasswordResultNotVerifiedErrorFields.all`.
abstract final class ResetPasswordResultNotVerifiedErrorFields {
  static const ZorphyField<
    ResetPasswordResultNotVerifiedError,
    NotVerifiedError
  >
  notVerifiedError =
      ZorphyField<ResetPasswordResultNotVerifiedError, NotVerifiedError>(
        name: 'notVerifiedError',
        jsonKey: 'notVerifiedError',
        pointer: ResetPasswordResultNotVerifiedError.notVerifiedErrorPointer,
        get: _getNotVerifiedError,
        set: _setNotVerifiedError,
      );

  static final List<ZorphyField<ResetPasswordResultNotVerifiedError, Object?>>
  all = List.unmodifiable([notVerifiedError.asObject]);

  static NotVerifiedError _getNotVerifiedError(
    ResetPasswordResultNotVerifiedError root,
  ) => root.notVerifiedError;

  static ResetPasswordResultNotVerifiedError _setNotVerifiedError(
    ResetPasswordResultNotVerifiedError root,
    NotVerifiedError value,
  ) => root.copyWith(notVerifiedError: value);
}

/// Typed field descriptors over [ResetPasswordResultPasswordResetTokenExpiredError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ResetPasswordResultPasswordResetTokenExpiredErrorFields.all`.
abstract final class ResetPasswordResultPasswordResetTokenExpiredErrorFields {
  static const ZorphyField<
    ResetPasswordResultPasswordResetTokenExpiredError,
    PasswordResetTokenExpiredError
  >
  passwordResetTokenExpiredError =
      ZorphyField<
        ResetPasswordResultPasswordResetTokenExpiredError,
        PasswordResetTokenExpiredError
      >(
        name: 'passwordResetTokenExpiredError',
        jsonKey: 'passwordResetTokenExpiredError',
        pointer: ResetPasswordResultPasswordResetTokenExpiredError
            .passwordResetTokenExpiredErrorPointer,
        get: _getPasswordResetTokenExpiredError,
        set: _setPasswordResetTokenExpiredError,
      );

  static final List<
    ZorphyField<ResetPasswordResultPasswordResetTokenExpiredError, Object?>
  >
  all = List.unmodifiable([passwordResetTokenExpiredError.asObject]);

  static PasswordResetTokenExpiredError _getPasswordResetTokenExpiredError(
    ResetPasswordResultPasswordResetTokenExpiredError root,
  ) => root.passwordResetTokenExpiredError;

  static ResetPasswordResultPasswordResetTokenExpiredError
  _setPasswordResetTokenExpiredError(
    ResetPasswordResultPasswordResetTokenExpiredError root,
    PasswordResetTokenExpiredError value,
  ) => root.copyWith(passwordResetTokenExpiredError: value);
}

/// Typed field descriptors over [ResetPasswordResultPasswordResetTokenInvalidError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ResetPasswordResultPasswordResetTokenInvalidErrorFields.all`.
abstract final class ResetPasswordResultPasswordResetTokenInvalidErrorFields {
  static const ZorphyField<
    ResetPasswordResultPasswordResetTokenInvalidError,
    PasswordResetTokenInvalidError
  >
  passwordResetTokenInvalidError =
      ZorphyField<
        ResetPasswordResultPasswordResetTokenInvalidError,
        PasswordResetTokenInvalidError
      >(
        name: 'passwordResetTokenInvalidError',
        jsonKey: 'passwordResetTokenInvalidError',
        pointer: ResetPasswordResultPasswordResetTokenInvalidError
            .passwordResetTokenInvalidErrorPointer,
        get: _getPasswordResetTokenInvalidError,
        set: _setPasswordResetTokenInvalidError,
      );

  static final List<
    ZorphyField<ResetPasswordResultPasswordResetTokenInvalidError, Object?>
  >
  all = List.unmodifiable([passwordResetTokenInvalidError.asObject]);

  static PasswordResetTokenInvalidError _getPasswordResetTokenInvalidError(
    ResetPasswordResultPasswordResetTokenInvalidError root,
  ) => root.passwordResetTokenInvalidError;

  static ResetPasswordResultPasswordResetTokenInvalidError
  _setPasswordResetTokenInvalidError(
    ResetPasswordResultPasswordResetTokenInvalidError root,
    PasswordResetTokenInvalidError value,
  ) => root.copyWith(passwordResetTokenInvalidError: value);
}

/// Typed field descriptors over [ResetPasswordResultPasswordValidationError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ResetPasswordResultPasswordValidationErrorFields.all`.
abstract final class ResetPasswordResultPasswordValidationErrorFields {
  static const ZorphyField<
    ResetPasswordResultPasswordValidationError,
    PasswordValidationError
  >
  passwordValidationError =
      ZorphyField<
        ResetPasswordResultPasswordValidationError,
        PasswordValidationError
      >(
        name: 'passwordValidationError',
        jsonKey: 'passwordValidationError',
        pointer: ResetPasswordResultPasswordValidationError
            .passwordValidationErrorPointer,
        get: _getPasswordValidationError,
        set: _setPasswordValidationError,
      );

  static final List<
    ZorphyField<ResetPasswordResultPasswordValidationError, Object?>
  >
  all = List.unmodifiable([passwordValidationError.asObject]);

  static PasswordValidationError _getPasswordValidationError(
    ResetPasswordResultPasswordValidationError root,
  ) => root.passwordValidationError;

  static ResetPasswordResultPasswordValidationError _setPasswordValidationError(
    ResetPasswordResultPasswordValidationError root,
    PasswordValidationError value,
  ) => root.copyWith(passwordValidationError: value);
}

/// The reflection-free value descriptor for [ResetPasswordResultCurrentUser] (arrrrny/zorphy#1167).
final class _ResetPasswordResultCurrentUserDescriptor
    implements ZorphyValueDescriptor<ResetPasswordResultCurrentUser> {
  const _ResetPasswordResultCurrentUserDescriptor._();

  static final List<
    ZorphyDescriptorField<ResetPasswordResultCurrentUser, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<ResetPasswordResultCurrentUser, Object?>(
      'currentUser',
      (entity) => entity.currentUser,
      (entity, value) => entity.copyWith(currentUser: value as CurrentUser),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ResetPasswordResultCurrentUser.currentUserPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ResetPasswordResultCurrentUser.currentUserPointer,
  ];

  String get typeName {
    return 'ResetPasswordResultCurrentUser';
  }

  List<ZorphyDescriptorField<ResetPasswordResultCurrentUser, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<ResetPasswordResultCurrentUser, Object?>(
        'currentUser',
        (entity) => entity.currentUser,
        (entity, value) => entity.copyWith(currentUser: value as CurrentUser),
      ),
    ];
  }

  Map<String, Object?> toWire(ResetPasswordResultCurrentUser entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ResetPasswordResultCurrentUser> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ResetPasswordResultCurrentUser.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ResetPasswordResultCurrentUser, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<ResetPasswordResultCurrentUser, Object?>?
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

/// The reflection-free value descriptor for [ResetPasswordResultNativeAuthStrategyError] (arrrrny/zorphy#1167).
final class _ResetPasswordResultNativeAuthStrategyErrorDescriptor
    implements
        ZorphyValueDescriptor<ResetPasswordResultNativeAuthStrategyError> {
  const _ResetPasswordResultNativeAuthStrategyErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<ResetPasswordResultNativeAuthStrategyError, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<ResetPasswordResultNativeAuthStrategyError, Object?>(
      'nativeAuthStrategyError',
      (entity) => entity.nativeAuthStrategyError,
      (entity, value) => entity.copyWith(
        nativeAuthStrategyError: value as NativeAuthStrategyError,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ResetPasswordResultNativeAuthStrategyError.nativeAuthStrategyErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ResetPasswordResultNativeAuthStrategyError.nativeAuthStrategyErrorPointer,
  ];

  String get typeName {
    return 'ResetPasswordResultNativeAuthStrategyError';
  }

  List<
    ZorphyDescriptorField<ResetPasswordResultNativeAuthStrategyError, Object?>
  >
  get fields {
    return [
      ZorphyDescriptorField<
        ResetPasswordResultNativeAuthStrategyError,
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
    ResetPasswordResultNativeAuthStrategyError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ResetPasswordResultNativeAuthStrategyError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ResetPasswordResultNativeAuthStrategyError.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ResetPasswordResultNativeAuthStrategyError, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    ResetPasswordResultNativeAuthStrategyError,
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

/// The reflection-free value descriptor for [ResetPasswordResultNotVerifiedError] (arrrrny/zorphy#1167).
final class _ResetPasswordResultNotVerifiedErrorDescriptor
    implements ZorphyValueDescriptor<ResetPasswordResultNotVerifiedError> {
  const _ResetPasswordResultNotVerifiedErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<ResetPasswordResultNotVerifiedError, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<ResetPasswordResultNotVerifiedError, Object?>(
      'notVerifiedError',
      (entity) => entity.notVerifiedError,
      (entity, value) =>
          entity.copyWith(notVerifiedError: value as NotVerifiedError),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ResetPasswordResultNotVerifiedError.notVerifiedErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ResetPasswordResultNotVerifiedError.notVerifiedErrorPointer,
  ];

  String get typeName {
    return 'ResetPasswordResultNotVerifiedError';
  }

  List<ZorphyDescriptorField<ResetPasswordResultNotVerifiedError, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<ResetPasswordResultNotVerifiedError, Object?>(
        'notVerifiedError',
        (entity) => entity.notVerifiedError,
        (entity, value) =>
            entity.copyWith(notVerifiedError: value as NotVerifiedError),
      ),
    ];
  }

  Map<String, Object?> toWire(ResetPasswordResultNotVerifiedError entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ResetPasswordResultNotVerifiedError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ResetPasswordResultNotVerifiedError.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ResetPasswordResultNotVerifiedError, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<ResetPasswordResultNotVerifiedError, Object?>?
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

/// The reflection-free value descriptor for [ResetPasswordResultPasswordResetTokenExpiredError] (arrrrny/zorphy#1167).
final class _ResetPasswordResultPasswordResetTokenExpiredErrorDescriptor
    implements
        ZorphyValueDescriptor<
          ResetPasswordResultPasswordResetTokenExpiredError
        > {
  const _ResetPasswordResultPasswordResetTokenExpiredErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<
      ResetPasswordResultPasswordResetTokenExpiredError,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      ResetPasswordResultPasswordResetTokenExpiredError,
      Object?
    >(
      'passwordResetTokenExpiredError',
      (entity) => entity.passwordResetTokenExpiredError,
      (entity, value) => entity.copyWith(
        passwordResetTokenExpiredError: value as PasswordResetTokenExpiredError,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ResetPasswordResultPasswordResetTokenExpiredError
        .passwordResetTokenExpiredErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ResetPasswordResultPasswordResetTokenExpiredError
        .passwordResetTokenExpiredErrorPointer,
  ];

  String get typeName {
    return 'ResetPasswordResultPasswordResetTokenExpiredError';
  }

  List<
    ZorphyDescriptorField<
      ResetPasswordResultPasswordResetTokenExpiredError,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        ResetPasswordResultPasswordResetTokenExpiredError,
        Object?
      >(
        'passwordResetTokenExpiredError',
        (entity) => entity.passwordResetTokenExpiredError,
        (entity, value) => entity.copyWith(
          passwordResetTokenExpiredError:
              value as PasswordResetTokenExpiredError,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    ResetPasswordResultPasswordResetTokenExpiredError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ResetPasswordResultPasswordResetTokenExpiredError>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ResetPasswordResultPasswordResetTokenExpiredError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    ResetPasswordResultPasswordResetTokenExpiredError,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    ResetPasswordResultPasswordResetTokenExpiredError,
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

/// The reflection-free value descriptor for [ResetPasswordResultPasswordResetTokenInvalidError] (arrrrny/zorphy#1167).
final class _ResetPasswordResultPasswordResetTokenInvalidErrorDescriptor
    implements
        ZorphyValueDescriptor<
          ResetPasswordResultPasswordResetTokenInvalidError
        > {
  const _ResetPasswordResultPasswordResetTokenInvalidErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<
      ResetPasswordResultPasswordResetTokenInvalidError,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      ResetPasswordResultPasswordResetTokenInvalidError,
      Object?
    >(
      'passwordResetTokenInvalidError',
      (entity) => entity.passwordResetTokenInvalidError,
      (entity, value) => entity.copyWith(
        passwordResetTokenInvalidError: value as PasswordResetTokenInvalidError,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ResetPasswordResultPasswordResetTokenInvalidError
        .passwordResetTokenInvalidErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ResetPasswordResultPasswordResetTokenInvalidError
        .passwordResetTokenInvalidErrorPointer,
  ];

  String get typeName {
    return 'ResetPasswordResultPasswordResetTokenInvalidError';
  }

  List<
    ZorphyDescriptorField<
      ResetPasswordResultPasswordResetTokenInvalidError,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        ResetPasswordResultPasswordResetTokenInvalidError,
        Object?
      >(
        'passwordResetTokenInvalidError',
        (entity) => entity.passwordResetTokenInvalidError,
        (entity, value) => entity.copyWith(
          passwordResetTokenInvalidError:
              value as PasswordResetTokenInvalidError,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    ResetPasswordResultPasswordResetTokenInvalidError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ResetPasswordResultPasswordResetTokenInvalidError>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ResetPasswordResultPasswordResetTokenInvalidError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    ResetPasswordResultPasswordResetTokenInvalidError,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    ResetPasswordResultPasswordResetTokenInvalidError,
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

/// The reflection-free value descriptor for [ResetPasswordResultPasswordValidationError] (arrrrny/zorphy#1167).
final class _ResetPasswordResultPasswordValidationErrorDescriptor
    implements
        ZorphyValueDescriptor<ResetPasswordResultPasswordValidationError> {
  const _ResetPasswordResultPasswordValidationErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<ResetPasswordResultPasswordValidationError, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<ResetPasswordResultPasswordValidationError, Object?>(
      'passwordValidationError',
      (entity) => entity.passwordValidationError,
      (entity, value) => entity.copyWith(
        passwordValidationError: value as PasswordValidationError,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ResetPasswordResultPasswordValidationError.passwordValidationErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ResetPasswordResultPasswordValidationError.passwordValidationErrorPointer,
  ];

  String get typeName {
    return 'ResetPasswordResultPasswordValidationError';
  }

  List<
    ZorphyDescriptorField<ResetPasswordResultPasswordValidationError, Object?>
  >
  get fields {
    return [
      ZorphyDescriptorField<
        ResetPasswordResultPasswordValidationError,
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
    ResetPasswordResultPasswordValidationError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ResetPasswordResultPasswordValidationError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ResetPasswordResultPasswordValidationError.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ResetPasswordResultPasswordValidationError, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    ResetPasswordResultPasswordValidationError,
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

/// The reflection-free value descriptor for [ResetPasswordResult] (arrrrny/zorphy#1167).
final class _ResetPasswordResultDescriptor
    implements ZorphyValueDescriptor<ResetPasswordResult> {
  const _ResetPasswordResultDescriptor._();

  static final List<ZorphyDescriptorField<ResetPasswordResult, Object?>>
  _descriptorAllFields = [];

  static final List<String> _descriptorPointers = [];

  static final List<String> _descriptorWirePointers = [];

  String get typeName {
    return 'ResetPasswordResult';
  }

  List<ZorphyDescriptorField<ResetPasswordResult, Object?>> get fields {
    return [];
  }

  Map<String, Object?> toWire(ResetPasswordResult entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ResetPasswordResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ResetPasswordResult.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ResetPasswordResult, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<ResetPasswordResult, Object?>?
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

extension ResetPasswordResultWhenE on ResetPasswordResult {
  T when<T>({
    required T Function(ResetPasswordResultCurrentUser)
    resetPasswordResultCurrentUser,
    required T Function(ResetPasswordResultNativeAuthStrategyError)
    resetPasswordResultNativeAuthStrategyError,
    required T Function(ResetPasswordResultNotVerifiedError)
    resetPasswordResultNotVerifiedError,
    required T Function(ResetPasswordResultPasswordResetTokenExpiredError)
    resetPasswordResultPasswordResetTokenExpiredError,
    required T Function(ResetPasswordResultPasswordResetTokenInvalidError)
    resetPasswordResultPasswordResetTokenInvalidError,
    required T Function(ResetPasswordResultPasswordValidationError)
    resetPasswordResultPasswordValidationError,
  }) {
    return switch (this) {
      ResetPasswordResultCurrentUser value => resetPasswordResultCurrentUser(
        value,
      ),
      ResetPasswordResultNativeAuthStrategyError value =>
        resetPasswordResultNativeAuthStrategyError(value),
      ResetPasswordResultNotVerifiedError value =>
        resetPasswordResultNotVerifiedError(value),
      ResetPasswordResultPasswordResetTokenExpiredError value =>
        resetPasswordResultPasswordResetTokenExpiredError(value),
      ResetPasswordResultPasswordResetTokenInvalidError value =>
        resetPasswordResultPasswordResetTokenInvalidError(value),
      ResetPasswordResultPasswordValidationError value =>
        resetPasswordResultPasswordValidationError(value),
    };
  }

  T maybeWhen<T>({
    T Function(ResetPasswordResultCurrentUser)? resetPasswordResultCurrentUser,
    T Function(ResetPasswordResultNativeAuthStrategyError)?
    resetPasswordResultNativeAuthStrategyError,
    T Function(ResetPasswordResultNotVerifiedError)?
    resetPasswordResultNotVerifiedError,
    T Function(ResetPasswordResultPasswordResetTokenExpiredError)?
    resetPasswordResultPasswordResetTokenExpiredError,
    T Function(ResetPasswordResultPasswordResetTokenInvalidError)?
    resetPasswordResultPasswordResetTokenInvalidError,
    T Function(ResetPasswordResultPasswordValidationError)?
    resetPasswordResultPasswordValidationError,
    required T Function() orElse,
  }) {
    final self = this;
    if (self is ResetPasswordResultCurrentUser) {
      final callback = resetPasswordResultCurrentUser;
      return callback == null ? orElse() : callback(self);
    }
    if (self is ResetPasswordResultNativeAuthStrategyError) {
      final callback = resetPasswordResultNativeAuthStrategyError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is ResetPasswordResultNotVerifiedError) {
      final callback = resetPasswordResultNotVerifiedError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is ResetPasswordResultPasswordResetTokenExpiredError) {
      final callback = resetPasswordResultPasswordResetTokenExpiredError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is ResetPasswordResultPasswordResetTokenInvalidError) {
      final callback = resetPasswordResultPasswordResetTokenInvalidError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is ResetPasswordResultPasswordValidationError) {
      final callback = resetPasswordResultPasswordValidationError;
      return callback == null ? orElse() : callback(self);
    }
    return orElse();
  }
}

extension ResetPasswordResultCurrentUserMorphing
    on ResetPasswordResultCurrentUser {
  ResetPasswordResultNativeAuthStrategyError
  changeToResetPasswordResultNativeAuthStrategyError({
    required NativeAuthStrategyError nativeAuthStrategyError,
  }) {
    return ResetPasswordResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: nativeAuthStrategyError,
    );
  }

  ResetPasswordResultNotVerifiedError
  changeToResetPasswordResultNotVerifiedError({
    required NotVerifiedError notVerifiedError,
  }) {
    return ResetPasswordResultNotVerifiedError.fromTrusted(
      notVerifiedError: notVerifiedError,
    );
  }

  ResetPasswordResultPasswordResetTokenExpiredError
  changeToResetPasswordResultPasswordResetTokenExpiredError({
    required PasswordResetTokenExpiredError passwordResetTokenExpiredError,
  }) {
    return ResetPasswordResultPasswordResetTokenExpiredError.fromTrusted(
      passwordResetTokenExpiredError: passwordResetTokenExpiredError,
    );
  }

  ResetPasswordResultPasswordResetTokenInvalidError
  changeToResetPasswordResultPasswordResetTokenInvalidError({
    required PasswordResetTokenInvalidError passwordResetTokenInvalidError,
  }) {
    return ResetPasswordResultPasswordResetTokenInvalidError.fromTrusted(
      passwordResetTokenInvalidError: passwordResetTokenInvalidError,
    );
  }

  ResetPasswordResultPasswordValidationError
  changeToResetPasswordResultPasswordValidationError({
    required PasswordValidationError passwordValidationError,
  }) {
    return ResetPasswordResultPasswordValidationError.fromTrusted(
      passwordValidationError: passwordValidationError,
    );
  }
}

extension ResetPasswordResultNativeAuthStrategyErrorMorphing
    on ResetPasswordResultNativeAuthStrategyError {
  ResetPasswordResultCurrentUser changeToResetPasswordResultCurrentUser({
    required CurrentUser currentUser,
  }) {
    return ResetPasswordResultCurrentUser.fromTrusted(currentUser: currentUser);
  }

  ResetPasswordResultNotVerifiedError
  changeToResetPasswordResultNotVerifiedError({
    required NotVerifiedError notVerifiedError,
  }) {
    return ResetPasswordResultNotVerifiedError.fromTrusted(
      notVerifiedError: notVerifiedError,
    );
  }

  ResetPasswordResultPasswordResetTokenExpiredError
  changeToResetPasswordResultPasswordResetTokenExpiredError({
    required PasswordResetTokenExpiredError passwordResetTokenExpiredError,
  }) {
    return ResetPasswordResultPasswordResetTokenExpiredError.fromTrusted(
      passwordResetTokenExpiredError: passwordResetTokenExpiredError,
    );
  }

  ResetPasswordResultPasswordResetTokenInvalidError
  changeToResetPasswordResultPasswordResetTokenInvalidError({
    required PasswordResetTokenInvalidError passwordResetTokenInvalidError,
  }) {
    return ResetPasswordResultPasswordResetTokenInvalidError.fromTrusted(
      passwordResetTokenInvalidError: passwordResetTokenInvalidError,
    );
  }

  ResetPasswordResultPasswordValidationError
  changeToResetPasswordResultPasswordValidationError({
    required PasswordValidationError passwordValidationError,
  }) {
    return ResetPasswordResultPasswordValidationError.fromTrusted(
      passwordValidationError: passwordValidationError,
    );
  }
}

extension ResetPasswordResultNotVerifiedErrorMorphing
    on ResetPasswordResultNotVerifiedError {
  ResetPasswordResultCurrentUser changeToResetPasswordResultCurrentUser({
    required CurrentUser currentUser,
  }) {
    return ResetPasswordResultCurrentUser.fromTrusted(currentUser: currentUser);
  }

  ResetPasswordResultNativeAuthStrategyError
  changeToResetPasswordResultNativeAuthStrategyError({
    required NativeAuthStrategyError nativeAuthStrategyError,
  }) {
    return ResetPasswordResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: nativeAuthStrategyError,
    );
  }

  ResetPasswordResultPasswordResetTokenExpiredError
  changeToResetPasswordResultPasswordResetTokenExpiredError({
    required PasswordResetTokenExpiredError passwordResetTokenExpiredError,
  }) {
    return ResetPasswordResultPasswordResetTokenExpiredError.fromTrusted(
      passwordResetTokenExpiredError: passwordResetTokenExpiredError,
    );
  }

  ResetPasswordResultPasswordResetTokenInvalidError
  changeToResetPasswordResultPasswordResetTokenInvalidError({
    required PasswordResetTokenInvalidError passwordResetTokenInvalidError,
  }) {
    return ResetPasswordResultPasswordResetTokenInvalidError.fromTrusted(
      passwordResetTokenInvalidError: passwordResetTokenInvalidError,
    );
  }

  ResetPasswordResultPasswordValidationError
  changeToResetPasswordResultPasswordValidationError({
    required PasswordValidationError passwordValidationError,
  }) {
    return ResetPasswordResultPasswordValidationError.fromTrusted(
      passwordValidationError: passwordValidationError,
    );
  }
}

extension ResetPasswordResultPasswordResetTokenExpiredErrorMorphing
    on ResetPasswordResultPasswordResetTokenExpiredError {
  ResetPasswordResultCurrentUser changeToResetPasswordResultCurrentUser({
    required CurrentUser currentUser,
  }) {
    return ResetPasswordResultCurrentUser.fromTrusted(currentUser: currentUser);
  }

  ResetPasswordResultNativeAuthStrategyError
  changeToResetPasswordResultNativeAuthStrategyError({
    required NativeAuthStrategyError nativeAuthStrategyError,
  }) {
    return ResetPasswordResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: nativeAuthStrategyError,
    );
  }

  ResetPasswordResultNotVerifiedError
  changeToResetPasswordResultNotVerifiedError({
    required NotVerifiedError notVerifiedError,
  }) {
    return ResetPasswordResultNotVerifiedError.fromTrusted(
      notVerifiedError: notVerifiedError,
    );
  }

  ResetPasswordResultPasswordResetTokenInvalidError
  changeToResetPasswordResultPasswordResetTokenInvalidError({
    required PasswordResetTokenInvalidError passwordResetTokenInvalidError,
  }) {
    return ResetPasswordResultPasswordResetTokenInvalidError.fromTrusted(
      passwordResetTokenInvalidError: passwordResetTokenInvalidError,
    );
  }

  ResetPasswordResultPasswordValidationError
  changeToResetPasswordResultPasswordValidationError({
    required PasswordValidationError passwordValidationError,
  }) {
    return ResetPasswordResultPasswordValidationError.fromTrusted(
      passwordValidationError: passwordValidationError,
    );
  }
}

extension ResetPasswordResultPasswordResetTokenInvalidErrorMorphing
    on ResetPasswordResultPasswordResetTokenInvalidError {
  ResetPasswordResultCurrentUser changeToResetPasswordResultCurrentUser({
    required CurrentUser currentUser,
  }) {
    return ResetPasswordResultCurrentUser.fromTrusted(currentUser: currentUser);
  }

  ResetPasswordResultNativeAuthStrategyError
  changeToResetPasswordResultNativeAuthStrategyError({
    required NativeAuthStrategyError nativeAuthStrategyError,
  }) {
    return ResetPasswordResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: nativeAuthStrategyError,
    );
  }

  ResetPasswordResultNotVerifiedError
  changeToResetPasswordResultNotVerifiedError({
    required NotVerifiedError notVerifiedError,
  }) {
    return ResetPasswordResultNotVerifiedError.fromTrusted(
      notVerifiedError: notVerifiedError,
    );
  }

  ResetPasswordResultPasswordResetTokenExpiredError
  changeToResetPasswordResultPasswordResetTokenExpiredError({
    required PasswordResetTokenExpiredError passwordResetTokenExpiredError,
  }) {
    return ResetPasswordResultPasswordResetTokenExpiredError.fromTrusted(
      passwordResetTokenExpiredError: passwordResetTokenExpiredError,
    );
  }

  ResetPasswordResultPasswordValidationError
  changeToResetPasswordResultPasswordValidationError({
    required PasswordValidationError passwordValidationError,
  }) {
    return ResetPasswordResultPasswordValidationError.fromTrusted(
      passwordValidationError: passwordValidationError,
    );
  }
}

extension ResetPasswordResultPasswordValidationErrorMorphing
    on ResetPasswordResultPasswordValidationError {
  ResetPasswordResultCurrentUser changeToResetPasswordResultCurrentUser({
    required CurrentUser currentUser,
  }) {
    return ResetPasswordResultCurrentUser.fromTrusted(currentUser: currentUser);
  }

  ResetPasswordResultNativeAuthStrategyError
  changeToResetPasswordResultNativeAuthStrategyError({
    required NativeAuthStrategyError nativeAuthStrategyError,
  }) {
    return ResetPasswordResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: nativeAuthStrategyError,
    );
  }

  ResetPasswordResultNotVerifiedError
  changeToResetPasswordResultNotVerifiedError({
    required NotVerifiedError notVerifiedError,
  }) {
    return ResetPasswordResultNotVerifiedError.fromTrusted(
      notVerifiedError: notVerifiedError,
    );
  }

  ResetPasswordResultPasswordResetTokenExpiredError
  changeToResetPasswordResultPasswordResetTokenExpiredError({
    required PasswordResetTokenExpiredError passwordResetTokenExpiredError,
  }) {
    return ResetPasswordResultPasswordResetTokenExpiredError.fromTrusted(
      passwordResetTokenExpiredError: passwordResetTokenExpiredError,
    );
  }

  ResetPasswordResultPasswordResetTokenInvalidError
  changeToResetPasswordResultPasswordResetTokenInvalidError({
    required PasswordResetTokenInvalidError passwordResetTokenInvalidError,
  }) {
    return ResetPasswordResultPasswordResetTokenInvalidError.fromTrusted(
      passwordResetTokenInvalidError: passwordResetTokenInvalidError,
    );
  }
}

final class ResetPasswordResultWireCodecs {
  ResetPasswordResultWireCodecs._();

  static final ZorphyWireCodecTable<ResetPasswordResult>
  table = ZorphyWireCodecTable<ResetPasswordResult>(<
    ZorphyWireCodecEntry<ResetPasswordResult>
  >[
    ZorphyWireCodecEntry<ResetPasswordResult>(
      typeName: 'reset_password_result_current_user',
      matches: (Object? value) => value is ResetPasswordResultCurrentUser,
      encode: (ResetPasswordResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          ResetPasswordResultCurrentUser.fromWire(wire).valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              ResetPasswordResultCurrentUser.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<ResetPasswordResult>(
      typeName: 'reset_password_result_native_auth_strategy_error',
      matches: (Object? value) =>
          value is ResetPasswordResultNativeAuthStrategyError,
      encode: (ResetPasswordResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          ResetPasswordResultNativeAuthStrategyError.fromWire(wire).valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              ResetPasswordResultNativeAuthStrategyError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<ResetPasswordResult>(
      typeName: 'reset_password_result_not_verified_error',
      matches: (Object? value) => value is ResetPasswordResultNotVerifiedError,
      encode: (ResetPasswordResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          ResetPasswordResultNotVerifiedError.fromWire(wire).valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              ResetPasswordResultNotVerifiedError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<ResetPasswordResult>(
      typeName: 'reset_password_result_password_reset_token_expired_error',
      matches: (Object? value) =>
          value is ResetPasswordResultPasswordResetTokenExpiredError,
      encode: (ResetPasswordResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          ResetPasswordResultPasswordResetTokenExpiredError.fromWire(wire)
              .valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              ResetPasswordResultPasswordResetTokenExpiredError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<ResetPasswordResult>(
      typeName: 'reset_password_result_password_reset_token_invalid_error',
      matches: (Object? value) =>
          value is ResetPasswordResultPasswordResetTokenInvalidError,
      encode: (ResetPasswordResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          ResetPasswordResultPasswordResetTokenInvalidError.fromWire(wire)
              .valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              ResetPasswordResultPasswordResetTokenInvalidError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<ResetPasswordResult>(
      typeName: 'reset_password_result_password_validation_error',
      matches: (Object? value) =>
          value is ResetPasswordResultPasswordValidationError,
      encode: (ResetPasswordResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          ResetPasswordResultPasswordValidationError.fromWire(wire).valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              ResetPasswordResultPasswordValidationError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
  ]);
}
