// dart format width=80
part of 'login_operation.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class LoginVariables
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const LoginVariables.fromTrusted({
    required this.username,
    required this.password,
    this.rememberMe,
  });

  final String username;

  final String password;

  final bool? rememberMe;

  static const LoginVariablesLenses lenses = LoginVariablesLenses();

  static const ZorphyValueDescriptor<LoginVariables> descriptor =
      _LoginVariablesDescriptor._();

  static const String usernamePointer = '/username';

  static const String passwordPointer = '/password';

  static const String rememberMePointer = '/rememberMe';

  LoginVariablesCopyWith get copyWith => _LoginVariablesCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LoginVariables &&
        this.username == other.username &&
        this.password == other.password &&
        this.rememberMe == other.rememberMe;
  }

  @override
  int get hashCode => Object.hashAll([username, password, rememberMe]);

  @override
  String toString() =>
      'LoginVariables(username: ${username}, password: ${password}, rememberMe: ${rememberMe})';

  static ZorphyBoundaryResult<LoginVariables> fromWire(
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
      return BoundaryErr<LoginVariables>(
        targetType: 'LoginVariables',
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
        if (!<String>{'username', 'password', 'rememberMe'}.contains(key)) {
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
    final Object? raw_username = rawMap['username'];
    final String? _username = _boundaryAs<String>(
      raw_username,
      usernamePointer,
      violations,
    );
    final Object? raw_password = rawMap['password'];
    final String? _password = _boundaryAs<String>(
      raw_password,
      passwordPointer,
      violations,
    );
    final Object? raw_rememberMe = rawMap['rememberMe'];
    bool? _rememberMe;
    if (raw_rememberMe != null) {
      _rememberMe = _boundaryAs<bool>(
        raw_rememberMe,
        rememberMePointer,
        violations,
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<LoginVariables>(
        targetType: 'LoginVariables',
        violations: violations,
      );
    }
    return BoundaryOk<LoginVariables>(
      LoginVariables.fromTrusted(
        username: _username!,
        password: _password!,
        rememberMe: _rememberMe,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding LoginVariables',
      );
    }
    final map = <String, Object?>{};
    map['username'] = this.username;
    map['password'] = this.password;
    final _rememberMe = this.rememberMe;
    if (_rememberMe != null) {
      map['rememberMe'] = _rememberMe;
    }
    return map;
  }

  static ZorphyBoundaryResult<LoginVariables> fromJson(
    Map<String, dynamic> json,
  ) {
    return LoginVariables.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [LoginVariables].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<LoginVariables, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      usernamePointer => ZorphyLens<LoginVariables, Object?>(
        path: usernamePointer,
        get: (root) => root.username,
        set: (root, value) => root.copyWith(username: value as String),
      ),
      passwordPointer => ZorphyLens<LoginVariables, Object?>(
        path: passwordPointer,
        get: (root) => root.password,
        set: (root, value) => root.copyWith(password: value as String),
      ),
      rememberMePointer => ZorphyLens<LoginVariables, Object?>(
        path: rememberMePointer,
        get: (root) => root.rememberMe,
        set: (root, value) => root.copyWith(rememberMe: value as bool?),
      ),
      _ => null,
    };
  }
}

abstract interface class LoginVariablesCopyWith {
  LoginVariables call({
    String? username,
    String? password,
    Object? rememberMe = _sentinel,
  });
}

final class _LoginVariablesCopyWith implements LoginVariablesCopyWith {
  const _LoginVariablesCopyWith(this._value);

  final LoginVariables _value;

  @override
  LoginVariables call({
    Object? username,
    Object? password,
    Object? rememberMe = _sentinel,
  }) {
    _value;
    return LoginVariables.fromTrusted(
      username: username == null ? _value.username : username as String,
      password: password == null ? _value.password : password as String,
      rememberMe: _zorphyCopyWithIdentical(rememberMe, _sentinel)
          ? _value.rememberMe
          : rememberMe as bool?,
    );
  }
}

class LoginVariablesMockData {
  LoginVariablesMockData._();

  static LoginVariables single({int seed = 0, int depth = 0}) {
    return LoginVariables.fromTrusted(
      username: 'username-${seed}',
      password: 'password-${seed}',
      rememberMe: (seed + 365) % 2 == 0,
    );
  }

  static LoginVariables? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<LoginVariables> list({int count = 10}) {
    return List<LoginVariables>.generate(count, (index) => single(seed: index));
  }
}

final class LoginData implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const LoginData.fromTrusted({required this.login});

  final NativeAuthenticationResult login;

  static const LoginDataLenses lenses = LoginDataLenses();

  static const ZorphyValueDescriptor<LoginData> descriptor =
      _LoginDataDescriptor._();

  static const String loginPointer = '/login';

  LoginDataCopyWith get copyWith => _LoginDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LoginData && this.login == other.login;
  }

  @override
  int get hashCode => Object.hashAll([login]);

  @override
  String toString() => 'LoginData(login: ${login})';

  static ZorphyBoundaryResult<LoginData> fromWire(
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
      return BoundaryErr<LoginData>(
        targetType: 'LoginData',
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
        if (!<String>{'login'}.contains(key)) {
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
    final Object? raw_login = rawMap['login'];
    NativeAuthenticationResult? _login;
    final map_login = _boundaryObject(raw_login, loginPointer, violations);
    if (map_login != null) {
      NativeAuthenticationResultGraphqlWire.fromWire(
        map_login,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _login = _boundaryAs<NativeAuthenticationResult>(
            value,
            loginPointer,
            violations,
          );
        },
        (error) =>
            violations.addAll(_boundaryPrefix(error.violations, loginPointer)),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<LoginData>(
        targetType: 'LoginData',
        violations: violations,
      );
    }
    return BoundaryOk<LoginData>(LoginData.fromTrusted(login: _login!));
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding LoginData',
      );
    }
    final map = <String, Object?>{};
    map['login'] = this.login.toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<LoginData> fromJson(Map<String, dynamic> json) {
    return LoginData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [LoginData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<LoginData, Object?>? resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/login/')) {
        final nested = NativeAuthenticationResult.resolvePath(remainder);
        if (nested == null) return null;
        return ZorphyLens<LoginData, NativeAuthenticationResult>(
          path: loginPointer,
          get: (root) => root.login,
          set: (root, value) => root.copyWith(login: value),
        ).then(nested);
      }
    }
    return switch (pointer) {
      loginPointer => ZorphyLens<LoginData, Object?>(
        path: loginPointer,
        get: (root) => root.login,
        set: (root, value) =>
            root.copyWith(login: value as NativeAuthenticationResult),
      ),
      _ => null,
    };
  }
}

