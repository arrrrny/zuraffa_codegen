// dart format width=80
part of 'verify_customer_account_operation.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class VerifyCustomerAccountVariables
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const VerifyCustomerAccountVariables.fromTrusted({
    required this.token,
    this.password,
  });

  final String token;

  final String? password;

  static const VerifyCustomerAccountVariablesLenses lenses =
      VerifyCustomerAccountVariablesLenses();

  static const ZorphyValueDescriptor<VerifyCustomerAccountVariables>
  descriptor = _VerifyCustomerAccountVariablesDescriptor._();

  static const String tokenPointer = '/token';

  static const String passwordPointer = '/password';

  VerifyCustomerAccountVariablesCopyWith get copyWith =>
      _VerifyCustomerAccountVariablesCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VerifyCustomerAccountVariables &&
        this.token == other.token &&
        this.password == other.password;
  }

  @override
  int get hashCode => Object.hashAll([token, password]);

  @override
  String toString() =>
      'VerifyCustomerAccountVariables(token: ${token}, password: ${password})';

  static ZorphyBoundaryResult<VerifyCustomerAccountVariables> fromWire(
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
      return BoundaryErr<VerifyCustomerAccountVariables>(
        targetType: 'VerifyCustomerAccountVariables',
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
    String? _password;
    if (raw_password != null) {
      _password = _boundaryAs<String>(
        raw_password,
        passwordPointer,
        violations,
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<VerifyCustomerAccountVariables>(
        targetType: 'VerifyCustomerAccountVariables',
        violations: violations,
      );
    }
    return BoundaryOk<VerifyCustomerAccountVariables>(
      VerifyCustomerAccountVariables.fromTrusted(
        token: _token!,
        password: _password,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding VerifyCustomerAccountVariables',
      );
    }
    final map = <String, Object?>{};
    map['token'] = this.token;
    final _password = this.password;
    if (_password != null) {
      map['password'] = _password;
    }
    return map;
  }

  static ZorphyBoundaryResult<VerifyCustomerAccountVariables> fromJson(
    Map<String, dynamic> json,
  ) {
    return VerifyCustomerAccountVariables.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [VerifyCustomerAccountVariables].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<VerifyCustomerAccountVariables, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      tokenPointer => ZorphyLens<VerifyCustomerAccountVariables, Object?>(
        path: tokenPointer,
        get: (root) => root.token,
        set: (root, value) => root.copyWith(token: value as String),
      ),
      passwordPointer => ZorphyLens<VerifyCustomerAccountVariables, Object?>(
        path: passwordPointer,
        get: (root) => root.password,
        set: (root, value) => root.copyWith(password: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class VerifyCustomerAccountVariablesCopyWith {
  VerifyCustomerAccountVariables call({
    String? token,
    Object? password = _sentinel,
  });
}

final class _VerifyCustomerAccountVariablesCopyWith
    implements VerifyCustomerAccountVariablesCopyWith {
  const _VerifyCustomerAccountVariablesCopyWith(this._value);

  final VerifyCustomerAccountVariables _value;

  @override
  VerifyCustomerAccountVariables call({
    Object? token,
    Object? password = _sentinel,
  }) {
    _value;
    return VerifyCustomerAccountVariables.fromTrusted(
      token: token == null ? _value.token : token as String,
      password: _zorphyCopyWithIdentical(password, _sentinel)
          ? _value.password
          : password as String?,
    );
  }
}

class VerifyCustomerAccountVariablesMockData {
  VerifyCustomerAccountVariablesMockData._();

  static VerifyCustomerAccountVariables single({int seed = 0, int depth = 0}) {
    return VerifyCustomerAccountVariables.fromTrusted(
      token: 'token-${seed}',
      password: 'password-${seed}',
    );
  }

  static VerifyCustomerAccountVariables? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<VerifyCustomerAccountVariables> list({int count = 10}) {
    return List<VerifyCustomerAccountVariables>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class VerifyCustomerAccountVariablesWireFixtures {
  VerifyCustomerAccountVariablesWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return VerifyCustomerAccountVariablesMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('token'));
    maps.add(Map<String, Object?>.of(base)..['token'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['password'] = 12345);
    return maps;
  }
}

final class VerifyCustomerAccountData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const VerifyCustomerAccountData.fromTrusted({
    required this.verifyCustomerAccount,
  });

  final VerifyCustomerAccountResult verifyCustomerAccount;

  static const VerifyCustomerAccountDataLenses lenses =
      VerifyCustomerAccountDataLenses();

  static const ZorphyValueDescriptor<VerifyCustomerAccountData> descriptor =
      _VerifyCustomerAccountDataDescriptor._();

  static const String verifyCustomerAccountPointer = '/verifyCustomerAccount';

  VerifyCustomerAccountDataCopyWith get copyWith =>
      _VerifyCustomerAccountDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VerifyCustomerAccountData &&
        this.verifyCustomerAccount == other.verifyCustomerAccount;
  }

  @override
  int get hashCode => Object.hashAll([verifyCustomerAccount]);

  @override
  String toString() =>
      'VerifyCustomerAccountData(verifyCustomerAccount: ${verifyCustomerAccount})';

  static ZorphyBoundaryResult<VerifyCustomerAccountData> fromWire(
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
      return BoundaryErr<VerifyCustomerAccountData>(
        targetType: 'VerifyCustomerAccountData',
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
        if (!<String>{'verifyCustomerAccount'}.contains(key)) {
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
    final Object? raw_verifyCustomerAccount = rawMap['verifyCustomerAccount'];
    VerifyCustomerAccountResult? _verifyCustomerAccount;
    final map_verifyCustomerAccount = _boundaryObject(
      raw_verifyCustomerAccount,
      verifyCustomerAccountPointer,
      violations,
    );
    if (map_verifyCustomerAccount != null) {
      VerifyCustomerAccountResultGraphqlWire.fromWire(
        map_verifyCustomerAccount,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _verifyCustomerAccount = _boundaryAs<VerifyCustomerAccountResult>(
            value,
            verifyCustomerAccountPointer,
            violations,
          );
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, verifyCustomerAccountPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<VerifyCustomerAccountData>(
        targetType: 'VerifyCustomerAccountData',
        violations: violations,
      );
    }
    return BoundaryOk<VerifyCustomerAccountData>(
      VerifyCustomerAccountData.fromTrusted(
        verifyCustomerAccount: _verifyCustomerAccount!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding VerifyCustomerAccountData',
      );
    }
    final map = <String, Object?>{};
    map['verifyCustomerAccount'] = this.verifyCustomerAccount.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<VerifyCustomerAccountData> fromJson(
    Map<String, dynamic> json,
  ) {
    return VerifyCustomerAccountData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [VerifyCustomerAccountData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<VerifyCustomerAccountData, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      verifyCustomerAccountPointer =>
        ZorphyLens<VerifyCustomerAccountData, Object?>(
          path: verifyCustomerAccountPointer,
          get: (root) => root.verifyCustomerAccount,
          set: (root, value) => root.copyWith(
            verifyCustomerAccount: value as VerifyCustomerAccountResult,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class VerifyCustomerAccountDataCopyWith {
  VerifyCustomerAccountData call({
    VerifyCustomerAccountResult? verifyCustomerAccount,
  });
}

final class _VerifyCustomerAccountDataCopyWith
    implements VerifyCustomerAccountDataCopyWith {
  const _VerifyCustomerAccountDataCopyWith(this._value);

  final VerifyCustomerAccountData _value;

  @override
  VerifyCustomerAccountData call({Object? verifyCustomerAccount}) {
    _value;
    return VerifyCustomerAccountData.fromTrusted(
      verifyCustomerAccount: verifyCustomerAccount == null
          ? _value.verifyCustomerAccount
          : verifyCustomerAccount as VerifyCustomerAccountResult,
    );
  }
}

class VerifyCustomerAccountDataMockData {
  VerifyCustomerAccountDataMockData._();

  static VerifyCustomerAccountData single({int seed = 0, int depth = 0}) {
    throw UnsupportedError(
      'VerifyCustomerAccountDataMockData has no seedable value: verifyCustomerAccount is VerifyCustomerAccountResult, which this emitter cannot seed',
    );
  }

  static VerifyCustomerAccountData? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<VerifyCustomerAccountData> list({int count = 10}) {
    return List<VerifyCustomerAccountData>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class VerifyCustomerAccountDataWireFixtures {
  VerifyCustomerAccountDataWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return VerifyCustomerAccountDataMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('verifyCustomerAccount'));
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

/// Typed lenses over [VerifyCustomerAccountVariables] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `VerifyCustomerAccountVariables.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class VerifyCustomerAccountVariablesLenses {
  const VerifyCustomerAccountVariablesLenses();

  ZorphyLens<VerifyCustomerAccountVariables, String> get token =>
      const ZorphyLens<VerifyCustomerAccountVariables, String>(
        path: VerifyCustomerAccountVariables.tokenPointer,
        get: _getToken,
        set: _setToken,
      );

  static String _getToken(VerifyCustomerAccountVariables root) => root.token;

  static VerifyCustomerAccountVariables _setToken(
    VerifyCustomerAccountVariables root,
    String value,
  ) => root.copyWith(token: value);

  ZorphyLens<VerifyCustomerAccountVariables, String?> get password =>
      const ZorphyLens<VerifyCustomerAccountVariables, String?>(
        path: VerifyCustomerAccountVariables.passwordPointer,
        get: _getPassword,
        set: _setPassword,
      );

  static String? _getPassword(VerifyCustomerAccountVariables root) =>
      root.password;

  static VerifyCustomerAccountVariables _setPassword(
    VerifyCustomerAccountVariables root,
    String? value,
  ) => root.copyWith(password: value);
}

/// Typed lenses over [VerifyCustomerAccountData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `VerifyCustomerAccountData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class VerifyCustomerAccountDataLenses {
  const VerifyCustomerAccountDataLenses();

  ZorphyLens<VerifyCustomerAccountData, VerifyCustomerAccountResult>
  get verifyCustomerAccount =>
      const ZorphyLens<VerifyCustomerAccountData, VerifyCustomerAccountResult>(
        path: VerifyCustomerAccountData.verifyCustomerAccountPointer,
        get: _getVerifyCustomerAccount,
        set: _setVerifyCustomerAccount,
      );

  static VerifyCustomerAccountResult _getVerifyCustomerAccount(
    VerifyCustomerAccountData root,
  ) => root.verifyCustomerAccount;

  static VerifyCustomerAccountData _setVerifyCustomerAccount(
    VerifyCustomerAccountData root,
    VerifyCustomerAccountResult value,
  ) => root.copyWith(verifyCustomerAccount: value);
}

/// Typed field descriptors over [VerifyCustomerAccountVariables] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `VerifyCustomerAccountVariablesFields.all`.
abstract final class VerifyCustomerAccountVariablesFields {
  static const ZorphyField<VerifyCustomerAccountVariables, String> token =
      ZorphyField<VerifyCustomerAccountVariables, String>(
        name: 'token',
        jsonKey: 'token',
        pointer: VerifyCustomerAccountVariables.tokenPointer,
        get: _getToken,
        set: _setToken,
      );

  static const ZorphyField<VerifyCustomerAccountVariables, String?> password =
      ZorphyField<VerifyCustomerAccountVariables, String?>(
        name: 'password',
        jsonKey: 'password',
        pointer: VerifyCustomerAccountVariables.passwordPointer,
        get: _getPassword,
        set: _setPassword,
      );

  static final List<ZorphyField<VerifyCustomerAccountVariables, Object?>> all =
      List.unmodifiable([token.asObject, password.asObject]);

  static String _getToken(VerifyCustomerAccountVariables root) => root.token;

  static VerifyCustomerAccountVariables _setToken(
    VerifyCustomerAccountVariables root,
    String value,
  ) => root.copyWith(token: value);

  static String? _getPassword(VerifyCustomerAccountVariables root) =>
      root.password;

  static VerifyCustomerAccountVariables _setPassword(
    VerifyCustomerAccountVariables root,
    String? value,
  ) => root.copyWith(password: value);
}

/// Typed field descriptors over [VerifyCustomerAccountData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `VerifyCustomerAccountDataFields.all`.
abstract final class VerifyCustomerAccountDataFields {
  static const ZorphyField<
    VerifyCustomerAccountData,
    VerifyCustomerAccountResult
  >
  verifyCustomerAccount =
      ZorphyField<VerifyCustomerAccountData, VerifyCustomerAccountResult>(
        name: 'verifyCustomerAccount',
        jsonKey: 'verifyCustomerAccount',
        pointer: VerifyCustomerAccountData.verifyCustomerAccountPointer,
        get: _getVerifyCustomerAccount,
        set: _setVerifyCustomerAccount,
      );

  static final List<ZorphyField<VerifyCustomerAccountData, Object?>> all =
      List.unmodifiable([verifyCustomerAccount.asObject]);

  static VerifyCustomerAccountResult _getVerifyCustomerAccount(
    VerifyCustomerAccountData root,
  ) => root.verifyCustomerAccount;

  static VerifyCustomerAccountData _setVerifyCustomerAccount(
    VerifyCustomerAccountData root,
    VerifyCustomerAccountResult value,
  ) => root.copyWith(verifyCustomerAccount: value);
}

/// The reflection-free value descriptor for [VerifyCustomerAccountVariables] (arrrrny/zorphy#1167).
final class _VerifyCustomerAccountVariablesDescriptor
    implements ZorphyValueDescriptor<VerifyCustomerAccountVariables> {
  const _VerifyCustomerAccountVariablesDescriptor._();

  static final List<
    ZorphyDescriptorField<VerifyCustomerAccountVariables, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<VerifyCustomerAccountVariables, Object?>(
      'token',
      (entity) => entity.token,
      (entity, value) => entity.copyWith(token: value as String),
    )),
    (ZorphyDescriptorField<VerifyCustomerAccountVariables, Object?>(
      'password',
      (entity) => entity.password,
      (entity, value) => entity.copyWith(password: value as String?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    VerifyCustomerAccountVariables.tokenPointer,
    VerifyCustomerAccountVariables.passwordPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    VerifyCustomerAccountVariables.tokenPointer,
    VerifyCustomerAccountVariables.passwordPointer,
  ];

  String get typeName {
    return 'VerifyCustomerAccountVariables';
  }

  List<ZorphyDescriptorField<VerifyCustomerAccountVariables, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<VerifyCustomerAccountVariables, Object?>(
        'token',
        (entity) => entity.token,
        (entity, value) => entity.copyWith(token: value as String),
      ),
      ZorphyDescriptorField<VerifyCustomerAccountVariables, Object?>(
        'password',
        (entity) => entity.password,
        (entity, value) => entity.copyWith(password: value as String?),
      ),
    ];
  }

  Map<String, Object?> toWire(VerifyCustomerAccountVariables entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<VerifyCustomerAccountVariables> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return VerifyCustomerAccountVariables.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<VerifyCustomerAccountVariables, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<VerifyCustomerAccountVariables, Object?>?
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

/// The reflection-free value descriptor for [VerifyCustomerAccountData] (arrrrny/zorphy#1167).
final class _VerifyCustomerAccountDataDescriptor
    implements ZorphyValueDescriptor<VerifyCustomerAccountData> {
  const _VerifyCustomerAccountDataDescriptor._();

  static final List<ZorphyDescriptorField<VerifyCustomerAccountData, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<VerifyCustomerAccountData, Object?>(
      'verifyCustomerAccount',
      (entity) => entity.verifyCustomerAccount,
      (entity, value) => entity.copyWith(
        verifyCustomerAccount: value as VerifyCustomerAccountResult,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    VerifyCustomerAccountData.verifyCustomerAccountPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    VerifyCustomerAccountData.verifyCustomerAccountPointer,
  ];

  String get typeName {
    return 'VerifyCustomerAccountData';
  }

  List<ZorphyDescriptorField<VerifyCustomerAccountData, Object?>> get fields {
    return [
      ZorphyDescriptorField<VerifyCustomerAccountData, Object?>(
        'verifyCustomerAccount',
        (entity) => entity.verifyCustomerAccount,
        (entity, value) => entity.copyWith(
          verifyCustomerAccount: value as VerifyCustomerAccountResult,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(VerifyCustomerAccountData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<VerifyCustomerAccountData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return VerifyCustomerAccountData.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<VerifyCustomerAccountData, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<VerifyCustomerAccountData, Object?>?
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
