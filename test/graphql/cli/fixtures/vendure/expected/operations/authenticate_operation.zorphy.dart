// dart format width=80
part of 'authenticate_operation.dart';

// ignore_for_file: type=lint
final class AuthenticateVariables
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const AuthenticateVariables.fromTrusted({
    required this.username,
    required this.password,
  });

  final String username;

  final String password;

  static const AuthenticateVariablesLenses lenses =
      AuthenticateVariablesLenses();

  static const ZorphyValueDescriptor<AuthenticateVariables> descriptor =
      _AuthenticateVariablesDescriptor._();

  static const String usernamePointer = '/username';

  static const String passwordPointer = '/password';

  AuthenticateVariablesCopyWith get copyWith =>
      _AuthenticateVariablesCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AuthenticateVariables &&
        this.username == other.username &&
        this.password == other.password;
  }

  @override
  int get hashCode => Object.hashAll([username, password]);

  @override
  String toString() =>
      'AuthenticateVariables(username: ${username}, password: ${password})';

  static ZorphyBoundaryResult<AuthenticateVariables> fromWire(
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
      return BoundaryErr<AuthenticateVariables>(
        targetType: 'AuthenticateVariables',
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
        if (!<String>{'username', 'password'}.contains(key)) {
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
    if (violations.isNotEmpty) {
      return BoundaryErr<AuthenticateVariables>(
        targetType: 'AuthenticateVariables',
        violations: violations,
      );
    }
    return BoundaryOk<AuthenticateVariables>(
      AuthenticateVariables.fromTrusted(
        username: _username!,
        password: _password!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding AuthenticateVariables',
      );
    }
    final map = <String, Object?>{};
    map['username'] = this.username;
    map['password'] = this.password;
    return map;
  }

  static ZorphyBoundaryResult<AuthenticateVariables> fromJson(
    Map<String, dynamic> json,
  ) {
    return AuthenticateVariables.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [AuthenticateVariables].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<AuthenticateVariables, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      usernamePointer => ZorphyLens<AuthenticateVariables, Object?>(
        path: usernamePointer,
        get: (root) => root.username,
        set: (root, value) => root.copyWith(username: value as String),
      ),
      passwordPointer => ZorphyLens<AuthenticateVariables, Object?>(
        path: passwordPointer,
        get: (root) => root.password,
        set: (root, value) => root.copyWith(password: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class AuthenticateVariablesCopyWith {
  AuthenticateVariables call({String? username, String? password});
}

final class _AuthenticateVariablesCopyWith
    implements AuthenticateVariablesCopyWith {
  const _AuthenticateVariablesCopyWith(this._value);

  final AuthenticateVariables _value;

  @override
  AuthenticateVariables call({Object? username, Object? password}) {
    _value;
    return AuthenticateVariables.fromTrusted(
      username: username == null ? _value.username : username as String,
      password: password == null ? _value.password : password as String,
    );
  }
}

class AuthenticateVariablesMockData {
  AuthenticateVariablesMockData._();

  static AuthenticateVariables single({int seed = 0, int depth = 0}) {
    return AuthenticateVariables.fromTrusted(
      username: 'username-${seed}',
      password: 'password-${seed}',
    );
  }

  static AuthenticateVariables? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<AuthenticateVariables> list({int count = 10}) {
    return List<AuthenticateVariables>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class AuthenticateVariablesWireFixtures {
  AuthenticateVariablesWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return AuthenticateVariablesMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('username'));
    maps.add(Map<String, Object?>.of(base)..['username'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('password'));
    maps.add(Map<String, Object?>.of(base)..['password'] = 12345);
    return maps;
  }
}

final class AuthenticateData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const AuthenticateData.fromTrusted({required this.authenticate});

  final AuthenticationResult authenticate;

  static const AuthenticateDataLenses lenses = AuthenticateDataLenses();

  static const ZorphyValueDescriptor<AuthenticateData> descriptor =
      _AuthenticateDataDescriptor._();

  static const String authenticatePointer = '/authenticate';

  AuthenticateDataCopyWith get copyWith => _AuthenticateDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AuthenticateData && this.authenticate == other.authenticate;
  }

  @override
  int get hashCode => Object.hashAll([authenticate]);

  @override
  String toString() => 'AuthenticateData(authenticate: ${authenticate})';

  static ZorphyBoundaryResult<AuthenticateData> fromWire(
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
      return BoundaryErr<AuthenticateData>(
        targetType: 'AuthenticateData',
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
        if (!<String>{'authenticate'}.contains(key)) {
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
    final Object? raw_authenticate = rawMap['authenticate'];
    AuthenticationResult? _authenticate;
    final map_authenticate = _boundaryObject(
      raw_authenticate,
      authenticatePointer,
      violations,
    );
    if (map_authenticate != null) {
      AuthenticationResultGraphqlWire.fromWire(
        map_authenticate,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _authenticate = _boundaryAs<AuthenticationResult>(
            value,
            authenticatePointer,
            violations,
          );
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, authenticatePointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<AuthenticateData>(
        targetType: 'AuthenticateData',
        violations: violations,
      );
    }
    return BoundaryOk<AuthenticateData>(
      AuthenticateData.fromTrusted(authenticate: _authenticate!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding AuthenticateData',
      );
    }
    final map = <String, Object?>{};
    map['authenticate'] = this.authenticate.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<AuthenticateData> fromJson(
    Map<String, dynamic> json,
  ) {
    return AuthenticateData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [AuthenticateData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<AuthenticateData, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      authenticatePointer => ZorphyLens<AuthenticateData, Object?>(
        path: authenticatePointer,
        get: (root) => root.authenticate,
        set: (root, value) =>
            root.copyWith(authenticate: value as AuthenticationResult),
      ),
      _ => null,
    };
  }
}

abstract interface class AuthenticateDataCopyWith {
  AuthenticateData call({AuthenticationResult? authenticate});
}

final class _AuthenticateDataCopyWith implements AuthenticateDataCopyWith {
  const _AuthenticateDataCopyWith(this._value);

  final AuthenticateData _value;

  @override
  AuthenticateData call({Object? authenticate}) {
    _value;
    return AuthenticateData.fromTrusted(
      authenticate: authenticate == null
          ? _value.authenticate
          : authenticate as AuthenticationResult,
    );
  }
}

class AuthenticateDataMockData {
  AuthenticateDataMockData._();

  static AuthenticateData single({int seed = 0, int depth = 0}) {
    throw UnsupportedError(
      'AuthenticateDataMockData has no seedable value: authenticate is AuthenticationResult, which this emitter cannot seed',
    );
  }

  static AuthenticateData? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<AuthenticateData> list({int count = 10}) {
    return List<AuthenticateData>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class AuthenticateDataWireFixtures {
  AuthenticateDataWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return AuthenticateDataMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('authenticate'));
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

/// Typed lenses over [AuthenticateVariables] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `AuthenticateVariables.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class AuthenticateVariablesLenses {
  const AuthenticateVariablesLenses();

  ZorphyLens<AuthenticateVariables, String> get username =>
      const ZorphyLens<AuthenticateVariables, String>(
        path: AuthenticateVariables.usernamePointer,
        get: _getUsername,
        set: _setUsername,
      );

  static String _getUsername(AuthenticateVariables root) => root.username;

  static AuthenticateVariables _setUsername(
    AuthenticateVariables root,
    String value,
  ) => root.copyWith(username: value);

  ZorphyLens<AuthenticateVariables, String> get password =>
      const ZorphyLens<AuthenticateVariables, String>(
        path: AuthenticateVariables.passwordPointer,
        get: _getPassword,
        set: _setPassword,
      );

  static String _getPassword(AuthenticateVariables root) => root.password;

  static AuthenticateVariables _setPassword(
    AuthenticateVariables root,
    String value,
  ) => root.copyWith(password: value);
}

/// Typed lenses over [AuthenticateData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `AuthenticateData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class AuthenticateDataLenses {
  const AuthenticateDataLenses();

  ZorphyLens<AuthenticateData, AuthenticationResult> get authenticate =>
      const ZorphyLens<AuthenticateData, AuthenticationResult>(
        path: AuthenticateData.authenticatePointer,
        get: _getAuthenticate,
        set: _setAuthenticate,
      );

  static AuthenticationResult _getAuthenticate(AuthenticateData root) =>
      root.authenticate;

  static AuthenticateData _setAuthenticate(
    AuthenticateData root,
    AuthenticationResult value,
  ) => root.copyWith(authenticate: value);
}

/// Typed field descriptors over [AuthenticateVariables] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `AuthenticateVariablesFields.all`.
abstract final class AuthenticateVariablesFields {
  static const ZorphyField<AuthenticateVariables, String> username =
      ZorphyField<AuthenticateVariables, String>(
        name: 'username',
        jsonKey: 'username',
        pointer: AuthenticateVariables.usernamePointer,
        get: _getUsername,
        set: _setUsername,
      );

  static const ZorphyField<AuthenticateVariables, String> password =
      ZorphyField<AuthenticateVariables, String>(
        name: 'password',
        jsonKey: 'password',
        pointer: AuthenticateVariables.passwordPointer,
        get: _getPassword,
        set: _setPassword,
      );

  static final List<ZorphyField<AuthenticateVariables, Object?>> all =
      List.unmodifiable([username.asObject, password.asObject]);

  static String _getUsername(AuthenticateVariables root) => root.username;

  static AuthenticateVariables _setUsername(
    AuthenticateVariables root,
    String value,
  ) => root.copyWith(username: value);

  static String _getPassword(AuthenticateVariables root) => root.password;

  static AuthenticateVariables _setPassword(
    AuthenticateVariables root,
    String value,
  ) => root.copyWith(password: value);
}

/// Typed field descriptors over [AuthenticateData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `AuthenticateDataFields.all`.
abstract final class AuthenticateDataFields {
  static const ZorphyField<AuthenticateData, AuthenticationResult>
  authenticate = ZorphyField<AuthenticateData, AuthenticationResult>(
    name: 'authenticate',
    jsonKey: 'authenticate',
    pointer: AuthenticateData.authenticatePointer,
    get: _getAuthenticate,
    set: _setAuthenticate,
  );

  static final List<ZorphyField<AuthenticateData, Object?>> all =
      List.unmodifiable([authenticate.asObject]);

  static AuthenticationResult _getAuthenticate(AuthenticateData root) =>
      root.authenticate;

  static AuthenticateData _setAuthenticate(
    AuthenticateData root,
    AuthenticationResult value,
  ) => root.copyWith(authenticate: value);
}

/// The reflection-free value descriptor for [AuthenticateVariables] (arrrrny/zorphy#1167).
final class _AuthenticateVariablesDescriptor
    implements ZorphyValueDescriptor<AuthenticateVariables> {
  const _AuthenticateVariablesDescriptor._();

  static final List<ZorphyDescriptorField<AuthenticateVariables, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<AuthenticateVariables, Object?>(
      'username',
      (entity) => entity.username,
      (entity, value) => entity.copyWith(username: value as String),
    )),
    (ZorphyDescriptorField<AuthenticateVariables, Object?>(
      'password',
      (entity) => entity.password,
      (entity, value) => entity.copyWith(password: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    AuthenticateVariables.usernamePointer,
    AuthenticateVariables.passwordPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    AuthenticateVariables.usernamePointer,
    AuthenticateVariables.passwordPointer,
  ];

  String get typeName {
    return 'AuthenticateVariables';
  }

  List<ZorphyDescriptorField<AuthenticateVariables, Object?>> get fields {
    return [
      ZorphyDescriptorField<AuthenticateVariables, Object?>(
        'username',
        (entity) => entity.username,
        (entity, value) => entity.copyWith(username: value as String),
      ),
      ZorphyDescriptorField<AuthenticateVariables, Object?>(
        'password',
        (entity) => entity.password,
        (entity, value) => entity.copyWith(password: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(AuthenticateVariables entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<AuthenticateVariables> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return AuthenticateVariables.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<AuthenticateVariables, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<AuthenticateVariables, Object?>?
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

/// The reflection-free value descriptor for [AuthenticateData] (arrrrny/zorphy#1167).
final class _AuthenticateDataDescriptor
    implements ZorphyValueDescriptor<AuthenticateData> {
  const _AuthenticateDataDescriptor._();

  static final List<ZorphyDescriptorField<AuthenticateData, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<AuthenticateData, Object?>(
      'authenticate',
      (entity) => entity.authenticate,
      (entity, value) =>
          entity.copyWith(authenticate: value as AuthenticationResult),
    )),
  ];

  static final List<String> _descriptorPointers = [
    AuthenticateData.authenticatePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    AuthenticateData.authenticatePointer,
  ];

  String get typeName {
    return 'AuthenticateData';
  }

  List<ZorphyDescriptorField<AuthenticateData, Object?>> get fields {
    return [
      ZorphyDescriptorField<AuthenticateData, Object?>(
        'authenticate',
        (entity) => entity.authenticate,
        (entity, value) =>
            entity.copyWith(authenticate: value as AuthenticationResult),
      ),
    ];
  }

  Map<String, Object?> toWire(AuthenticateData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<AuthenticateData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return AuthenticateData.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<AuthenticateData, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<AuthenticateData, Object?>? _descriptorByPointer(
    String pointer,
  ) {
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
