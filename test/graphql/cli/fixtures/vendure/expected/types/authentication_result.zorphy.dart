// dart format width=80
part of 'authentication_result.dart';

// ignore_for_file: type=lint
sealed class AuthenticationResult
    implements
        ZorphyUnionBase,
        ZorphyBoundedWireEncodable,
        AuthenticationResultGraphqlWire {
  const AuthenticationResult();

  static const ZorphyValueDescriptor<AuthenticationResult> descriptor =
      _AuthenticationResultDescriptor._();

  static const String currentUserPointer = '/currentUser';

  static const String invalidCredentialsErrorPointer =
      '/invalidCredentialsError';

  static const String notVerifiedErrorPointer = '/notVerifiedError';

  static ZorphyBoundaryResult<AuthenticationResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final Object? tag = raw['kind'];
    if (tag is String) {
      switch (tag) {
        case 'authentication_result_current_user':
          return AuthenticationResultCurrentUser.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<AuthenticationResult>>(
            (value) => BoundaryOk<AuthenticationResult>(value),
            (error) => BoundaryErr<AuthenticationResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'authentication_result_invalid_credentials_error':
          return AuthenticationResultInvalidCredentialsError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<AuthenticationResult>>(
            (value) => BoundaryOk<AuthenticationResult>(value),
            (error) => BoundaryErr<AuthenticationResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'authentication_result_not_verified_error':
          return AuthenticationResultNotVerifiedError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<AuthenticationResult>>(
            (value) => BoundaryOk<AuthenticationResult>(value),
            (error) => BoundaryErr<AuthenticationResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
      }
    }
    return BoundaryErr<AuthenticationResult>(
      targetType: 'AuthenticationResult',
      violations: <FieldViolation>[
        FieldViolation(
          path: '/kind',
          expected: 'String (one of: authentication_result_current_user, authentication_result_invalid_credentials_error, authentication_result_not_verified_error)',
          actual: _boundaryDescribe(tag),
        ),
      ],
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64});
  static ZorphyBoundaryResult<AuthenticationResult> fromJson(
    Map<String, dynamic> json,
  ) {
    return AuthenticationResult.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [AuthenticationResult].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<AuthenticationResult, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      currentUserPointer => ZorphyLens<AuthenticationResult, Object?>(
        path: currentUserPointer,
        get: (root) => switch (root) {
          AuthenticationResultCurrentUser _node => _node.currentUser,
          _ => null,
        },
        set: (root, value) => switch (root) {
          AuthenticationResultCurrentUser _node => _node.copyWith(
            currentUser: value as CurrentUser,
          ),
          _ => root,
        },
      ),
      invalidCredentialsErrorPointer =>
        ZorphyLens<AuthenticationResult, Object?>(
          path: invalidCredentialsErrorPointer,
          get: (root) => switch (root) {
            AuthenticationResultInvalidCredentialsError _node =>
              _node.invalidCredentialsError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            AuthenticationResultInvalidCredentialsError _node => _node.copyWith(
              invalidCredentialsError: value as InvalidCredentialsError,
            ),
            _ => root,
          },
        ),
      notVerifiedErrorPointer => ZorphyLens<AuthenticationResult, Object?>(
        path: notVerifiedErrorPointer,
        get: (root) => switch (root) {
          AuthenticationResultNotVerifiedError _node => _node.notVerifiedError,
          _ => null,
        },
        set: (root, value) => switch (root) {
          AuthenticationResultNotVerifiedError _node => _node.copyWith(
            notVerifiedError: value as NotVerifiedError,
          ),
          _ => root,
        },
      ),
      _ => null,
    };
  }
}

final class AuthenticationResultCurrentUser extends AuthenticationResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const AuthenticationResultCurrentUser.fromTrusted({
    required this.currentUser,
  });

  final CurrentUser currentUser;

  static const AuthenticationResultCurrentUserLenses lenses =
      AuthenticationResultCurrentUserLenses();

  static const ZorphyValueDescriptor<AuthenticationResultCurrentUser>
  descriptor = _AuthenticationResultCurrentUserDescriptor._();

  static const String currentUserPointer = '/currentUser';

  AuthenticationResultCurrentUserCopyWith get copyWith =>
      _AuthenticationResultCurrentUserCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AuthenticationResultCurrentUser &&
        this.currentUser == other.currentUser;
  }

  @override
  int get hashCode => Object.hashAll([currentUser]);

  @override
  String toString() =>
      'AuthenticationResultCurrentUser(currentUser: ${currentUser})';

  static ZorphyBoundaryResult<AuthenticationResultCurrentUser> fromWire(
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
      return BoundaryErr<AuthenticationResultCurrentUser>(
        targetType: 'AuthenticationResultCurrentUser',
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
      return BoundaryErr<AuthenticationResultCurrentUser>(
        targetType: 'AuthenticationResultCurrentUser',
        violations: violations,
      );
    }
    return BoundaryOk<AuthenticationResultCurrentUser>(
      AuthenticationResultCurrentUser.fromTrusted(currentUser: _currentUser!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding AuthenticationResultCurrentUser',
      );
    }
    final map = <String, Object?>{'kind': 'authentication_result_current_user'};
    map['currentUser'] = this.currentUser.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<AuthenticationResultCurrentUser> fromJson(
    Map<String, dynamic> json,
  ) {
    return AuthenticationResultCurrentUser.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [AuthenticationResultCurrentUser].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<AuthenticationResultCurrentUser, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      currentUserPointer =>
        ZorphyLens<AuthenticationResultCurrentUser, Object?>(
          path: currentUserPointer,
          get: (root) => root.currentUser,
          set: (root, value) =>
              root.copyWith(currentUser: value as CurrentUser),
        ),
      _ => null,
    };
  }
}

