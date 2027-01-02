// dart format width=80
part of 'native_authentication_result.dart';

// ignore_for_file: type=lint
sealed class NativeAuthenticationResult
    implements
        ZorphyUnionBase,
        ZorphyBoundedWireEncodable,
        NativeAuthenticationResultGraphqlWire {
  const NativeAuthenticationResult();

  static const ZorphyValueDescriptor<NativeAuthenticationResult> descriptor =
      _NativeAuthenticationResultDescriptor._();

  static const String currentUserPointer = '/currentUser';

  static const String invalidCredentialsErrorPointer =
      '/invalidCredentialsError';

  static const String nativeAuthStrategyErrorPointer =
      '/nativeAuthStrategyError';

  static const String notVerifiedErrorPointer = '/notVerifiedError';

  static ZorphyBoundaryResult<NativeAuthenticationResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final Object? tag = raw['kind'];
    if (tag is String) {
      switch (tag) {
        case 'native_authentication_result_current_user':
          return NativeAuthenticationResultCurrentUser.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<NativeAuthenticationResult>>(
            (value) => BoundaryOk<NativeAuthenticationResult>(value),
            (error) => BoundaryErr<NativeAuthenticationResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'native_authentication_result_invalid_credentials_error':
          return NativeAuthenticationResultInvalidCredentialsError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<NativeAuthenticationResult>>(
            (value) => BoundaryOk<NativeAuthenticationResult>(value),
            (error) => BoundaryErr<NativeAuthenticationResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'native_authentication_result_native_auth_strategy_error':
          return NativeAuthenticationResultNativeAuthStrategyError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<NativeAuthenticationResult>>(
            (value) => BoundaryOk<NativeAuthenticationResult>(value),
            (error) => BoundaryErr<NativeAuthenticationResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'native_authentication_result_not_verified_error':
          return NativeAuthenticationResultNotVerifiedError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<NativeAuthenticationResult>>(
            (value) => BoundaryOk<NativeAuthenticationResult>(value),
            (error) => BoundaryErr<NativeAuthenticationResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
      }
    }
    return BoundaryErr<NativeAuthenticationResult>(
      targetType: 'NativeAuthenticationResult',
      violations: <FieldViolation>[
        FieldViolation(
          path: '/kind',
          expected: 'String (one of: native_authentication_result_current_user, native_authentication_result_invalid_credentials_error, native_authentication_result_native_auth_strategy_error, native_authentication_result_not_verified_error)',
          actual: _boundaryDescribe(tag),
        ),
      ],
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64});
  static ZorphyBoundaryResult<NativeAuthenticationResult> fromJson(
    Map<String, dynamic> json,
  ) {
    return NativeAuthenticationResult.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [NativeAuthenticationResult].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<NativeAuthenticationResult, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      currentUserPointer => ZorphyLens<NativeAuthenticationResult, Object?>(
        path: currentUserPointer,
        get: (root) => switch (root) {
          NativeAuthenticationResultCurrentUser _node => _node.currentUser,
          _ => null,
        },
        set: (root, value) => switch (root) {
          NativeAuthenticationResultCurrentUser _node => _node.copyWith(
            currentUser: value as CurrentUser,
          ),
          _ => root,
        },
      ),
      invalidCredentialsErrorPointer =>
        ZorphyLens<NativeAuthenticationResult, Object?>(
          path: invalidCredentialsErrorPointer,
          get: (root) => switch (root) {
            NativeAuthenticationResultInvalidCredentialsError _node =>
              _node.invalidCredentialsError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            NativeAuthenticationResultInvalidCredentialsError _node =>
              _node.copyWith(
                invalidCredentialsError: value as InvalidCredentialsError,
              ),
            _ => root,
          },
        ),
      nativeAuthStrategyErrorPointer =>
        ZorphyLens<NativeAuthenticationResult, Object?>(
          path: nativeAuthStrategyErrorPointer,
          get: (root) => switch (root) {
            NativeAuthenticationResultNativeAuthStrategyError _node =>
              _node.nativeAuthStrategyError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            NativeAuthenticationResultNativeAuthStrategyError _node =>
              _node.copyWith(
                nativeAuthStrategyError: value as NativeAuthStrategyError,
              ),
            _ => root,
          },
        ),
      notVerifiedErrorPointer =>
        ZorphyLens<NativeAuthenticationResult, Object?>(
          path: notVerifiedErrorPointer,
          get: (root) => switch (root) {
            NativeAuthenticationResultNotVerifiedError _node =>
              _node.notVerifiedError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            NativeAuthenticationResultNotVerifiedError _node => _node.copyWith(
              notVerifiedError: value as NotVerifiedError,
            ),
            _ => root,
          },
        ),
      _ => null,
    };
  }
}

final class NativeAuthenticationResultCurrentUser
    extends NativeAuthenticationResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const NativeAuthenticationResultCurrentUser.fromTrusted({
    required this.currentUser,
  });

  final CurrentUser currentUser;

  static const NativeAuthenticationResultCurrentUserLenses lenses =
      NativeAuthenticationResultCurrentUserLenses();

  static const ZorphyValueDescriptor<NativeAuthenticationResultCurrentUser>
  descriptor = _NativeAuthenticationResultCurrentUserDescriptor._();

  static const String currentUserPointer = '/currentUser';

  NativeAuthenticationResultCurrentUserCopyWith get copyWith =>
      _NativeAuthenticationResultCurrentUserCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NativeAuthenticationResultCurrentUser &&
        this.currentUser == other.currentUser;
  }

  @override
  int get hashCode => Object.hashAll([currentUser]);

  @override
  String toString() =>
      'NativeAuthenticationResultCurrentUser(currentUser: ${currentUser})';

  static ZorphyBoundaryResult<NativeAuthenticationResultCurrentUser> fromWire(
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
      return BoundaryErr<NativeAuthenticationResultCurrentUser>(
        targetType: 'NativeAuthenticationResultCurrentUser',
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
      return BoundaryErr<NativeAuthenticationResultCurrentUser>(
        targetType: 'NativeAuthenticationResultCurrentUser',
        violations: violations,
      );
    }
    return BoundaryOk<NativeAuthenticationResultCurrentUser>(
      NativeAuthenticationResultCurrentUser.fromTrusted(
        currentUser: _currentUser!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding NativeAuthenticationResultCurrentUser',
      );
    }
    final map = <String, Object?>{
      'kind': 'native_authentication_result_current_user',
    };
    map['currentUser'] = this.currentUser.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<NativeAuthenticationResultCurrentUser> fromJson(
    Map<String, dynamic> json,
  ) {
    return NativeAuthenticationResultCurrentUser.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [NativeAuthenticationResultCurrentUser].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<NativeAuthenticationResultCurrentUser, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      currentUserPointer =>
        ZorphyLens<NativeAuthenticationResultCurrentUser, Object?>(
          path: currentUserPointer,
          get: (root) => root.currentUser,
          set: (root, value) =>
              root.copyWith(currentUser: value as CurrentUser),
        ),
      _ => null,
    };
  }
}

