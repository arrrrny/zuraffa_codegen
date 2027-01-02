// dart format width=80
part of 'invalid_credentials_error.dart';

// ignore_for_file: type=lint
final class InvalidCredentialsError
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const InvalidCredentialsError.fromTrusted({
    required this.authenticationError,
    required this.errorCode,
    required this.message,
  });

  final String authenticationError;

  final ErrorCode errorCode;

  final String message;

  static const InvalidCredentialsErrorLenses lenses =
      InvalidCredentialsErrorLenses();

  static const ZorphyValueDescriptor<InvalidCredentialsError> descriptor =
      _InvalidCredentialsErrorDescriptor._();

  static const String authenticationErrorPointer = '/authenticationError';

  static const String errorCodePointer = '/errorCode';

  static const String messagePointer = '/message';

  InvalidCredentialsErrorCopyWith get copyWith =>
      _InvalidCredentialsErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is InvalidCredentialsError &&
        this.authenticationError == other.authenticationError &&
        this.errorCode == other.errorCode &&
        this.message == other.message;
  }

  @override
  int get hashCode => Object.hashAll([authenticationError, errorCode, message]);

  @override
  String toString() =>
      'InvalidCredentialsError(authenticationError: ${authenticationError}, errorCode: ${errorCode}, message: ${message})';

  static ZorphyBoundaryResult<InvalidCredentialsError> fromWire(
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
      return BoundaryErr<InvalidCredentialsError>(
        targetType: 'InvalidCredentialsError',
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
        if (!<String>{
          'authenticationError',
          'errorCode',
          'message',
        }.contains(key)) {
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
    final Object? raw_authenticationError = rawMap['authenticationError'];
    final String? _authenticationError = _boundaryAs<String>(
      raw_authenticationError,
      authenticationErrorPointer,
      violations,
    );
    final Object? raw_errorCode = rawMap['errorCode'];
    final ErrorCode? _errorCode = _boundaryEnumFromWire<ErrorCode>(
      ErrorCode.values,
      raw_errorCode,
      (v) => ErrorCode.fromWire(v),
      errorCodePointer,
      violations,
      mode: mode,
    );
    final Object? raw_message = rawMap['message'];
    final String? _message = _boundaryAs<String>(
      raw_message,
      messagePointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<InvalidCredentialsError>(
        targetType: 'InvalidCredentialsError',
        violations: violations,
      );
    }
    return BoundaryOk<InvalidCredentialsError>(
      InvalidCredentialsError.fromTrusted(
        authenticationError: _authenticationError!,
        errorCode: _errorCode!,
        message: _message!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding InvalidCredentialsError',
      );
    }
    final map = <String, Object?>{};
    map['authenticationError'] = this.authenticationError;
    map['errorCode'] = this.errorCode.toWire();
    map['message'] = this.message;
    return map;
  }

  static ZorphyBoundaryResult<InvalidCredentialsError> fromJson(
    Map<String, dynamic> json,
  ) {
    return InvalidCredentialsError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [InvalidCredentialsError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<InvalidCredentialsError, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      authenticationErrorPointer =>
        ZorphyLens<InvalidCredentialsError, Object?>(
          path: authenticationErrorPointer,
          get: (root) => root.authenticationError,
          set: (root, value) =>
              root.copyWith(authenticationError: value as String),
        ),
      errorCodePointer => ZorphyLens<InvalidCredentialsError, Object?>(
        path: errorCodePointer,
        get: (root) => root.errorCode,
        set: (root, value) => root.copyWith(errorCode: value as ErrorCode),
      ),
      messagePointer => ZorphyLens<InvalidCredentialsError, Object?>(
        path: messagePointer,
        get: (root) => root.message,
        set: (root, value) => root.copyWith(message: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class InvalidCredentialsErrorCopyWith {
  InvalidCredentialsError call({
    String? authenticationError,
    ErrorCode? errorCode,
    String? message,
  });
}

final class _InvalidCredentialsErrorCopyWith
    implements InvalidCredentialsErrorCopyWith {
  const _InvalidCredentialsErrorCopyWith(this._value);

  final InvalidCredentialsError _value;

  @override
  InvalidCredentialsError call({
    Object? authenticationError,
    Object? errorCode,
    Object? message,
  }) {
    _value;
    return InvalidCredentialsError.fromTrusted(
      authenticationError: authenticationError == null
          ? _value.authenticationError
          : authenticationError as String,
      errorCode: errorCode == null ? _value.errorCode : errorCode as ErrorCode,
      message: message == null ? _value.message : message as String,
    );
  }
}

class InvalidCredentialsErrorMockData {
  InvalidCredentialsErrorMockData._();

  static InvalidCredentialsError single({int seed = 0, int depth = 0}) {
    return InvalidCredentialsError.fromTrusted(
      authenticationError: 'authenticationerror-${seed}',
      errorCode: ErrorCode.values[seed % ErrorCode.values.length],
      message: 'message-${seed}',
    );
  }

  static InvalidCredentialsError? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<InvalidCredentialsError> list({int count = 10}) {
    return List<InvalidCredentialsError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class InvalidCredentialsErrorWireFixtures {
  InvalidCredentialsErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return InvalidCredentialsErrorMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('authenticationError'));
    maps.add(Map<String, Object?>.of(base)..['authenticationError'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('errorCode'));
    maps.add(Map<String, Object?>.of(base)..remove('message'));
    maps.add(Map<String, Object?>.of(base)..['message'] = 12345);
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

T? _boundaryEnumFromWire<T extends Enum>(
  List<T> values,
  Object? raw,
  T? Function(String) parse,
  String path,
  List<FieldViolation> violations, {
  T? unknownValue = null,
  ZorphyWireMode mode = ZorphyWireMode.tolerant,
}) {
  if (raw is String) {
    try {
      final parsed = parse(raw);
      if (parsed != null) {
        return parsed;
      }
    } on Object {
      return ZorphyPatchWire.enumByName<T>(
        values,
        raw,
        path,
        violations,
        unknownValue: unknownValue,
        mode: mode,
      );
    }
  }
  return ZorphyPatchWire.enumByName<T>(
    values,
    raw,
    path,
    violations,
    unknownValue: unknownValue,
    mode: mode,
  );
}

/// Typed lenses over [InvalidCredentialsError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `InvalidCredentialsError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class InvalidCredentialsErrorLenses {
  const InvalidCredentialsErrorLenses();

  ZorphyLens<InvalidCredentialsError, String> get authenticationError =>
      const ZorphyLens<InvalidCredentialsError, String>(
        path: InvalidCredentialsError.authenticationErrorPointer,
        get: _getAuthenticationError,
        set: _setAuthenticationError,
      );

  static String _getAuthenticationError(InvalidCredentialsError root) =>
      root.authenticationError;

  static InvalidCredentialsError _setAuthenticationError(
    InvalidCredentialsError root,
    String value,
  ) => root.copyWith(authenticationError: value);

  ZorphyLens<InvalidCredentialsError, ErrorCode> get errorCode =>
      const ZorphyLens<InvalidCredentialsError, ErrorCode>(
        path: InvalidCredentialsError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static ErrorCode _getErrorCode(InvalidCredentialsError root) =>
      root.errorCode;

  static InvalidCredentialsError _setErrorCode(
    InvalidCredentialsError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  ZorphyLens<InvalidCredentialsError, String> get message =>
      const ZorphyLens<InvalidCredentialsError, String>(
        path: InvalidCredentialsError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static String _getMessage(InvalidCredentialsError root) => root.message;

  static InvalidCredentialsError _setMessage(
    InvalidCredentialsError root,
    String value,
  ) => root.copyWith(message: value);
}

/// Typed field descriptors over [InvalidCredentialsError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `InvalidCredentialsErrorFields.all`.
abstract final class InvalidCredentialsErrorFields {
  static const ZorphyField<InvalidCredentialsError, String>
  authenticationError = ZorphyField<InvalidCredentialsError, String>(
    name: 'authenticationError',
    jsonKey: 'authenticationError',
    pointer: InvalidCredentialsError.authenticationErrorPointer,
    get: _getAuthenticationError,
    set: _setAuthenticationError,
  );

  static const ZorphyField<InvalidCredentialsError, ErrorCode> errorCode =
      ZorphyField<InvalidCredentialsError, ErrorCode>(
        name: 'errorCode',
        jsonKey: 'errorCode',
        pointer: InvalidCredentialsError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static const ZorphyField<InvalidCredentialsError, String> message =
      ZorphyField<InvalidCredentialsError, String>(
        name: 'message',
        jsonKey: 'message',
        pointer: InvalidCredentialsError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static final List<ZorphyField<InvalidCredentialsError, Object?>> all =
      List.unmodifiable([
        authenticationError.asObject,
        errorCode.asObject,
        message.asObject,
      ]);

  static String _getAuthenticationError(InvalidCredentialsError root) =>
      root.authenticationError;

  static InvalidCredentialsError _setAuthenticationError(
    InvalidCredentialsError root,
    String value,
  ) => root.copyWith(authenticationError: value);

  static ErrorCode _getErrorCode(InvalidCredentialsError root) =>
      root.errorCode;

  static InvalidCredentialsError _setErrorCode(
    InvalidCredentialsError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  static String _getMessage(InvalidCredentialsError root) => root.message;

  static InvalidCredentialsError _setMessage(
    InvalidCredentialsError root,
    String value,
  ) => root.copyWith(message: value);
}

/// The reflection-free value descriptor for [InvalidCredentialsError] (arrrrny/zorphy#1167).
final class _InvalidCredentialsErrorDescriptor
    implements ZorphyValueDescriptor<InvalidCredentialsError> {
  const _InvalidCredentialsErrorDescriptor._();

  static final List<ZorphyDescriptorField<InvalidCredentialsError, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<InvalidCredentialsError, Object?>(
      'authenticationError',
      (entity) => entity.authenticationError,
      (entity, value) => entity.copyWith(authenticationError: value as String),
    )),
    (ZorphyDescriptorField<InvalidCredentialsError, Object?>(
      'errorCode',
      (entity) => entity.errorCode,
      (entity, value) => entity.copyWith(errorCode: value as ErrorCode),
    )),
    (ZorphyDescriptorField<InvalidCredentialsError, Object?>(
      'message',
      (entity) => entity.message,
      (entity, value) => entity.copyWith(message: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    InvalidCredentialsError.authenticationErrorPointer,
    InvalidCredentialsError.errorCodePointer,
    InvalidCredentialsError.messagePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    InvalidCredentialsError.authenticationErrorPointer,
    InvalidCredentialsError.errorCodePointer,
    InvalidCredentialsError.messagePointer,
  ];

  String get typeName {
    return 'InvalidCredentialsError';
  }

  List<ZorphyDescriptorField<InvalidCredentialsError, Object?>> get fields {
    return [
      ZorphyDescriptorField<InvalidCredentialsError, Object?>(
        'authenticationError',
        (entity) => entity.authenticationError,
        (entity, value) =>
            entity.copyWith(authenticationError: value as String),
      ),
      ZorphyDescriptorField<InvalidCredentialsError, Object?>(
        'errorCode',
        (entity) => entity.errorCode,
        (entity, value) => entity.copyWith(errorCode: value as ErrorCode),
      ),
      ZorphyDescriptorField<InvalidCredentialsError, Object?>(
        'message',
        (entity) => entity.message,
        (entity, value) => entity.copyWith(message: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(InvalidCredentialsError entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<InvalidCredentialsError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return InvalidCredentialsError.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<InvalidCredentialsError, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<InvalidCredentialsError, Object?>?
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