abstract interface class LoginDataCopyWith {
  LoginData call({NativeAuthenticationResult? login});
}

final class _LoginDataCopyWith implements LoginDataCopyWith {
  const _LoginDataCopyWith(this._value);

  final LoginData _value;

  @override
  LoginData call({Object? login}) {
    _value;
    return LoginData.fromTrusted(
      login: login == null ? _value.login : login as NativeAuthenticationResult,
    );
  }
}

class LoginDataMockData {
  LoginDataMockData._();

  static LoginData single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'LoginDataMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return LoginData.fromTrusted(
      login: NativeAuthenticationResultMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static LoginData? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<LoginData> list({int count = 10}) {
    return List<LoginData>.generate(count, (index) => single(seed: index));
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

/// Typed lenses over [LoginVariables] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `LoginVariables.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class LoginVariablesLenses {
  const LoginVariablesLenses();

  ZorphyLens<LoginVariables, String> get username =>
      const ZorphyLens<LoginVariables, String>(
        path: LoginVariables.usernamePointer,
        get: _getUsername,
        set: _setUsername,
      );

  static String _getUsername(LoginVariables root) => root.username;

  static LoginVariables _setUsername(LoginVariables root, String value) =>
      root.copyWith(username: value);

  ZorphyLens<LoginVariables, String> get password =>
      const ZorphyLens<LoginVariables, String>(
        path: LoginVariables.passwordPointer,
        get: _getPassword,
        set: _setPassword,
      );

  static String _getPassword(LoginVariables root) => root.password;

  static LoginVariables _setPassword(LoginVariables root, String value) =>
      root.copyWith(password: value);

  ZorphyLens<LoginVariables, bool?> get rememberMe =>
      const ZorphyLens<LoginVariables, bool?>(
        path: LoginVariables.rememberMePointer,
        get: _getRememberMe,
        set: _setRememberMe,
      );

  static bool? _getRememberMe(LoginVariables root) => root.rememberMe;

  static LoginVariables _setRememberMe(LoginVariables root, bool? value) =>
      root.copyWith(rememberMe: value);
}

/// Typed lenses over [LoginData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `LoginData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class LoginDataLenses {
  const LoginDataLenses();