abstract interface class NativeAuthenticationResultCurrentUserCopyWith {
  NativeAuthenticationResultCurrentUser call({CurrentUser? currentUser});
}

final class _NativeAuthenticationResultCurrentUserCopyWith
    implements NativeAuthenticationResultCurrentUserCopyWith {
  const _NativeAuthenticationResultCurrentUserCopyWith(this._value);

  final NativeAuthenticationResultCurrentUser _value;

  @override
  NativeAuthenticationResultCurrentUser call({Object? currentUser}) {
    _value;
    return NativeAuthenticationResultCurrentUser.fromTrusted(
      currentUser: currentUser == null
          ? _value.currentUser
          : currentUser as CurrentUser,
    );
  }
}

final class NativeAuthenticationResultInvalidCredentialsError
    extends NativeAuthenticationResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const NativeAuthenticationResultInvalidCredentialsError.fromTrusted({
    required this.invalidCredentialsError,
  });

  final InvalidCredentialsError invalidCredentialsError;

  static const NativeAuthenticationResultInvalidCredentialsErrorLenses lenses =
      NativeAuthenticationResultInvalidCredentialsErrorLenses();

  static const ZorphyValueDescriptor<
    NativeAuthenticationResultInvalidCredentialsError
  >
  descriptor = _NativeAuthenticationResultInvalidCredentialsErrorDescriptor._();

  static const String invalidCredentialsErrorPointer =
      '/invalidCredentialsError';

  NativeAuthenticationResultInvalidCredentialsErrorCopyWith get copyWith =>
      _NativeAuthenticationResultInvalidCredentialsErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NativeAuthenticationResultInvalidCredentialsError &&
        this.invalidCredentialsError == other.invalidCredentialsError;
  }

  @override
  int get hashCode => Object.hashAll([invalidCredentialsError]);

  @override
  String toString() =>
      'NativeAuthenticationResultInvalidCredentialsError(invalidCredentialsError: ${invalidCredentialsError})';

  static ZorphyBoundaryResult<NativeAuthenticationResultInvalidCredentialsError>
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
      return BoundaryErr<NativeAuthenticationResultInvalidCredentialsError>(
        targetType: 'NativeAuthenticationResultInvalidCredentialsError',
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
      return BoundaryErr<NativeAuthenticationResultInvalidCredentialsError>(
        targetType: 'NativeAuthenticationResultInvalidCredentialsError',
        violations: violations,
      );
    }
    return BoundaryOk<NativeAuthenticationResultInvalidCredentialsError>(
      NativeAuthenticationResultInvalidCredentialsError.fromTrusted(
        invalidCredentialsError: _invalidCredentialsError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding NativeAuthenticationResultInvalidCredentialsError',
      );
    }
    final map = <String, Object?>{
      'kind': 'native_authentication_result_invalid_credentials_error',
    };
    map['invalidCredentialsError'] = this.invalidCredentialsError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<NativeAuthenticationResultInvalidCredentialsError>
  fromJson(Map<String, dynamic> json) {
    return NativeAuthenticationResultInvalidCredentialsError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [NativeAuthenticationResultInvalidCredentialsError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<NativeAuthenticationResultInvalidCredentialsError, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      invalidCredentialsErrorPointer =>
        ZorphyLens<NativeAuthenticationResultInvalidCredentialsError, Object?>(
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

abstract interface class NativeAuthenticationResultInvalidCredentialsErrorCopyWith {
  NativeAuthenticationResultInvalidCredentialsError call({
    InvalidCredentialsError? invalidCredentialsError,
  });
}

final class _NativeAuthenticationResultInvalidCredentialsErrorCopyWith
    implements NativeAuthenticationResultInvalidCredentialsErrorCopyWith {
  const _NativeAuthenticationResultInvalidCredentialsErrorCopyWith(this._value);

  final NativeAuthenticationResultInvalidCredentialsError _value;

  @override
  NativeAuthenticationResultInvalidCredentialsError call({
    Object? invalidCredentialsError,
  }) {
    _value;
    return NativeAuthenticationResultInvalidCredentialsError.fromTrusted(
      invalidCredentialsError: invalidCredentialsError == null
          ? _value.invalidCredentialsError
          : invalidCredentialsError as InvalidCredentialsError,
    );
  }
}

final class NativeAuthenticationResultNativeAuthStrategyError
    extends NativeAuthenticationResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const NativeAuthenticationResultNativeAuthStrategyError.fromTrusted({
    required this.nativeAuthStrategyError,
  });

  final NativeAuthStrategyError nativeAuthStrategyError;

  static const NativeAuthenticationResultNativeAuthStrategyErrorLenses lenses =
      NativeAuthenticationResultNativeAuthStrategyErrorLenses();

  static const ZorphyValueDescriptor<
    NativeAuthenticationResultNativeAuthStrategyError
  >
  descriptor = _NativeAuthenticationResultNativeAuthStrategyErrorDescriptor._();

  static const String nativeAuthStrategyErrorPointer =
      '/nativeAuthStrategyError';

  NativeAuthenticationResultNativeAuthStrategyErrorCopyWith get copyWith =>
      _NativeAuthenticationResultNativeAuthStrategyErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NativeAuthenticationResultNativeAuthStrategyError &&
        this.nativeAuthStrategyError == other.nativeAuthStrategyError;
  }

  @override
  int get hashCode => Object.hashAll([nativeAuthStrategyError]);

  @override
  String toString() =>
      'NativeAuthenticationResultNativeAuthStrategyError(nativeAuthStrategyError: ${nativeAuthStrategyError})';

  static ZorphyBoundaryResult<NativeAuthenticationResultNativeAuthStrategyError>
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
      return BoundaryErr<NativeAuthenticationResultNativeAuthStrategyError>(
        targetType: 'NativeAuthenticationResultNativeAuthStrategyError',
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
      return BoundaryErr<NativeAuthenticationResultNativeAuthStrategyError>(
        targetType: 'NativeAuthenticationResultNativeAuthStrategyError',
        violations: violations,
      );
    }
    return BoundaryOk<NativeAuthenticationResultNativeAuthStrategyError>(
      NativeAuthenticationResultNativeAuthStrategyError.fromTrusted(
        nativeAuthStrategyError: _nativeAuthStrategyError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding NativeAuthenticationResultNativeAuthStrategyError',
      );
    }
    final map = <String, Object?>{
      'kind': 'native_authentication_result_native_auth_strategy_error',
    };
    map['nativeAuthStrategyError'] = this.nativeAuthStrategyError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<NativeAuthenticationResultNativeAuthStrategyError>
  fromJson(Map<String, dynamic> json) {
    return NativeAuthenticationResultNativeAuthStrategyError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [NativeAuthenticationResultNativeAuthStrategyError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<NativeAuthenticationResultNativeAuthStrategyError, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      nativeAuthStrategyErrorPointer =>
        ZorphyLens<NativeAuthenticationResultNativeAuthStrategyError, Object?>(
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

abstract interface class NativeAuthenticationResultNativeAuthStrategyErrorCopyWith {
  NativeAuthenticationResultNativeAuthStrategyError call({
    NativeAuthStrategyError? nativeAuthStrategyError,
  });
}

final class _NativeAuthenticationResultNativeAuthStrategyErrorCopyWith
    implements NativeAuthenticationResultNativeAuthStrategyErrorCopyWith {
  const _NativeAuthenticationResultNativeAuthStrategyErrorCopyWith(this._value);

  final NativeAuthenticationResultNativeAuthStrategyError _value;

  @override
  NativeAuthenticationResultNativeAuthStrategyError call({
    Object? nativeAuthStrategyError,
  }) {
    _value;
    return NativeAuthenticationResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: nativeAuthStrategyError == null
          ? _value.nativeAuthStrategyError
          : nativeAuthStrategyError as NativeAuthStrategyError,
    );
  }
}

final class NativeAuthenticationResultNotVerifiedError
    extends NativeAuthenticationResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const NativeAuthenticationResultNotVerifiedError.fromTrusted({
    required this.notVerifiedError,
  });

  final NotVerifiedError notVerifiedError;

  static const NativeAuthenticationResultNotVerifiedErrorLenses lenses =
      NativeAuthenticationResultNotVerifiedErrorLenses();

  static const ZorphyValueDescriptor<NativeAuthenticationResultNotVerifiedError>
  descriptor = _NativeAuthenticationResultNotVerifiedErrorDescriptor._();

  static const String notVerifiedErrorPointer = '/notVerifiedError';

  NativeAuthenticationResultNotVerifiedErrorCopyWith get copyWith =>
      _NativeAuthenticationResultNotVerifiedErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NativeAuthenticationResultNotVerifiedError &&
        this.notVerifiedError == other.notVerifiedError;
  }

  @override
  int get hashCode => Object.hashAll([notVerifiedError]);

  @override
  String toString() =>
      'NativeAuthenticationResultNotVerifiedError(notVerifiedError: ${notVerifiedError})';

  static ZorphyBoundaryResult<NativeAuthenticationResultNotVerifiedError>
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
      return BoundaryErr<NativeAuthenticationResultNotVerifiedError>(
        targetType: 'NativeAuthenticationResultNotVerifiedError',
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
      return BoundaryErr<NativeAuthenticationResultNotVerifiedError>(
        targetType: 'NativeAuthenticationResultNotVerifiedError',
        violations: violations,
      );
    }
    return BoundaryOk<NativeAuthenticationResultNotVerifiedError>(
      NativeAuthenticationResultNotVerifiedError.fromTrusted(
        notVerifiedError: _notVerifiedError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding NativeAuthenticationResultNotVerifiedError',
      );
    }
    final map = <String, Object?>{
      'kind': 'native_authentication_result_not_verified_error',
    };
    map['notVerifiedError'] = this.notVerifiedError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<NativeAuthenticationResultNotVerifiedError>
  fromJson(Map<String, dynamic> json) {
    return NativeAuthenticationResultNotVerifiedError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [NativeAuthenticationResultNotVerifiedError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<NativeAuthenticationResultNotVerifiedError, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      notVerifiedErrorPointer =>
        ZorphyLens<NativeAuthenticationResultNotVerifiedError, Object?>(
          path: notVerifiedErrorPointer,
          get: (root) => root.notVerifiedError,
          set: (root, value) =>
              root.copyWith(notVerifiedError: value as NotVerifiedError),
        ),
      _ => null,
    };
  }
}

abstract interface class NativeAuthenticationResultNotVerifiedErrorCopyWith {
  NativeAuthenticationResultNotVerifiedError call({
    NotVerifiedError? notVerifiedError,
  });
}

final class _NativeAuthenticationResultNotVerifiedErrorCopyWith
    implements NativeAuthenticationResultNotVerifiedErrorCopyWith {
  const _NativeAuthenticationResultNotVerifiedErrorCopyWith(this._value);

  final NativeAuthenticationResultNotVerifiedError _value;

  @override
  NativeAuthenticationResultNotVerifiedError call({Object? notVerifiedError}) {
    _value;
    return NativeAuthenticationResultNotVerifiedError.fromTrusted(
      notVerifiedError: notVerifiedError == null
          ? _value.notVerifiedError
          : notVerifiedError as NotVerifiedError,
    );
  }
}

class NativeAuthenticationResultMockData {
  NativeAuthenticationResultMockData._();

  static NativeAuthenticationResult single({int seed = 0, int depth = 0}) {
    return switch (seed % 4) {
      0 => NativeAuthenticationResultCurrentUserMockData.single(
        seed: seed,
        depth: depth,
      ),
      1 => NativeAuthenticationResultInvalidCredentialsErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      2 => NativeAuthenticationResultNativeAuthStrategyErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      3 => NativeAuthenticationResultNotVerifiedErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      _ => throw StateError('seed outside the rotation'),
    };
  }

  static NativeAuthenticationResult? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<NativeAuthenticationResult> list({int count = 10}) {
    return List<NativeAuthenticationResult>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class NativeAuthenticationResultWireFixtures {
  NativeAuthenticationResultWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return NativeAuthenticationResultMockData.single(seed: seed).toWire();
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
    maps.add(Map<String, Object?>.of(base1)..remove('invalidCredentialsError'));
    final base2 = validMap(seed: 2);
    maps.add(Map<String, Object?>.of(base2)..remove('nativeAuthStrategyError'));
    final base3 = validMap(seed: 3);
    maps.add(Map<String, Object?>.of(base3)..remove('notVerifiedError'));
    return maps;
  }
}

class NativeAuthenticationResultCurrentUserMockData {
  NativeAuthenticationResultCurrentUserMockData._();

  static NativeAuthenticationResultCurrentUser single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'NativeAuthenticationResultCurrentUserMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return NativeAuthenticationResultCurrentUser.fromTrusted(
      currentUser: CurrentUserMockData.single(seed: seed, depth: depth + 1),
    );
  }

  static NativeAuthenticationResultCurrentUser? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<NativeAuthenticationResultCurrentUser> list({int count = 10}) {
    return List<NativeAuthenticationResultCurrentUser>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class NativeAuthenticationResultCurrentUserWireFixtures {
  NativeAuthenticationResultCurrentUserWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return NativeAuthenticationResultCurrentUserMockData.single(seed: seed)
        .toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('currentUser'));
    return maps;
  }
}

class NativeAuthenticationResultInvalidCredentialsErrorMockData {
  NativeAuthenticationResultInvalidCredentialsErrorMockData._();

  static NativeAuthenticationResultInvalidCredentialsError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'NativeAuthenticationResultInvalidCredentialsErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return NativeAuthenticationResultInvalidCredentialsError.fromTrusted(
      invalidCredentialsError: InvalidCredentialsErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static NativeAuthenticationResultInvalidCredentialsError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<NativeAuthenticationResultInvalidCredentialsError> list({
    int count = 10,
  }) {
    return List<NativeAuthenticationResultInvalidCredentialsError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class NativeAuthenticationResultInvalidCredentialsErrorWireFixtures {
  NativeAuthenticationResultInvalidCredentialsErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return NativeAuthenticationResultInvalidCredentialsErrorMockData.single(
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

class NativeAuthenticationResultNativeAuthStrategyErrorMockData {
  NativeAuthenticationResultNativeAuthStrategyErrorMockData._();

  static NativeAuthenticationResultNativeAuthStrategyError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'NativeAuthenticationResultNativeAuthStrategyErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return NativeAuthenticationResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: NativeAuthStrategyErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static NativeAuthenticationResultNativeAuthStrategyError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<NativeAuthenticationResultNativeAuthStrategyError> list({
    int count = 10,
  }) {
    return List<NativeAuthenticationResultNativeAuthStrategyError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class NativeAuthenticationResultNativeAuthStrategyErrorWireFixtures {
  NativeAuthenticationResultNativeAuthStrategyErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return NativeAuthenticationResultNativeAuthStrategyErrorMockData.single(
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

class NativeAuthenticationResultNotVerifiedErrorMockData {
  NativeAuthenticationResultNotVerifiedErrorMockData._();

  static NativeAuthenticationResultNotVerifiedError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'NativeAuthenticationResultNotVerifiedErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return NativeAuthenticationResultNotVerifiedError.fromTrusted(
      notVerifiedError: NotVerifiedErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static NativeAuthenticationResultNotVerifiedError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<NativeAuthenticationResultNotVerifiedError> list({
    int count = 10,
  }) {
    return List<NativeAuthenticationResultNotVerifiedError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class NativeAuthenticationResultNotVerifiedErrorWireFixtures {
  NativeAuthenticationResultNotVerifiedErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return NativeAuthenticationResultNotVerifiedErrorMockData.single(seed: seed)
        .toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('notVerifiedError'));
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

/// Typed lenses over [NativeAuthenticationResultCurrentUser] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `NativeAuthenticationResultCurrentUser.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class NativeAuthenticationResultCurrentUserLenses {
  const NativeAuthenticationResultCurrentUserLenses();

  ZorphyLens<NativeAuthenticationResultCurrentUser, CurrentUser>
  get currentUser =>
      const ZorphyLens<NativeAuthenticationResultCurrentUser, CurrentUser>(
        path: NativeAuthenticationResultCurrentUser.currentUserPointer,
        get: _getCurrentUser,
        set: _setCurrentUser,
      );

  static CurrentUser _getCurrentUser(
    NativeAuthenticationResultCurrentUser root,
  ) => root.currentUser;

  static NativeAuthenticationResultCurrentUser _setCurrentUser(
    NativeAuthenticationResultCurrentUser root,
    CurrentUser value,
  ) => root.copyWith(currentUser: value);
}

/// Typed lenses over [NativeAuthenticationResultInvalidCredentialsError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `NativeAuthenticationResultInvalidCredentialsError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class NativeAuthenticationResultInvalidCredentialsErrorLenses {
  const NativeAuthenticationResultInvalidCredentialsErrorLenses();

  ZorphyLens<
    NativeAuthenticationResultInvalidCredentialsError,
    InvalidCredentialsError
  >
  get invalidCredentialsError =>
      const ZorphyLens<
        NativeAuthenticationResultInvalidCredentialsError,
        InvalidCredentialsError
      >(
        path: NativeAuthenticationResultInvalidCredentialsError
            .invalidCredentialsErrorPointer,
        get: _getInvalidCredentialsError,
        set: _setInvalidCredentialsError,
      );

  static InvalidCredentialsError _getInvalidCredentialsError(
    NativeAuthenticationResultInvalidCredentialsError root,
  ) => root.invalidCredentialsError;

  static NativeAuthenticationResultInvalidCredentialsError
  _setInvalidCredentialsError(
    NativeAuthenticationResultInvalidCredentialsError root,
    InvalidCredentialsError value,
  ) => root.copyWith(invalidCredentialsError: value);
}

/// Typed lenses over [NativeAuthenticationResultNativeAuthStrategyError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `NativeAuthenticationResultNativeAuthStrategyError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class NativeAuthenticationResultNativeAuthStrategyErrorLenses {
  const NativeAuthenticationResultNativeAuthStrategyErrorLenses();

  ZorphyLens<
    NativeAuthenticationResultNativeAuthStrategyError,
    NativeAuthStrategyError
  >
  get nativeAuthStrategyError =>
      const ZorphyLens<
        NativeAuthenticationResultNativeAuthStrategyError,
        NativeAuthStrategyError
      >(
        path: NativeAuthenticationResultNativeAuthStrategyError
            .nativeAuthStrategyErrorPointer,
        get: _getNativeAuthStrategyError,
        set: _setNativeAuthStrategyError,
      );

  static NativeAuthStrategyError _getNativeAuthStrategyError(
    NativeAuthenticationResultNativeAuthStrategyError root,
  ) => root.nativeAuthStrategyError;

  static NativeAuthenticationResultNativeAuthStrategyError
  _setNativeAuthStrategyError(
    NativeAuthenticationResultNativeAuthStrategyError root,
    NativeAuthStrategyError value,
  ) => root.copyWith(nativeAuthStrategyError: value);
}

/// Typed lenses over [NativeAuthenticationResultNotVerifiedError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `NativeAuthenticationResultNotVerifiedError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class NativeAuthenticationResultNotVerifiedErrorLenses {
  const NativeAuthenticationResultNotVerifiedErrorLenses();

  ZorphyLens<NativeAuthenticationResultNotVerifiedError, NotVerifiedError>
  get notVerifiedError =>
      const ZorphyLens<
        NativeAuthenticationResultNotVerifiedError,
        NotVerifiedError
      >(
        path:
            NativeAuthenticationResultNotVerifiedError.notVerifiedErrorPointer,
        get: _getNotVerifiedError,
        set: _setNotVerifiedError,
      );

  static NotVerifiedError _getNotVerifiedError(
    NativeAuthenticationResultNotVerifiedError root,
  ) => root.notVerifiedError;

  static NativeAuthenticationResultNotVerifiedError _setNotVerifiedError(
    NativeAuthenticationResultNotVerifiedError root,
    NotVerifiedError value,
  ) => root.copyWith(notVerifiedError: value);
}

/// Typed field descriptors over [NativeAuthenticationResultCurrentUser] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `NativeAuthenticationResultCurrentUserFields.all`.
abstract final class NativeAuthenticationResultCurrentUserFields {
  static const ZorphyField<NativeAuthenticationResultCurrentUser, CurrentUser>
  currentUser = ZorphyField<NativeAuthenticationResultCurrentUser, CurrentUser>(
    name: 'currentUser',
    jsonKey: 'currentUser',
    pointer: NativeAuthenticationResultCurrentUser.currentUserPointer,
    get: _getCurrentUser,
    set: _setCurrentUser,
  );

  static final List<ZorphyField<NativeAuthenticationResultCurrentUser, Object?>>
  all = List.unmodifiable([currentUser.asObject]);

  static CurrentUser _getCurrentUser(
    NativeAuthenticationResultCurrentUser root,
  ) => root.currentUser;

  static NativeAuthenticationResultCurrentUser _setCurrentUser(
    NativeAuthenticationResultCurrentUser root,
    CurrentUser value,
  ) => root.copyWith(currentUser: value);
}

/// Typed field descriptors over [NativeAuthenticationResultInvalidCredentialsError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `NativeAuthenticationResultInvalidCredentialsErrorFields.all`.
abstract final class NativeAuthenticationResultInvalidCredentialsErrorFields {
  static const ZorphyField<
    NativeAuthenticationResultInvalidCredentialsError,
    InvalidCredentialsError
  >
  invalidCredentialsError =
      ZorphyField<
        NativeAuthenticationResultInvalidCredentialsError,
        InvalidCredentialsError
      >(
        name: 'invalidCredentialsError',
        jsonKey: 'invalidCredentialsError',
        pointer: NativeAuthenticationResultInvalidCredentialsError
            .invalidCredentialsErrorPointer,
        get: _getInvalidCredentialsError,
        set: _setInvalidCredentialsError,
      );

  static final List<
    ZorphyField<NativeAuthenticationResultInvalidCredentialsError, Object?>
  >
  all = List.unmodifiable([invalidCredentialsError.asObject]);

  static InvalidCredentialsError _getInvalidCredentialsError(
    NativeAuthenticationResultInvalidCredentialsError root,
  ) => root.invalidCredentialsError;

  static NativeAuthenticationResultInvalidCredentialsError
  _setInvalidCredentialsError(
    NativeAuthenticationResultInvalidCredentialsError root,
    InvalidCredentialsError value,
  ) => root.copyWith(invalidCredentialsError: value);
}

/// Typed field descriptors over [NativeAuthenticationResultNativeAuthStrategyError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `NativeAuthenticationResultNativeAuthStrategyErrorFields.all`.
abstract final class NativeAuthenticationResultNativeAuthStrategyErrorFields {
  static const ZorphyField<
    NativeAuthenticationResultNativeAuthStrategyError,
    NativeAuthStrategyError
  >
  nativeAuthStrategyError =
      ZorphyField<
        NativeAuthenticationResultNativeAuthStrategyError,
        NativeAuthStrategyError
      >(
        name: 'nativeAuthStrategyError',
        jsonKey: 'nativeAuthStrategyError',
        pointer: NativeAuthenticationResultNativeAuthStrategyError
            .nativeAuthStrategyErrorPointer,
        get: _getNativeAuthStrategyError,
        set: _setNativeAuthStrategyError,
      );

  static final List<
    ZorphyField<NativeAuthenticationResultNativeAuthStrategyError, Object?>
  >
  all = List.unmodifiable([nativeAuthStrategyError.asObject]);

  static NativeAuthStrategyError _getNativeAuthStrategyError(
    NativeAuthenticationResultNativeAuthStrategyError root,
  ) => root.nativeAuthStrategyError;

  static NativeAuthenticationResultNativeAuthStrategyError
  _setNativeAuthStrategyError(
    NativeAuthenticationResultNativeAuthStrategyError root,
    NativeAuthStrategyError value,
  ) => root.copyWith(nativeAuthStrategyError: value);
}

/// Typed field descriptors over [NativeAuthenticationResultNotVerifiedError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `NativeAuthenticationResultNotVerifiedErrorFields.all`.
abstract final class NativeAuthenticationResultNotVerifiedErrorFields {
  static const ZorphyField<
    NativeAuthenticationResultNotVerifiedError,
    NotVerifiedError
  >
  notVerifiedError =
      ZorphyField<NativeAuthenticationResultNotVerifiedError, NotVerifiedError>(
        name: 'notVerifiedError',
        jsonKey: 'notVerifiedError',
        pointer:
            NativeAuthenticationResultNotVerifiedError.notVerifiedErrorPointer,
        get: _getNotVerifiedError,
        set: _setNotVerifiedError,
      );

  static final List<
    ZorphyField<NativeAuthenticationResultNotVerifiedError, Object?>
  >
  all = List.unmodifiable([notVerifiedError.asObject]);

  static NotVerifiedError _getNotVerifiedError(
    NativeAuthenticationResultNotVerifiedError root,
  ) => root.notVerifiedError;

  static NativeAuthenticationResultNotVerifiedError _setNotVerifiedError(
    NativeAuthenticationResultNotVerifiedError root,
    NotVerifiedError value,
  ) => root.copyWith(notVerifiedError: value);
}

/// The reflection-free value descriptor for [NativeAuthenticationResultCurrentUser] (arrrrny/zorphy#1167).
final class _NativeAuthenticationResultCurrentUserDescriptor
    implements ZorphyValueDescriptor<NativeAuthenticationResultCurrentUser> {
  const _NativeAuthenticationResultCurrentUserDescriptor._();

  static final List<
    ZorphyDescriptorField<NativeAuthenticationResultCurrentUser, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<NativeAuthenticationResultCurrentUser, Object?>(
      'currentUser',
      (entity) => entity.currentUser,
      (entity, value) => entity.copyWith(currentUser: value as CurrentUser),
    )),
  ];

  static final List<String> _descriptorPointers = [
    NativeAuthenticationResultCurrentUser.currentUserPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    NativeAuthenticationResultCurrentUser.currentUserPointer,
  ];

  String get typeName {
    return 'NativeAuthenticationResultCurrentUser';
  }

  List<ZorphyDescriptorField<NativeAuthenticationResultCurrentUser, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<NativeAuthenticationResultCurrentUser, Object?>(
        'currentUser',
        (entity) => entity.currentUser,
        (entity, value) => entity.copyWith(currentUser: value as CurrentUser),
      ),
    ];
  }

  Map<String, Object?> toWire(NativeAuthenticationResultCurrentUser entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<NativeAuthenticationResultCurrentUser> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return NativeAuthenticationResultCurrentUser.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<NativeAuthenticationResultCurrentUser, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<NativeAuthenticationResultCurrentUser, Object?>?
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

/// The reflection-free value descriptor for [NativeAuthenticationResultInvalidCredentialsError] (arrrrny/zorphy#1167).
final class _NativeAuthenticationResultInvalidCredentialsErrorDescriptor
    implements
        ZorphyValueDescriptor<
          NativeAuthenticationResultInvalidCredentialsError
        > {
  const _NativeAuthenticationResultInvalidCredentialsErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<
      NativeAuthenticationResultInvalidCredentialsError,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      NativeAuthenticationResultInvalidCredentialsError,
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
    NativeAuthenticationResultInvalidCredentialsError
        .invalidCredentialsErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    NativeAuthenticationResultInvalidCredentialsError
        .invalidCredentialsErrorPointer,
  ];

  String get typeName {
    return 'NativeAuthenticationResultInvalidCredentialsError';
  }

  List<
    ZorphyDescriptorField<
      NativeAuthenticationResultInvalidCredentialsError,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        NativeAuthenticationResultInvalidCredentialsError,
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
    NativeAuthenticationResultInvalidCredentialsError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<NativeAuthenticationResultInvalidCredentialsError>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return NativeAuthenticationResultInvalidCredentialsError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    NativeAuthenticationResultInvalidCredentialsError,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    NativeAuthenticationResultInvalidCredentialsError,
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

/// The reflection-free value descriptor for [NativeAuthenticationResultNativeAuthStrategyError] (arrrrny/zorphy#1167).
final class _NativeAuthenticationResultNativeAuthStrategyErrorDescriptor
    implements
        ZorphyValueDescriptor<
          NativeAuthenticationResultNativeAuthStrategyError
        > {
  const _NativeAuthenticationResultNativeAuthStrategyErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<
      NativeAuthenticationResultNativeAuthStrategyError,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      NativeAuthenticationResultNativeAuthStrategyError,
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
    NativeAuthenticationResultNativeAuthStrategyError
        .nativeAuthStrategyErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    NativeAuthenticationResultNativeAuthStrategyError
        .nativeAuthStrategyErrorPointer,
  ];

  String get typeName {
    return 'NativeAuthenticationResultNativeAuthStrategyError';
  }

  List<
    ZorphyDescriptorField<
      NativeAuthenticationResultNativeAuthStrategyError,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        NativeAuthenticationResultNativeAuthStrategyError,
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
    NativeAuthenticationResultNativeAuthStrategyError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<NativeAuthenticationResultNativeAuthStrategyError>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return NativeAuthenticationResultNativeAuthStrategyError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    NativeAuthenticationResultNativeAuthStrategyError,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    NativeAuthenticationResultNativeAuthStrategyError,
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

/// The reflection-free value descriptor for [NativeAuthenticationResultNotVerifiedError] (arrrrny/zorphy#1167).
final class _NativeAuthenticationResultNotVerifiedErrorDescriptor
    implements
        ZorphyValueDescriptor<NativeAuthenticationResultNotVerifiedError> {
  const _NativeAuthenticationResultNotVerifiedErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<NativeAuthenticationResultNotVerifiedError, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<NativeAuthenticationResultNotVerifiedError, Object?>(
      'notVerifiedError',
      (entity) => entity.notVerifiedError,
      (entity, value) =>
          entity.copyWith(notVerifiedError: value as NotVerifiedError),
    )),
  ];

  static final List<String> _descriptorPointers = [
    NativeAuthenticationResultNotVerifiedError.notVerifiedErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    NativeAuthenticationResultNotVerifiedError.notVerifiedErrorPointer,
  ];

  String get typeName {
    return 'NativeAuthenticationResultNotVerifiedError';
  }

  List<
    ZorphyDescriptorField<NativeAuthenticationResultNotVerifiedError, Object?>
  >
  get fields {
    return [
      ZorphyDescriptorField<
        NativeAuthenticationResultNotVerifiedError,
        Object?
      >(
        'notVerifiedError',
        (entity) => entity.notVerifiedError,
        (entity, value) =>
            entity.copyWith(notVerifiedError: value as NotVerifiedError),
      ),
    ];
  }

  Map<String, Object?> toWire(
    NativeAuthenticationResultNotVerifiedError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<NativeAuthenticationResultNotVerifiedError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return NativeAuthenticationResultNotVerifiedError.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<NativeAuthenticationResultNotVerifiedError, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    NativeAuthenticationResultNotVerifiedError,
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

/// The reflection-free value descriptor for [NativeAuthenticationResult] (arrrrny/zorphy#1167).
final class _NativeAuthenticationResultDescriptor
    implements ZorphyValueDescriptor<NativeAuthenticationResult> {
  const _NativeAuthenticationResultDescriptor._();

  static final List<ZorphyDescriptorField<NativeAuthenticationResult, Object?>>
  _descriptorAllFields = [];

  static final List<String> _descriptorPointers = [];

  static final List<String> _descriptorWirePointers = [];

  String get typeName {
    return 'NativeAuthenticationResult';
  }

  List<ZorphyDescriptorField<NativeAuthenticationResult, Object?>> get fields {
    return [];
  }

  Map<String, Object?> toWire(NativeAuthenticationResult entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<NativeAuthenticationResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return NativeAuthenticationResult.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<NativeAuthenticationResult, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<NativeAuthenticationResult, Object?>?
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

extension NativeAuthenticationResultWhenE on NativeAuthenticationResult {
  T when<T>({
    required T Function(NativeAuthenticationResultCurrentUser)
    nativeAuthenticationResultCurrentUser,
    required T Function(NativeAuthenticationResultInvalidCredentialsError)
    nativeAuthenticationResultInvalidCredentialsError,
    required T Function(NativeAuthenticationResultNativeAuthStrategyError)
    nativeAuthenticationResultNativeAuthStrategyError,
    required T Function(NativeAuthenticationResultNotVerifiedError)
    nativeAuthenticationResultNotVerifiedError,
  }) {
    return switch (this) {
      NativeAuthenticationResultCurrentUser value =>
        nativeAuthenticationResultCurrentUser(value),
      NativeAuthenticationResultInvalidCredentialsError value =>
        nativeAuthenticationResultInvalidCredentialsError(value),
      NativeAuthenticationResultNativeAuthStrategyError value =>
        nativeAuthenticationResultNativeAuthStrategyError(value),
      NativeAuthenticationResultNotVerifiedError value =>
        nativeAuthenticationResultNotVerifiedError(value),
    };
  }

  T maybeWhen<T>({
    T Function(NativeAuthenticationResultCurrentUser)?
    nativeAuthenticationResultCurrentUser,
    T Function(NativeAuthenticationResultInvalidCredentialsError)?
    nativeAuthenticationResultInvalidCredentialsError,
    T Function(NativeAuthenticationResultNativeAuthStrategyError)?
    nativeAuthenticationResultNativeAuthStrategyError,
    T Function(NativeAuthenticationResultNotVerifiedError)?
    nativeAuthenticationResultNotVerifiedError,
    required T Function() orElse,
  }) {
    final self = this;
    if (self is NativeAuthenticationResultCurrentUser) {
      final callback = nativeAuthenticationResultCurrentUser;
      return callback == null ? orElse() : callback(self);
    }
    if (self is NativeAuthenticationResultInvalidCredentialsError) {
      final callback = nativeAuthenticationResultInvalidCredentialsError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is NativeAuthenticationResultNativeAuthStrategyError) {
      final callback = nativeAuthenticationResultNativeAuthStrategyError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is NativeAuthenticationResultNotVerifiedError) {
      final callback = nativeAuthenticationResultNotVerifiedError;
      return callback == null ? orElse() : callback(self);
    }
    return orElse();
  }
}

extension NativeAuthenticationResultCurrentUserMorphing
    on NativeAuthenticationResultCurrentUser {
  NativeAuthenticationResultInvalidCredentialsError
  changeToNativeAuthenticationResultInvalidCredentialsError({
    required InvalidCredentialsError invalidCredentialsError,
  }) {
    return NativeAuthenticationResultInvalidCredentialsError.fromTrusted(
      invalidCredentialsError: invalidCredentialsError,
    );
  }

  NativeAuthenticationResultNativeAuthStrategyError
  changeToNativeAuthenticationResultNativeAuthStrategyError({
    required NativeAuthStrategyError nativeAuthStrategyError,
  }) {
    return NativeAuthenticationResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: nativeAuthStrategyError,
    );
  }

  NativeAuthenticationResultNotVerifiedError
  changeToNativeAuthenticationResultNotVerifiedError({
    required NotVerifiedError notVerifiedError,
  }) {
    return NativeAuthenticationResultNotVerifiedError.fromTrusted(
      notVerifiedError: notVerifiedError,
    );
  }
}

extension NativeAuthenticationResultInvalidCredentialsErrorMorphing
    on NativeAuthenticationResultInvalidCredentialsError {
  NativeAuthenticationResultCurrentUser
  changeToNativeAuthenticationResultCurrentUser({
    required CurrentUser currentUser,
  }) {
    return NativeAuthenticationResultCurrentUser.fromTrusted(
      currentUser: currentUser,
    );
  }

  NativeAuthenticationResultNativeAuthStrategyError
  changeToNativeAuthenticationResultNativeAuthStrategyError({
    required NativeAuthStrategyError nativeAuthStrategyError,
  }) {
    return NativeAuthenticationResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: nativeAuthStrategyError,
    );
  }

  NativeAuthenticationResultNotVerifiedError
  changeToNativeAuthenticationResultNotVerifiedError({
    required NotVerifiedError notVerifiedError,
  }) {
    return NativeAuthenticationResultNotVerifiedError.fromTrusted(
      notVerifiedError: notVerifiedError,
    );
  }
}

extension NativeAuthenticationResultNativeAuthStrategyErrorMorphing
    on NativeAuthenticationResultNativeAuthStrategyError {
  NativeAuthenticationResultCurrentUser
  changeToNativeAuthenticationResultCurrentUser({
    required CurrentUser currentUser,
  }) {
    return NativeAuthenticationResultCurrentUser.fromTrusted(
      currentUser: currentUser,
    );
  }

  NativeAuthenticationResultInvalidCredentialsError
  changeToNativeAuthenticationResultInvalidCredentialsError({
    required InvalidCredentialsError invalidCredentialsError,
  }) {
    return NativeAuthenticationResultInvalidCredentialsError.fromTrusted(
      invalidCredentialsError: invalidCredentialsError,
    );
  }

  NativeAuthenticationResultNotVerifiedError
  changeToNativeAuthenticationResultNotVerifiedError({
    required NotVerifiedError notVerifiedError,
  }) {
    return NativeAuthenticationResultNotVerifiedError.fromTrusted(
      notVerifiedError: notVerifiedError,
    );
  }
}

extension NativeAuthenticationResultNotVerifiedErrorMorphing
    on NativeAuthenticationResultNotVerifiedError {
  NativeAuthenticationResultCurrentUser
  changeToNativeAuthenticationResultCurrentUser({
    required CurrentUser currentUser,
  }) {
    return NativeAuthenticationResultCurrentUser.fromTrusted(
      currentUser: currentUser,
    );
  }

  NativeAuthenticationResultInvalidCredentialsError
  changeToNativeAuthenticationResultInvalidCredentialsError({
    required InvalidCredentialsError invalidCredentialsError,
  }) {
    return NativeAuthenticationResultInvalidCredentialsError.fromTrusted(
      invalidCredentialsError: invalidCredentialsError,
    );
  }

  NativeAuthenticationResultNativeAuthStrategyError
  changeToNativeAuthenticationResultNativeAuthStrategyError({
    required NativeAuthStrategyError nativeAuthStrategyError,
  }) {
    return NativeAuthenticationResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: nativeAuthStrategyError,
    );
  }
}

final class NativeAuthenticationResultWireCodecs {
  NativeAuthenticationResultWireCodecs._();

  static final ZorphyWireCodecTable<NativeAuthenticationResult>
  table = ZorphyWireCodecTable<NativeAuthenticationResult>(<
    ZorphyWireCodecEntry<NativeAuthenticationResult>
  >[
    ZorphyWireCodecEntry<NativeAuthenticationResult>(
      typeName: 'native_authentication_result_current_user',
      matches: (Object? value) =>
          value is NativeAuthenticationResultCurrentUser,
      encode: (NativeAuthenticationResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          NativeAuthenticationResultCurrentUser.fromWire(wire).valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              NativeAuthenticationResultCurrentUser.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<NativeAuthenticationResult>(
      typeName: 'native_authentication_result_invalid_credentials_error',
      matches: (Object? value) =>
          value is NativeAuthenticationResultInvalidCredentialsError,
      encode: (NativeAuthenticationResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          NativeAuthenticationResultInvalidCredentialsError.fromWire(wire)
              .valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              NativeAuthenticationResultInvalidCredentialsError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<NativeAuthenticationResult>(
      typeName: 'native_authentication_result_native_auth_strategy_error',
      matches: (Object? value) =>
          value is NativeAuthenticationResultNativeAuthStrategyError,
      encode: (NativeAuthenticationResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          NativeAuthenticationResultNativeAuthStrategyError.fromWire(wire)
              .valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              NativeAuthenticationResultNativeAuthStrategyError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<NativeAuthenticationResult>(
      typeName: 'native_authentication_result_not_verified_error',
      matches: (Object? value) =>
          value is NativeAuthenticationResultNotVerifiedError,
      encode: (NativeAuthenticationResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          NativeAuthenticationResultNotVerifiedError.fromWire(wire).valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              NativeAuthenticationResultNotVerifiedError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
  ]);
}
