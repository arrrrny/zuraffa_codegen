// dart format width=80
part of 'password_reset_token_expired_error.dart';

// ignore_for_file: type=lint
final class PasswordResetTokenExpiredError
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const PasswordResetTokenExpiredError.fromTrusted({
    required this.errorCode,
    required this.message,
  });

  final ErrorCode errorCode;

  final String message;

  static const PasswordResetTokenExpiredErrorLenses lenses =
      PasswordResetTokenExpiredErrorLenses();

  static const ZorphyValueDescriptor<PasswordResetTokenExpiredError>
  descriptor = _PasswordResetTokenExpiredErrorDescriptor._();

  static const String errorCodePointer = '/errorCode';

  static const String messagePointer = '/message';

  PasswordResetTokenExpiredErrorCopyWith get copyWith =>
      _PasswordResetTokenExpiredErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PasswordResetTokenExpiredError &&
        this.errorCode == other.errorCode &&
        this.message == other.message;
  }

  @override
  int get hashCode => Object.hashAll([errorCode, message]);

  @override
  String toString() =>
      'PasswordResetTokenExpiredError(errorCode: ${errorCode}, message: ${message})';

  static ZorphyBoundaryResult<PasswordResetTokenExpiredError> fromWire(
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
      return BoundaryErr<PasswordResetTokenExpiredError>(
        targetType: 'PasswordResetTokenExpiredError',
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
        if (!<String>{'errorCode', 'message'}.contains(key)) {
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
    final Object? raw_errorCode = rawMap['errorCode'];
    final ErrorCode? _errorCode = ZorphyPatchWire.enumByName<ErrorCode>(
      ErrorCode.values,
      raw_errorCode,
      errorCodePointer,
      violations,
    );
    final Object? raw_message = rawMap['message'];
    final String? _message = _boundaryAs<String>(
      raw_message,
      messagePointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<PasswordResetTokenExpiredError>(
        targetType: 'PasswordResetTokenExpiredError',
        violations: violations,
      );
    }
    return BoundaryOk<PasswordResetTokenExpiredError>(
      PasswordResetTokenExpiredError.fromTrusted(
        errorCode: _errorCode!,
        message: _message!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding PasswordResetTokenExpiredError',
      );
    }
    final map = <String, Object?>{};
    map['errorCode'] = this.errorCode.name;
    map['message'] = this.message;
    return map;
  }

  static ZorphyBoundaryResult<PasswordResetTokenExpiredError> fromJson(
    Map<String, dynamic> json,
  ) {
    return PasswordResetTokenExpiredError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [PasswordResetTokenExpiredError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<PasswordResetTokenExpiredError, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      errorCodePointer => ZorphyLens<PasswordResetTokenExpiredError, Object?>(
        path: errorCodePointer,
        get: (root) => root.errorCode,
        set: (root, value) => root.copyWith(errorCode: value as ErrorCode),
      ),
      messagePointer => ZorphyLens<PasswordResetTokenExpiredError, Object?>(
        path: messagePointer,
        get: (root) => root.message,
        set: (root, value) => root.copyWith(message: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class PasswordResetTokenExpiredErrorCopyWith {
  PasswordResetTokenExpiredError call({ErrorCode? errorCode, String? message});
}

final class _PasswordResetTokenExpiredErrorCopyWith
    implements PasswordResetTokenExpiredErrorCopyWith {
  const _PasswordResetTokenExpiredErrorCopyWith(this._value);

  final PasswordResetTokenExpiredError _value;

  @override
  PasswordResetTokenExpiredError call({Object? errorCode, Object? message}) {
    _value;
    return PasswordResetTokenExpiredError.fromTrusted(
      errorCode: errorCode == null ? _value.errorCode : errorCode as ErrorCode,
      message: message == null ? _value.message : message as String,
    );
  }
}

class PasswordResetTokenExpiredErrorMockData {
  PasswordResetTokenExpiredErrorMockData._();

  static PasswordResetTokenExpiredError single({int seed = 0, int depth = 0}) {
    return PasswordResetTokenExpiredError.fromTrusted(
      errorCode: ErrorCode.values[seed % ErrorCode.values.length],
      message: 'message-${seed}',
    );
  }

  static PasswordResetTokenExpiredError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<PasswordResetTokenExpiredError> list({int count = 10}) {
    return List<PasswordResetTokenExpiredError>.generate(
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

/// Typed lenses over [PasswordResetTokenExpiredError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `PasswordResetTokenExpiredError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class PasswordResetTokenExpiredErrorLenses {
  const PasswordResetTokenExpiredErrorLenses();

  ZorphyLens<PasswordResetTokenExpiredError, ErrorCode> get errorCode =>
      const ZorphyLens<PasswordResetTokenExpiredError, ErrorCode>(
        path: PasswordResetTokenExpiredError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static ErrorCode _getErrorCode(PasswordResetTokenExpiredError root) =>
      root.errorCode;

  static PasswordResetTokenExpiredError _setErrorCode(
    PasswordResetTokenExpiredError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  ZorphyLens<PasswordResetTokenExpiredError, String> get message =>
      const ZorphyLens<PasswordResetTokenExpiredError, String>(
        path: PasswordResetTokenExpiredError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static String _getMessage(PasswordResetTokenExpiredError root) =>
      root.message;

  static PasswordResetTokenExpiredError _setMessage(
    PasswordResetTokenExpiredError root,
    String value,
  ) => root.copyWith(message: value);
}

/// Typed field descriptors over [PasswordResetTokenExpiredError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `PasswordResetTokenExpiredErrorFields.all`.
abstract final class PasswordResetTokenExpiredErrorFields {
  static const ZorphyField<PasswordResetTokenExpiredError, ErrorCode>
  errorCode = ZorphyField<PasswordResetTokenExpiredError, ErrorCode>(
    name: 'errorCode',
    jsonKey: 'errorCode',
    pointer: PasswordResetTokenExpiredError.errorCodePointer,
    get: _getErrorCode,
    set: _setErrorCode,
  );

  static const ZorphyField<PasswordResetTokenExpiredError, String> message =
      ZorphyField<PasswordResetTokenExpiredError, String>(
        name: 'message',
        jsonKey: 'message',
        pointer: PasswordResetTokenExpiredError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static final List<ZorphyField<PasswordResetTokenExpiredError, Object?>> all =
      List.unmodifiable([errorCode.asObject, message.asObject]);

  static ErrorCode _getErrorCode(PasswordResetTokenExpiredError root) =>
      root.errorCode;

  static PasswordResetTokenExpiredError _setErrorCode(
    PasswordResetTokenExpiredError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  static String _getMessage(PasswordResetTokenExpiredError root) =>
      root.message;

  static PasswordResetTokenExpiredError _setMessage(
    PasswordResetTokenExpiredError root,
    String value,
  ) => root.copyWith(message: value);
}

/// The reflection-free value descriptor for [PasswordResetTokenExpiredError] (arrrrny/zorphy#1167).
final class _PasswordResetTokenExpiredErrorDescriptor
    implements ZorphyValueDescriptor<PasswordResetTokenExpiredError> {
  const _PasswordResetTokenExpiredErrorDescriptor._();

  String get typeName {
    return 'PasswordResetTokenExpiredError';
  }

  List<Field<PasswordResetTokenExpiredError, Object?>> get fields {
    return [
      Field<PasswordResetTokenExpiredError, Object?>(
        'errorCode',
        (entity) => entity.errorCode,
        (entity, value) => entity.copyWith(errorCode: value as ErrorCode),
      ),
      Field<PasswordResetTokenExpiredError, Object?>(
        'message',
        (entity) => entity.message,
        (entity, value) => entity.copyWith(message: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(PasswordResetTokenExpiredError entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<PasswordResetTokenExpiredError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return PasswordResetTokenExpiredError.fromWire(raw, mode: mode);
  }

  Field<PasswordResetTokenExpiredError, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}