abstract interface class AuthenticationResultCurrentUserCopyWith {
  AuthenticationResultCurrentUser call({CurrentUser? currentUser});
}

final class _AuthenticationResultCurrentUserCopyWith
    implements AuthenticationResultCurrentUserCopyWith {
  const _AuthenticationResultCurrentUserCopyWith(this._value);

  final AuthenticationResultCurrentUser _value;

  @override
  AuthenticationResultCurrentUser call({Object? currentUser}) {
    _value;
    return AuthenticationResultCurrentUser.fromTrusted(
      currentUser: currentUser == null
          ? _value.currentUser
          : currentUser as CurrentUser,
    );
  }
}

final class AuthenticationResultInvalidCredentialsError
    extends AuthenticationResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const AuthenticationResultInvalidCredentialsError.fromTrusted({
    required this.invalidCredentialsError,
  });

  final InvalidCredentialsError invalidCredentialsError;

  static const AuthenticationResultInvalidCredentialsErrorLenses lenses =
      AuthenticationResultInvalidCredentialsErrorLenses();

  static const ZorphyValueDescriptor<
    AuthenticationResultInvalidCredentialsError
  >
  descriptor = _AuthenticationResultInvalidCredentialsErrorDescriptor._();

  static const String invalidCredentialsErrorPointer =
      '/invalidCredentialsError';

  AuthenticationResultInvalidCredentialsErrorCopyWith get copyWith =>
      _AuthenticationResultInvalidCredentialsErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AuthenticationResultInvalidCredentialsError &&
        this.invalidCredentialsError == other.invalidCredentialsError;
  }

  @override
  int get hashCode => Object.hashAll([invalidCredentialsError]);

  @override
  String toString() =>
      'AuthenticationResultInvalidCredentialsError(invalidCredentialsError: ${invalidCredentialsError})';

  static ZorphyBoundaryResult<AuthenticationResultInvalidCredentialsError>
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
      return BoundaryErr<AuthenticationResultInvalidCredentialsError>(
        targetType: 'AuthenticationResultInvalidCredentialsError',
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
      return BoundaryErr<AuthenticationResultInvalidCredentialsError>(
        targetType: 'AuthenticationResultInvalidCredentialsError',
        violations: violations,
      );
    }
    return BoundaryOk<AuthenticationResultInvalidCredentialsError>(
      AuthenticationResultInvalidCredentialsError.fromTrusted(
        invalidCredentialsError: _invalidCredentialsError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding AuthenticationResultInvalidCredentialsError',
      );
    }
    final map = <String, Object?>{
      'kind': 'authentication_result_invalid_credentials_error',
    };
    map['invalidCredentialsError'] = this.invalidCredentialsError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<AuthenticationResultInvalidCredentialsError>
  fromJson(Map<String, dynamic> json) {
    return AuthenticationResultInvalidCredentialsError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [AuthenticationResultInvalidCredentialsError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<AuthenticationResultInvalidCredentialsError, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      invalidCredentialsErrorPointer =>
        ZorphyLens<AuthenticationResultInvalidCredentialsError, Object?>(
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

abstract interface class AuthenticationResultInvalidCredentialsErrorCopyWith {
  AuthenticationResultInvalidCredentialsError call({
    InvalidCredentialsError? invalidCredentialsError,
  });
}

final class _AuthenticationResultInvalidCredentialsErrorCopyWith
    implements AuthenticationResultInvalidCredentialsErrorCopyWith {
  const _AuthenticationResultInvalidCredentialsErrorCopyWith(this._value);

  final AuthenticationResultInvalidCredentialsError _value;

  @override
  AuthenticationResultInvalidCredentialsError call({
    Object? invalidCredentialsError,
  }) {
    _value;
    return AuthenticationResultInvalidCredentialsError.fromTrusted(
      invalidCredentialsError: invalidCredentialsError == null
          ? _value.invalidCredentialsError
          : invalidCredentialsError as InvalidCredentialsError,
    );
  }
}

final class AuthenticationResultNotVerifiedError extends AuthenticationResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const AuthenticationResultNotVerifiedError.fromTrusted({
    required this.notVerifiedError,
  });

  final NotVerifiedError notVerifiedError;

  static const AuthenticationResultNotVerifiedErrorLenses lenses =
      AuthenticationResultNotVerifiedErrorLenses();

  static const ZorphyValueDescriptor<AuthenticationResultNotVerifiedError>
  descriptor = _AuthenticationResultNotVerifiedErrorDescriptor._();

  static const String notVerifiedErrorPointer = '/notVerifiedError';

  AuthenticationResultNotVerifiedErrorCopyWith get copyWith =>
      _AuthenticationResultNotVerifiedErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AuthenticationResultNotVerifiedError &&
        this.notVerifiedError == other.notVerifiedError;
  }

  @override
  int get hashCode => Object.hashAll([notVerifiedError]);

  @override
  String toString() =>
      'AuthenticationResultNotVerifiedError(notVerifiedError: ${notVerifiedError})';

  static ZorphyBoundaryResult<AuthenticationResultNotVerifiedError> fromWire(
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
      return BoundaryErr<AuthenticationResultNotVerifiedError>(
        targetType: 'AuthenticationResultNotVerifiedError',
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
      return BoundaryErr<AuthenticationResultNotVerifiedError>(
        targetType: 'AuthenticationResultNotVerifiedError',
        violations: violations,
      );
    }
    return BoundaryOk<AuthenticationResultNotVerifiedError>(
      AuthenticationResultNotVerifiedError.fromTrusted(
        notVerifiedError: _notVerifiedError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding AuthenticationResultNotVerifiedError',
      );
    }
    final map = <String, Object?>{
      'kind': 'authentication_result_not_verified_error',
    };
    map['notVerifiedError'] = this.notVerifiedError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<AuthenticationResultNotVerifiedError> fromJson(
    Map<String, dynamic> json,
  ) {
    return AuthenticationResultNotVerifiedError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [AuthenticationResultNotVerifiedError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<AuthenticationResultNotVerifiedError, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      notVerifiedErrorPointer =>
        ZorphyLens<AuthenticationResultNotVerifiedError, Object?>(
          path: notVerifiedErrorPointer,
          get: (root) => root.notVerifiedError,
          set: (root, value) =>
              root.copyWith(notVerifiedError: value as NotVerifiedError),
        ),
      _ => null,
    };
  }
}

abstract interface class AuthenticationResultNotVerifiedErrorCopyWith {
  AuthenticationResultNotVerifiedError call({
    NotVerifiedError? notVerifiedError,
  });
}

final class _AuthenticationResultNotVerifiedErrorCopyWith
    implements AuthenticationResultNotVerifiedErrorCopyWith {
  const _AuthenticationResultNotVerifiedErrorCopyWith(this._value);

  final AuthenticationResultNotVerifiedError _value;

  @override
  AuthenticationResultNotVerifiedError call({Object? notVerifiedError}) {
    _value;
    return AuthenticationResultNotVerifiedError.fromTrusted(
      notVerifiedError: notVerifiedError == null
          ? _value.notVerifiedError
          : notVerifiedError as NotVerifiedError,
    );
  }
}

class AuthenticationResultMockData {
  AuthenticationResultMockData._();

  static AuthenticationResult single({int seed = 0, int depth = 0}) {
    return switch (seed % 3) {
      0 => AuthenticationResultCurrentUserMockData.single(
        seed: seed,
        depth: depth,
      ),
      1 => AuthenticationResultInvalidCredentialsErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      2 => AuthenticationResultNotVerifiedErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      _ => throw StateError('seed outside the rotation'),
    };
  }

  static AuthenticationResult? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<AuthenticationResult> list({int count = 10}) {
    return List<AuthenticationResult>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class AuthenticationResultWireFixtures {
  AuthenticationResultWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return AuthenticationResultMockData.single(seed: seed).toWire();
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
    maps.add(Map<String, Object?>.of(base2)..remove('notVerifiedError'));
    return maps;
  }
}

class AuthenticationResultCurrentUserMockData {
  AuthenticationResultCurrentUserMockData._();

  static AuthenticationResultCurrentUser single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'AuthenticationResultCurrentUserMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return AuthenticationResultCurrentUser.fromTrusted(
      currentUser: CurrentUserMockData.single(seed: seed, depth: depth + 1),
    );
  }

  static AuthenticationResultCurrentUser? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<AuthenticationResultCurrentUser> list({int count = 10}) {
    return List<AuthenticationResultCurrentUser>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class AuthenticationResultCurrentUserWireFixtures {
  AuthenticationResultCurrentUserWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return AuthenticationResultCurrentUserMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('currentUser'));
    return maps;
  }
}

class AuthenticationResultInvalidCredentialsErrorMockData {
  AuthenticationResultInvalidCredentialsErrorMockData._();

  static AuthenticationResultInvalidCredentialsError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'AuthenticationResultInvalidCredentialsErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return AuthenticationResultInvalidCredentialsError.fromTrusted(
      invalidCredentialsError: InvalidCredentialsErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static AuthenticationResultInvalidCredentialsError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<AuthenticationResultInvalidCredentialsError> list({
    int count = 10,
  }) {
    return List<AuthenticationResultInvalidCredentialsError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class AuthenticationResultInvalidCredentialsErrorWireFixtures {
  AuthenticationResultInvalidCredentialsErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return AuthenticationResultInvalidCredentialsErrorMockData.single(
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

class AuthenticationResultNotVerifiedErrorMockData {
  AuthenticationResultNotVerifiedErrorMockData._();

  static AuthenticationResultNotVerifiedError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'AuthenticationResultNotVerifiedErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return AuthenticationResultNotVerifiedError.fromTrusted(
      notVerifiedError: NotVerifiedErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static AuthenticationResultNotVerifiedError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<AuthenticationResultNotVerifiedError> list({int count = 10}) {
    return List<AuthenticationResultNotVerifiedError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class AuthenticationResultNotVerifiedErrorWireFixtures {
  AuthenticationResultNotVerifiedErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return AuthenticationResultNotVerifiedErrorMockData.single(seed: seed)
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

/// Typed lenses over [AuthenticationResultCurrentUser] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `AuthenticationResultCurrentUser.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class AuthenticationResultCurrentUserLenses {
  const AuthenticationResultCurrentUserLenses();

  ZorphyLens<AuthenticationResultCurrentUser, CurrentUser> get currentUser =>
      const ZorphyLens<AuthenticationResultCurrentUser, CurrentUser>(
        path: AuthenticationResultCurrentUser.currentUserPointer,
        get: _getCurrentUser,
        set: _setCurrentUser,
      );

  static CurrentUser _getCurrentUser(AuthenticationResultCurrentUser root) =>
      root.currentUser;

  static AuthenticationResultCurrentUser _setCurrentUser(
    AuthenticationResultCurrentUser root,
    CurrentUser value,
  ) => root.copyWith(currentUser: value);
}

/// Typed lenses over [AuthenticationResultInvalidCredentialsError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `AuthenticationResultInvalidCredentialsError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class AuthenticationResultInvalidCredentialsErrorLenses {
  const AuthenticationResultInvalidCredentialsErrorLenses();

  ZorphyLens<
    AuthenticationResultInvalidCredentialsError,
    InvalidCredentialsError
  >
  get invalidCredentialsError =>
      const ZorphyLens<
        AuthenticationResultInvalidCredentialsError,
        InvalidCredentialsError
      >(
        path: AuthenticationResultInvalidCredentialsError
            .invalidCredentialsErrorPointer,
        get: _getInvalidCredentialsError,
        set: _setInvalidCredentialsError,
      );

  static InvalidCredentialsError _getInvalidCredentialsError(
    AuthenticationResultInvalidCredentialsError root,
  ) => root.invalidCredentialsError;

  static AuthenticationResultInvalidCredentialsError
  _setInvalidCredentialsError(
    AuthenticationResultInvalidCredentialsError root,
    InvalidCredentialsError value,
  ) => root.copyWith(invalidCredentialsError: value);
}

/// Typed lenses over [AuthenticationResultNotVerifiedError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `AuthenticationResultNotVerifiedError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class AuthenticationResultNotVerifiedErrorLenses {
  const AuthenticationResultNotVerifiedErrorLenses();

  ZorphyLens<AuthenticationResultNotVerifiedError, NotVerifiedError>
  get notVerifiedError =>
      const ZorphyLens<AuthenticationResultNotVerifiedError, NotVerifiedError>(
        path: AuthenticationResultNotVerifiedError.notVerifiedErrorPointer,
        get: _getNotVerifiedError,
        set: _setNotVerifiedError,
      );

  static NotVerifiedError _getNotVerifiedError(
    AuthenticationResultNotVerifiedError root,
  ) => root.notVerifiedError;

  static AuthenticationResultNotVerifiedError _setNotVerifiedError(
    AuthenticationResultNotVerifiedError root,
    NotVerifiedError value,
  ) => root.copyWith(notVerifiedError: value);
}

/// Typed field descriptors over [AuthenticationResultCurrentUser] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `AuthenticationResultCurrentUserFields.all`.
abstract final class AuthenticationResultCurrentUserFields {
  static const ZorphyField<AuthenticationResultCurrentUser, CurrentUser>
  currentUser = ZorphyField<AuthenticationResultCurrentUser, CurrentUser>(
    name: 'currentUser',
    jsonKey: 'currentUser',
    pointer: AuthenticationResultCurrentUser.currentUserPointer,
    get: _getCurrentUser,
    set: _setCurrentUser,
  );

  static final List<ZorphyField<AuthenticationResultCurrentUser, Object?>> all =
      List.unmodifiable([currentUser.asObject]);

  static CurrentUser _getCurrentUser(AuthenticationResultCurrentUser root) =>
      root.currentUser;

  static AuthenticationResultCurrentUser _setCurrentUser(
    AuthenticationResultCurrentUser root,
    CurrentUser value,
  ) => root.copyWith(currentUser: value);
}

/// Typed field descriptors over [AuthenticationResultInvalidCredentialsError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `AuthenticationResultInvalidCredentialsErrorFields.all`.
abstract final class AuthenticationResultInvalidCredentialsErrorFields {
  static const ZorphyField<
    AuthenticationResultInvalidCredentialsError,
    InvalidCredentialsError
  >
  invalidCredentialsError =
      ZorphyField<
        AuthenticationResultInvalidCredentialsError,
        InvalidCredentialsError
      >(
        name: 'invalidCredentialsError',
        jsonKey: 'invalidCredentialsError',
        pointer: AuthenticationResultInvalidCredentialsError
            .invalidCredentialsErrorPointer,
        get: _getInvalidCredentialsError,
        set: _setInvalidCredentialsError,
      );

  static final List<
    ZorphyField<AuthenticationResultInvalidCredentialsError, Object?>
  >
  all = List.unmodifiable([invalidCredentialsError.asObject]);

  static InvalidCredentialsError _getInvalidCredentialsError(
    AuthenticationResultInvalidCredentialsError root,
  ) => root.invalidCredentialsError;

  static AuthenticationResultInvalidCredentialsError
  _setInvalidCredentialsError(
    AuthenticationResultInvalidCredentialsError root,
    InvalidCredentialsError value,
  ) => root.copyWith(invalidCredentialsError: value);
}

/// Typed field descriptors over [AuthenticationResultNotVerifiedError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `AuthenticationResultNotVerifiedErrorFields.all`.
abstract final class AuthenticationResultNotVerifiedErrorFields {
  static const ZorphyField<
    AuthenticationResultNotVerifiedError,
    NotVerifiedError
  >
  notVerifiedError =
      ZorphyField<AuthenticationResultNotVerifiedError, NotVerifiedError>(
        name: 'notVerifiedError',
        jsonKey: 'notVerifiedError',
        pointer: AuthenticationResultNotVerifiedError.notVerifiedErrorPointer,
        get: _getNotVerifiedError,
        set: _setNotVerifiedError,
      );

  static final List<ZorphyField<AuthenticationResultNotVerifiedError, Object?>>
  all = List.unmodifiable([notVerifiedError.asObject]);

  static NotVerifiedError _getNotVerifiedError(
    AuthenticationResultNotVerifiedError root,
  ) => root.notVerifiedError;

  static AuthenticationResultNotVerifiedError _setNotVerifiedError(
    AuthenticationResultNotVerifiedError root,
    NotVerifiedError value,
  ) => root.copyWith(notVerifiedError: value);
}

/// The reflection-free value descriptor for [AuthenticationResultCurrentUser] (arrrrny/zorphy#1167).
final class _AuthenticationResultCurrentUserDescriptor
    implements ZorphyValueDescriptor<AuthenticationResultCurrentUser> {
  const _AuthenticationResultCurrentUserDescriptor._();

  static final List<
    ZorphyDescriptorField<AuthenticationResultCurrentUser, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<AuthenticationResultCurrentUser, Object?>(
      'currentUser',
      (entity) => entity.currentUser,
      (entity, value) => entity.copyWith(currentUser: value as CurrentUser),
    )),
  ];

  static final List<String> _descriptorPointers = [
    AuthenticationResultCurrentUser.currentUserPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    AuthenticationResultCurrentUser.currentUserPointer,
  ];

  String get typeName {
    return 'AuthenticationResultCurrentUser';
  }

  List<ZorphyDescriptorField<AuthenticationResultCurrentUser, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<AuthenticationResultCurrentUser, Object?>(
        'currentUser',
        (entity) => entity.currentUser,
        (entity, value) => entity.copyWith(currentUser: value as CurrentUser),
      ),
    ];
  }

  Map<String, Object?> toWire(AuthenticationResultCurrentUser entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<AuthenticationResultCurrentUser> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return AuthenticationResultCurrentUser.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<AuthenticationResultCurrentUser, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<AuthenticationResultCurrentUser, Object?>?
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

/// The reflection-free value descriptor for [AuthenticationResultInvalidCredentialsError] (arrrrny/zorphy#1167).
final class _AuthenticationResultInvalidCredentialsErrorDescriptor
    implements
        ZorphyValueDescriptor<AuthenticationResultInvalidCredentialsError> {
  const _AuthenticationResultInvalidCredentialsErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<AuthenticationResultInvalidCredentialsError, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      AuthenticationResultInvalidCredentialsError,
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
    AuthenticationResultInvalidCredentialsError.invalidCredentialsErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    AuthenticationResultInvalidCredentialsError.invalidCredentialsErrorPointer,
  ];

  String get typeName {
    return 'AuthenticationResultInvalidCredentialsError';
  }

  List<
    ZorphyDescriptorField<AuthenticationResultInvalidCredentialsError, Object?>
  >
  get fields {
    return [
      ZorphyDescriptorField<
        AuthenticationResultInvalidCredentialsError,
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
    AuthenticationResultInvalidCredentialsError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<AuthenticationResultInvalidCredentialsError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return AuthenticationResultInvalidCredentialsError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<AuthenticationResultInvalidCredentialsError, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    AuthenticationResultInvalidCredentialsError,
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

/// The reflection-free value descriptor for [AuthenticationResultNotVerifiedError] (arrrrny/zorphy#1167).
final class _AuthenticationResultNotVerifiedErrorDescriptor
    implements ZorphyValueDescriptor<AuthenticationResultNotVerifiedError> {
  const _AuthenticationResultNotVerifiedErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<AuthenticationResultNotVerifiedError, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<AuthenticationResultNotVerifiedError, Object?>(
      'notVerifiedError',
      (entity) => entity.notVerifiedError,
      (entity, value) =>
          entity.copyWith(notVerifiedError: value as NotVerifiedError),
    )),
  ];

  static final List<String> _descriptorPointers = [
    AuthenticationResultNotVerifiedError.notVerifiedErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    AuthenticationResultNotVerifiedError.notVerifiedErrorPointer,
  ];

  String get typeName {
    return 'AuthenticationResultNotVerifiedError';
  }

  List<ZorphyDescriptorField<AuthenticationResultNotVerifiedError, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<AuthenticationResultNotVerifiedError, Object?>(
        'notVerifiedError',
        (entity) => entity.notVerifiedError,
        (entity, value) =>
            entity.copyWith(notVerifiedError: value as NotVerifiedError),
      ),
    ];
  }

  Map<String, Object?> toWire(AuthenticationResultNotVerifiedError entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<AuthenticationResultNotVerifiedError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return AuthenticationResultNotVerifiedError.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<AuthenticationResultNotVerifiedError, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<AuthenticationResultNotVerifiedError, Object?>?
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

/// The reflection-free value descriptor for [AuthenticationResult] (arrrrny/zorphy#1167).
final class _AuthenticationResultDescriptor
    implements ZorphyValueDescriptor<AuthenticationResult> {
  const _AuthenticationResultDescriptor._();

  static final List<ZorphyDescriptorField<AuthenticationResult, Object?>>
  _descriptorAllFields = [];

  static final List<String> _descriptorPointers = [];

  static final List<String> _descriptorWirePointers = [];

  String get typeName {
    return 'AuthenticationResult';
  }

  List<ZorphyDescriptorField<AuthenticationResult, Object?>> get fields {
    return [];
  }

  Map<String, Object?> toWire(AuthenticationResult entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<AuthenticationResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return AuthenticationResult.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<AuthenticationResult, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<AuthenticationResult, Object?>?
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

extension AuthenticationResultWhenE on AuthenticationResult {
  T when<T>({
    required T Function(AuthenticationResultCurrentUser)
    authenticationResultCurrentUser,
    required T Function(AuthenticationResultInvalidCredentialsError)
    authenticationResultInvalidCredentialsError,
    required T Function(AuthenticationResultNotVerifiedError)
    authenticationResultNotVerifiedError,
  }) {
    return switch (this) {
      AuthenticationResultCurrentUser value => authenticationResultCurrentUser(
        value,
      ),
      AuthenticationResultInvalidCredentialsError value =>
        authenticationResultInvalidCredentialsError(value),
      AuthenticationResultNotVerifiedError value =>
        authenticationResultNotVerifiedError(value),
    };
  }

  T maybeWhen<T>({
    T Function(AuthenticationResultCurrentUser)?
    authenticationResultCurrentUser,
    T Function(AuthenticationResultInvalidCredentialsError)?
    authenticationResultInvalidCredentialsError,
    T Function(AuthenticationResultNotVerifiedError)?
    authenticationResultNotVerifiedError,
    required T Function() orElse,
  }) {
    final self = this;
    if (self is AuthenticationResultCurrentUser) {
      final callback = authenticationResultCurrentUser;
      return callback == null ? orElse() : callback(self);
    }
    if (self is AuthenticationResultInvalidCredentialsError) {
      final callback = authenticationResultInvalidCredentialsError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is AuthenticationResultNotVerifiedError) {
      final callback = authenticationResultNotVerifiedError;
      return callback == null ? orElse() : callback(self);
    }
    return orElse();
  }
}

extension AuthenticationResultCurrentUserMorphing
    on AuthenticationResultCurrentUser {
  AuthenticationResultInvalidCredentialsError
  changeToAuthenticationResultInvalidCredentialsError({
    required InvalidCredentialsError invalidCredentialsError,
  }) {
    return AuthenticationResultInvalidCredentialsError.fromTrusted(
      invalidCredentialsError: invalidCredentialsError,
    );
  }

  AuthenticationResultNotVerifiedError
  changeToAuthenticationResultNotVerifiedError({
    required NotVerifiedError notVerifiedError,
  }) {
    return AuthenticationResultNotVerifiedError.fromTrusted(
      notVerifiedError: notVerifiedError,
    );
  }
}

extension AuthenticationResultInvalidCredentialsErrorMorphing
    on AuthenticationResultInvalidCredentialsError {
  AuthenticationResultCurrentUser changeToAuthenticationResultCurrentUser({
    required CurrentUser currentUser,
  }) {
    return AuthenticationResultCurrentUser.fromTrusted(
      currentUser: currentUser,
    );
  }

  AuthenticationResultNotVerifiedError
  changeToAuthenticationResultNotVerifiedError({
    required NotVerifiedError notVerifiedError,
  }) {
    return AuthenticationResultNotVerifiedError.fromTrusted(
      notVerifiedError: notVerifiedError,
    );
  }
}

extension AuthenticationResultNotVerifiedErrorMorphing
    on AuthenticationResultNotVerifiedError {
  AuthenticationResultCurrentUser changeToAuthenticationResultCurrentUser({
    required CurrentUser currentUser,
  }) {
    return AuthenticationResultCurrentUser.fromTrusted(
      currentUser: currentUser,
    );
  }

  AuthenticationResultInvalidCredentialsError
  changeToAuthenticationResultInvalidCredentialsError({
    required InvalidCredentialsError invalidCredentialsError,
  }) {
    return AuthenticationResultInvalidCredentialsError.fromTrusted(
      invalidCredentialsError: invalidCredentialsError,
    );
  }
}

final class AuthenticationResultWireCodecs {
  AuthenticationResultWireCodecs._();

  static final ZorphyWireCodecTable<AuthenticationResult> table =
      ZorphyWireCodecTable<AuthenticationResult>(
        <ZorphyWireCodecEntry<AuthenticationResult>>[
          ZorphyWireCodecEntry<AuthenticationResult>(
            typeName: 'authentication_result_current_user',
            matches: (Object? value) =>
                value is AuthenticationResultCurrentUser,
            encode: (AuthenticationResult value) => value.toWire(),
            decode: (Map<String, Object?> wire) =>
                AuthenticationResultCurrentUser.fromWire(wire).valueOrNull,
            decodeResult:
                (
                  Map<String, Object?> wire, {
                  ZorphyWireMode? mode,
                  int? maxDepth,
                }) => AuthenticationResultCurrentUser.fromWire(
                  wire,
                  mode: mode ?? ZorphyWireMode.tolerant,
                  maxDepth: maxDepth ?? 64,
                ),
          ),
          ZorphyWireCodecEntry<AuthenticationResult>(
            typeName: 'authentication_result_invalid_credentials_error',
            matches: (Object? value) =>
                value is AuthenticationResultInvalidCredentialsError,
            encode: (AuthenticationResult value) => value.toWire(),
            decode: (Map<String, Object?> wire) =>
                AuthenticationResultInvalidCredentialsError.fromWire(wire)
                    .valueOrNull,
            decodeResult:
                (
                  Map<String, Object?> wire, {
                  ZorphyWireMode? mode,
                  int? maxDepth,
                }) => AuthenticationResultInvalidCredentialsError.fromWire(
                  wire,
                  mode: mode ?? ZorphyWireMode.tolerant,
                  maxDepth: maxDepth ?? 64,
                ),
          ),
          ZorphyWireCodecEntry<AuthenticationResult>(
            typeName: 'authentication_result_not_verified_error',
            matches: (Object? value) =>
                value is AuthenticationResultNotVerifiedError,
            encode: (AuthenticationResult value) => value.toWire(),
            decode: (Map<String, Object?> wire) =>
                AuthenticationResultNotVerifiedError.fromWire(wire).valueOrNull,
            decodeResult:
                (
                  Map<String, Object?> wire, {
                  ZorphyWireMode? mode,
                  int? maxDepth,
                }) => AuthenticationResultNotVerifiedError.fromWire(
                  wire,
                  mode: mode ?? ZorphyWireMode.tolerant,
                  maxDepth: maxDepth ?? 64,
                ),
          ),
        ],
      );
}
