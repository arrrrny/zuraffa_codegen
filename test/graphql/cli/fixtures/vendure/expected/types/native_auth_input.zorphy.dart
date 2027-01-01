// dart format width=80
part of 'native_auth_input.dart';

// ignore_for_file: type=lint
final class NativeAuthInput
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const NativeAuthInput.fromTrusted({
    required this.password,
    required this.username,
  });

  final String password;

  final String username;

  static const NativeAuthInputLenses lenses = NativeAuthInputLenses();

  static const ZorphyValueDescriptor<NativeAuthInput> descriptor =
      _NativeAuthInputDescriptor._();

  static const String passwordPointer = '/password';

  static const String usernamePointer = '/username';

  NativeAuthInputCopyWith get copyWith => _NativeAuthInputCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NativeAuthInput &&
        this.password == other.password &&
        this.username == other.username;
  }

  @override
  int get hashCode => Object.hashAll([password, username]);

  @override
  String toString() =>
      'NativeAuthInput(password: ${password}, username: ${username})';

  static ZorphyBoundaryResult<NativeAuthInput> fromWire(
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
      return BoundaryErr<NativeAuthInput>(
        targetType: 'NativeAuthInput',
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
        if (!<String>{'password', 'username'}.contains(key)) {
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
    final Object? raw_password = rawMap['password'];
    final String? _password = _boundaryAs<String>(
      raw_password,
      passwordPointer,
      violations,
    );
    final Object? raw_username = rawMap['username'];
    final String? _username = _boundaryAs<String>(
      raw_username,
      usernamePointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<NativeAuthInput>(
        targetType: 'NativeAuthInput',
        violations: violations,
      );
    }
    return BoundaryOk<NativeAuthInput>(
      NativeAuthInput.fromTrusted(password: _password!, username: _username!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding NativeAuthInput',
      );
    }
    final map = <String, Object?>{};
    map['password'] = this.password;
    map['username'] = this.username;
    return map;
  }

  static ZorphyBoundaryResult<NativeAuthInput> fromJson(
    Map<String, dynamic> json,
  ) {
    return NativeAuthInput.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [NativeAuthInput].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<NativeAuthInput, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      passwordPointer => ZorphyLens<NativeAuthInput, Object?>(
        path: passwordPointer,
        get: (root) => root.password,
        set: (root, value) => root.copyWith(password: value as String),
      ),
      usernamePointer => ZorphyLens<NativeAuthInput, Object?>(
        path: usernamePointer,
        get: (root) => root.username,
        set: (root, value) => root.copyWith(username: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class NativeAuthInputCopyWith {
  NativeAuthInput call({String? password, String? username});
}

final class _NativeAuthInputCopyWith implements NativeAuthInputCopyWith {
  const _NativeAuthInputCopyWith(this._value);

  final NativeAuthInput _value;

  @override
  NativeAuthInput call({Object? password, Object? username}) {
    _value;
    return NativeAuthInput.fromTrusted(
      password: password == null ? _value.password : password as String,
      username: username == null ? _value.username : username as String,
    );
  }
}

class NativeAuthInputMockData {
  NativeAuthInputMockData._();

  static NativeAuthInput single({int seed = 0, int depth = 0}) {
    return NativeAuthInput.fromTrusted(
      password: 'password-${seed}',
      username: 'username-${seed}',
    );
  }

  static NativeAuthInput? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<NativeAuthInput> list({int count = 10}) {
    return List<NativeAuthInput>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class NativeAuthInputWireFixtures {
  NativeAuthInputWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return NativeAuthInputMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('password'));
    maps.add(Map<String, Object?>.of(base)..['password'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('username'));
    maps.add(Map<String, Object?>.of(base)..['username'] = 12345);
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

/// Typed lenses over [NativeAuthInput] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `NativeAuthInput.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class NativeAuthInputLenses {
  const NativeAuthInputLenses();

  ZorphyLens<NativeAuthInput, String> get password =>
      const ZorphyLens<NativeAuthInput, String>(
        path: NativeAuthInput.passwordPointer,
        get: _getPassword,
        set: _setPassword,
      );

  static String _getPassword(NativeAuthInput root) => root.password;

  static NativeAuthInput _setPassword(NativeAuthInput root, String value) =>
      root.copyWith(password: value);

  ZorphyLens<NativeAuthInput, String> get username =>
      const ZorphyLens<NativeAuthInput, String>(
        path: NativeAuthInput.usernamePointer,
        get: _getUsername,
        set: _setUsername,
      );

  static String _getUsername(NativeAuthInput root) => root.username;

  static NativeAuthInput _setUsername(NativeAuthInput root, String value) =>
      root.copyWith(username: value);
}

/// Typed field descriptors over [NativeAuthInput] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `NativeAuthInputFields.all`.
abstract final class NativeAuthInputFields {
  static const ZorphyField<NativeAuthInput, String> password =
      ZorphyField<NativeAuthInput, String>(
        name: 'password',
        jsonKey: 'password',
        pointer: NativeAuthInput.passwordPointer,
        get: _getPassword,
        set: _setPassword,
      );

  static const ZorphyField<NativeAuthInput, String> username =
      ZorphyField<NativeAuthInput, String>(
        name: 'username',
        jsonKey: 'username',
        pointer: NativeAuthInput.usernamePointer,
        get: _getUsername,
        set: _setUsername,
      );

  static final List<ZorphyField<NativeAuthInput, Object?>> all =
      List.unmodifiable([password.asObject, username.asObject]);

  static String _getPassword(NativeAuthInput root) => root.password;

  static NativeAuthInput _setPassword(NativeAuthInput root, String value) =>
      root.copyWith(password: value);

  static String _getUsername(NativeAuthInput root) => root.username;

  static NativeAuthInput _setUsername(NativeAuthInput root, String value) =>
      root.copyWith(username: value);
}

/// The reflection-free value descriptor for [NativeAuthInput] (arrrrny/zorphy#1167).
final class _NativeAuthInputDescriptor
    implements ZorphyValueDescriptor<NativeAuthInput> {
  const _NativeAuthInputDescriptor._();

  static final List<ZorphyDescriptorField<NativeAuthInput, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<NativeAuthInput, Object?>(
      'password',
      (entity) => entity.password,
      (entity, value) => entity.copyWith(password: value as String),
    )),
    (ZorphyDescriptorField<NativeAuthInput, Object?>(
      'username',
      (entity) => entity.username,
      (entity, value) => entity.copyWith(username: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    NativeAuthInput.passwordPointer,
    NativeAuthInput.usernamePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    NativeAuthInput.passwordPointer,
    NativeAuthInput.usernamePointer,
  ];

  String get typeName {
    return 'NativeAuthInput';
  }

  List<ZorphyDescriptorField<NativeAuthInput, Object?>> get fields {
    return [
      ZorphyDescriptorField<NativeAuthInput, Object?>(
        'password',
        (entity) => entity.password,
        (entity, value) => entity.copyWith(password: value as String),
      ),
      ZorphyDescriptorField<NativeAuthInput, Object?>(
        'username',
        (entity) => entity.username,
        (entity, value) => entity.copyWith(username: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(NativeAuthInput entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<NativeAuthInput> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return NativeAuthInput.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<NativeAuthInput, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<NativeAuthInput, Object?>? _descriptorByPointer(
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
