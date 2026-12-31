// dart format width=80
part of 'reset_password_operation.dart';

// ignore_for_file: type=lint
final class ResetPasswordVariables
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const ResetPasswordVariables.fromTrusted({
    required this.token,
    required this.password,
  });

  final String token;

  final String password;

  static const ResetPasswordVariablesLenses lenses =
      ResetPasswordVariablesLenses();

  static const ZorphyValueDescriptor<ResetPasswordVariables> descriptor =
      _ResetPasswordVariablesDescriptor._();

  static const String tokenPointer = '/token';

  static const String passwordPointer = '/password';

  ResetPasswordVariablesCopyWith get copyWith =>
      _ResetPasswordVariablesCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ResetPasswordVariables &&
        this.token == other.token &&
        this.password == other.password;
  }

  @override
  int get hashCode => Object.hashAll([token, password]);

  @override
  String toString() =>
      'ResetPasswordVariables(token: ${token}, password: ${password})';

  static ZorphyBoundaryResult<ResetPasswordVariables> fromWire(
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
      return BoundaryErr<ResetPasswordVariables>(
        targetType: 'ResetPasswordVariables',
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
        if (!<String>{'token', 'password'}.contains(key)) {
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
    final Object? raw_token = rawMap['token'];
    final String? _token = _boundaryAs<String>(
      raw_token,
      tokenPointer,
      violations,
    );
    final Object? raw_password = rawMap['password'];
    final String? _password = _boundaryAs<String>(
      raw_password,
      passwordPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<ResetPasswordVariables>(
        targetType: 'ResetPasswordVariables',
        violations: violations,
      );
    }
    return BoundaryOk<ResetPasswordVariables>(
      ResetPasswordVariables.fromTrusted(token: _token!, password: _password!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ResetPasswordVariables',
      );
    }
    final map = <String, Object?>{};
    map['token'] = this.token;
    map['password'] = this.password;
    return map;
  }

  static ZorphyBoundaryResult<ResetPasswordVariables> fromJson(
    Map<String, dynamic> json,
  ) {
    return ResetPasswordVariables.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ResetPasswordVariables].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ResetPasswordVariables, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      tokenPointer => ZorphyLens<ResetPasswordVariables, Object?>(
        path: tokenPointer,
        get: (root) => root.token,
        set: (root, value) => root.copyWith(token: value as String),
      ),
      passwordPointer => ZorphyLens<ResetPasswordVariables, Object?>(
        path: passwordPointer,
        get: (root) => root.password,
        set: (root, value) => root.copyWith(password: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class ResetPasswordVariablesCopyWith {
  ResetPasswordVariables call({String? token, String? password});
}

final class _ResetPasswordVariablesCopyWith
    implements ResetPasswordVariablesCopyWith {
  const _ResetPasswordVariablesCopyWith(this._value);

  final ResetPasswordVariables _value;

  @override
  ResetPasswordVariables call({Object? token, Object? password}) {
    _value;
    return ResetPasswordVariables.fromTrusted(
      token: token == null ? _value.token : token as String,
      password: password == null ? _value.password : password as String,
    );
  }
}

class ResetPasswordVariablesMockData {
  ResetPasswordVariablesMockData._();

  static ResetPasswordVariables single({int seed = 0, int depth = 0}) {
    return ResetPasswordVariables.fromTrusted(
      token: 'token-${seed}',
      password: 'password-${seed}',
    );
  }

  static ResetPasswordVariables? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ResetPasswordVariables> list({int count = 10}) {
    return List<ResetPasswordVariables>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

final class ResetPasswordData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const ResetPasswordData.fromTrusted({required this.resetPassword});

  final ResetPasswordResult resetPassword;

  static const ResetPasswordDataLenses lenses = ResetPasswordDataLenses();

  static const ZorphyValueDescriptor<ResetPasswordData> descriptor =
      _ResetPasswordDataDescriptor._();

  static const String resetPasswordPointer = '/resetPassword';

  ResetPasswordDataCopyWith get copyWith => _ResetPasswordDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ResetPasswordData &&
        this.resetPassword == other.resetPassword;
  }

  @override
  int get hashCode => Object.hashAll([resetPassword]);

  @override
  String toString() => 'ResetPasswordData(resetPassword: ${resetPassword})';

  static ZorphyBoundaryResult<ResetPasswordData> fromWire(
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
      return BoundaryErr<ResetPasswordData>(
        targetType: 'ResetPasswordData',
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
        if (!<String>{'resetPassword'}.contains(key)) {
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
    final Object? raw_resetPassword = rawMap['resetPassword'];
    ResetPasswordResult? _resetPassword;
    final map_resetPassword = _boundaryObject(
      raw_resetPassword,
      resetPasswordPointer,
      violations,
    );
    if (map_resetPassword != null) {
      ResetPasswordResultGraphqlWire.fromWire(
        map_resetPassword,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _resetPassword = _boundaryAs<ResetPasswordResult>(
            value,
            resetPasswordPointer,
            violations,
          );
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, resetPasswordPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ResetPasswordData>(
        targetType: 'ResetPasswordData',
        violations: violations,
      );
    }
    return BoundaryOk<ResetPasswordData>(
      ResetPasswordData.fromTrusted(resetPassword: _resetPassword!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ResetPasswordData',
      );
    }
    final map = <String, Object?>{};
    map['resetPassword'] = this.resetPassword.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<ResetPasswordData> fromJson(
    Map<String, dynamic> json,
  ) {
    return ResetPasswordData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ResetPasswordData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ResetPasswordData, Object?>? resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/resetPassword/')) {
        final nested = ResetPasswordResult.resolvePath(remainder);
        if (nested == null) return null;
        return ZorphyLens<ResetPasswordData, ResetPasswordResult>(
          path: resetPasswordPointer,
          get: (root) => root.resetPassword,
          set: (root, value) => root.copyWith(resetPassword: value),
        ).then(nested);
      }
    }
    return switch (pointer) {
      resetPasswordPointer => ZorphyLens<ResetPasswordData, Object?>(
        path: resetPasswordPointer,
        get: (root) => root.resetPassword,
        set: (root, value) =>
            root.copyWith(resetPassword: value as ResetPasswordResult),
      ),
      _ => null,
    };
  }
}

abstract interface class ResetPasswordDataCopyWith {
  ResetPasswordData call({ResetPasswordResult? resetPassword});
}

final class _ResetPasswordDataCopyWith implements ResetPasswordDataCopyWith {
  const _ResetPasswordDataCopyWith(this._value);

  final ResetPasswordData _value;

  @override
  ResetPasswordData call({Object? resetPassword}) {
    _value;
    return ResetPasswordData.fromTrusted(
      resetPassword: resetPassword == null
          ? _value.resetPassword
          : resetPassword as ResetPasswordResult,
    );
  }
}

class ResetPasswordDataMockData {
  ResetPasswordDataMockData._();

  static ResetPasswordData single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ResetPasswordDataMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ResetPasswordData.fromTrusted(
      resetPassword: ResetPasswordResultMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static ResetPasswordData? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ResetPasswordData> list({int count = 10}) {
    return List<ResetPasswordData>.generate(
      count,
      (index) => single(seed: index),
    );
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

/// Typed lenses over [ResetPasswordVariables] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ResetPasswordVariables.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ResetPasswordVariablesLenses {
  const ResetPasswordVariablesLenses();

  ZorphyLens<ResetPasswordVariables, String> get token =>
      const ZorphyLens<ResetPasswordVariables, String>(
        path: ResetPasswordVariables.tokenPointer,
        get: _getToken,
        set: _setToken,
      );

  static String _getToken(ResetPasswordVariables root) => root.token;

  static ResetPasswordVariables _setToken(
    ResetPasswordVariables root,
    String value,
  ) => root.copyWith(token: value);

  ZorphyLens<ResetPasswordVariables, String> get password =>
      const ZorphyLens<ResetPasswordVariables, String>(
        path: ResetPasswordVariables.passwordPointer,
        get: _getPassword,
        set: _setPassword,
      );

  static String _getPassword(ResetPasswordVariables root) => root.password;

  static ResetPasswordVariables _setPassword(
    ResetPasswordVariables root,
    String value,
  ) => root.copyWith(password: value);
}

/// Typed lenses over [ResetPasswordData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ResetPasswordData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ResetPasswordDataLenses {
  const ResetPasswordDataLenses();

  ZorphyLens<ResetPasswordData, ResetPasswordResult> get resetPassword =>
      const ZorphyLens<ResetPasswordData, ResetPasswordResult>(
        path: ResetPasswordData.resetPasswordPointer,
        get: _getResetPassword,
        set: _setResetPassword,
      );

  static ResetPasswordResult _getResetPassword(ResetPasswordData root) =>
      root.resetPassword;

  static ResetPasswordData _setResetPassword(
    ResetPasswordData root,
    ResetPasswordResult value,
  ) => root.copyWith(resetPassword: value);
}

/// Typed field descriptors over [ResetPasswordVariables] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ResetPasswordVariablesFields.all`.
abstract final class ResetPasswordVariablesFields {
  static const ZorphyField<ResetPasswordVariables, String> token =
      ZorphyField<ResetPasswordVariables, String>(
        name: 'token',
        jsonKey: 'token',
        pointer: ResetPasswordVariables.tokenPointer,
        get: _getToken,
        set: _setToken,
      );

  static const ZorphyField<ResetPasswordVariables, String> password =
      ZorphyField<ResetPasswordVariables, String>(
        name: 'password',
        jsonKey: 'password',
        pointer: ResetPasswordVariables.passwordPointer,
        get: _getPassword,
        set: _setPassword,
      );

  static final List<ZorphyField<ResetPasswordVariables, Object?>> all =
      List.unmodifiable([token.asObject, password.asObject]);

  static String _getToken(ResetPasswordVariables root) => root.token;

  static ResetPasswordVariables _setToken(
    ResetPasswordVariables root,
    String value,
  ) => root.copyWith(token: value);

  static String _getPassword(ResetPasswordVariables root) => root.password;

  static ResetPasswordVariables _setPassword(
    ResetPasswordVariables root,
    String value,
  ) => root.copyWith(password: value);
}

/// Typed field descriptors over [ResetPasswordData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ResetPasswordDataFields.all`.
abstract final class ResetPasswordDataFields {
  static const ZorphyField<ResetPasswordData, ResetPasswordResult>
  resetPassword = ZorphyField<ResetPasswordData, ResetPasswordResult>(
    name: 'resetPassword',
    jsonKey: 'resetPassword',
    pointer: ResetPasswordData.resetPasswordPointer,
    get: _getResetPassword,
    set: _setResetPassword,
  );

  static final List<ZorphyField<ResetPasswordData, Object?>> all =
      List.unmodifiable([resetPassword.asObject]);

  static ResetPasswordResult _getResetPassword(ResetPasswordData root) =>
      root.resetPassword;

  static ResetPasswordData _setResetPassword(
    ResetPasswordData root,
    ResetPasswordResult value,
  ) => root.copyWith(resetPassword: value);
}

/// The reflection-free value descriptor for [ResetPasswordVariables] (arrrrny/zorphy#1167).
final class _ResetPasswordVariablesDescriptor
    implements ZorphyValueDescriptor<ResetPasswordVariables> {
  const _ResetPasswordVariablesDescriptor._();

  String get typeName {
    return 'ResetPasswordVariables';
  }

  List<Field<ResetPasswordVariables, Object?>> get fields {
    return [
      Field<ResetPasswordVariables, Object?>(
        'token',
        (entity) => entity.token,
        (entity, value) => entity.copyWith(token: value as String),
      ),
      Field<ResetPasswordVariables, Object?>(
        'password',
        (entity) => entity.password,
        (entity, value) => entity.copyWith(password: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(ResetPasswordVariables entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ResetPasswordVariables> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ResetPasswordVariables.fromWire(raw, mode: mode);
  }

  Field<ResetPasswordVariables, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}

/// The reflection-free value descriptor for [ResetPasswordData] (arrrrny/zorphy#1167).
final class _ResetPasswordDataDescriptor
    implements ZorphyValueDescriptor<ResetPasswordData> {
  const _ResetPasswordDataDescriptor._();

  String get typeName {
    return 'ResetPasswordData';
  }

  List<Field<ResetPasswordData, Object?>> get fields {
    return [
      Field<ResetPasswordData, Object?>(
        'resetPassword',
        (entity) => entity.resetPassword,
        (entity, value) =>
            entity.copyWith(resetPassword: value as ResetPasswordResult),
      ),
    ];
  }

  Map<String, Object?> toWire(ResetPasswordData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ResetPasswordData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ResetPasswordData.fromWire(raw, mode: mode);
  }

  Field<ResetPasswordData, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}