  ZorphyLens<LoginData, NativeAuthenticationResult> get login =>
      const ZorphyLens<LoginData, NativeAuthenticationResult>(
        path: LoginData.loginPointer,
        get: _getLogin,
        set: _setLogin,
      );

  static NativeAuthenticationResult _getLogin(LoginData root) => root.login;

  static LoginData _setLogin(
    LoginData root,
    NativeAuthenticationResult value,
  ) => root.copyWith(login: value);
}

/// Typed field descriptors over [LoginVariables] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `LoginVariablesFields.all`.
abstract final class LoginVariablesFields {
  static const ZorphyField<LoginVariables, String> username =
      ZorphyField<LoginVariables, String>(
        name: 'username',
        jsonKey: 'username',
        pointer: LoginVariables.usernamePointer,
        get: _getUsername,
        set: _setUsername,
      );

  static const ZorphyField<LoginVariables, String> password =
      ZorphyField<LoginVariables, String>(
        name: 'password',
        jsonKey: 'password',
        pointer: LoginVariables.passwordPointer,
        get: _getPassword,
        set: _setPassword,
      );

  static const ZorphyField<LoginVariables, bool?> rememberMe =
      ZorphyField<LoginVariables, bool?>(
        name: 'rememberMe',
        jsonKey: 'rememberMe',
        pointer: LoginVariables.rememberMePointer,
        get: _getRememberMe,
        set: _setRememberMe,
      );

  static final List<ZorphyField<LoginVariables, Object?>> all =
      List.unmodifiable([
        username.asObject,
        password.asObject,
        rememberMe.asObject,
      ]);

  static String _getUsername(LoginVariables root) => root.username;

  static LoginVariables _setUsername(LoginVariables root, String value) =>
      root.copyWith(username: value);

  static String _getPassword(LoginVariables root) => root.password;

  static LoginVariables _setPassword(LoginVariables root, String value) =>
      root.copyWith(password: value);

  static bool? _getRememberMe(LoginVariables root) => root.rememberMe;

  static LoginVariables _setRememberMe(LoginVariables root, bool? value) =>
      root.copyWith(rememberMe: value);
}

/// Typed field descriptors over [LoginData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `LoginDataFields.all`.
abstract final class LoginDataFields {
  static const ZorphyField<LoginData, NativeAuthenticationResult> login =
      ZorphyField<LoginData, NativeAuthenticationResult>(
        name: 'login',
        jsonKey: 'login',
        pointer: LoginData.loginPointer,
        get: _getLogin,
        set: _setLogin,
      );

  static final List<ZorphyField<LoginData, Object?>> all = List.unmodifiable([
    login.asObject,
  ]);

  static NativeAuthenticationResult _getLogin(LoginData root) => root.login;

  static LoginData _setLogin(
    LoginData root,
    NativeAuthenticationResult value,
  ) => root.copyWith(login: value);
}

/// The reflection-free value descriptor for [LoginVariables] (arrrrny/zorphy#1167).
final class _LoginVariablesDescriptor
    implements ZorphyValueDescriptor<LoginVariables> {
  const _LoginVariablesDescriptor._();

  String get typeName {
    return 'LoginVariables';
  }

  List<Field<LoginVariables, Object?>> get fields {
    return [
      Field<LoginVariables, Object?>(
        'username',
        (entity) => entity.username,
        (entity, value) => entity.copyWith(username: value as String),
      ),
      Field<LoginVariables, Object?>(
        'password',
        (entity) => entity.password,
        (entity, value) => entity.copyWith(password: value as String),
      ),
      Field<LoginVariables, Object?>(
        'rememberMe',
        (entity) => entity.rememberMe,
        (entity, value) => entity.copyWith(rememberMe: value as bool?),
      ),
    ];
  }

  Map<String, Object?> toWire(LoginVariables entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<LoginVariables> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return LoginVariables.fromWire(raw, mode: mode);
  }

  Field<LoginVariables, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}

/// The reflection-free value descriptor for [LoginData] (arrrrny/zorphy#1167).
final class _LoginDataDescriptor implements ZorphyValueDescriptor<LoginData> {
  const _LoginDataDescriptor._();

  String get typeName {
    return 'LoginData';
  }

  List<Field<LoginData, Object?>> get fields {
    return [
      Field<LoginData, Object?>(
        'login',
        (entity) => entity.login,
        (entity, value) =>
            entity.copyWith(login: value as NativeAuthenticationResult),
      ),
    ];
  }

  Map<String, Object?> toWire(LoginData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<LoginData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return LoginData.fromWire(raw, mode: mode);
  }

  Field<LoginData, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}
