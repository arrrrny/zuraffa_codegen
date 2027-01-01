// dart format width=80
part of 'identifier_change_token_invalid_error.dart';

// ignore_for_file: type=lint
final class IdentifierChangeTokenInvalidError
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const IdentifierChangeTokenInvalidError.fromTrusted({
    required this.errorCode,
    required this.message,
  });

  final ErrorCode errorCode;

  final String message;

  static const IdentifierChangeTokenInvalidErrorLenses lenses =
      IdentifierChangeTokenInvalidErrorLenses();

  static const ZorphyValueDescriptor<IdentifierChangeTokenInvalidError>
  descriptor = _IdentifierChangeTokenInvalidErrorDescriptor._();

  static const String errorCodePointer = '/errorCode';

  static const String messagePointer = '/message';

  IdentifierChangeTokenInvalidErrorCopyWith get copyWith =>
      _IdentifierChangeTokenInvalidErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is IdentifierChangeTokenInvalidError &&
        this.errorCode == other.errorCode &&
        this.message == other.message;
  }

  @override
  int get hashCode => Object.hashAll([errorCode, message]);

  @override
  String toString() =>
      'IdentifierChangeTokenInvalidError(errorCode: ${errorCode}, message: ${message})';

  static ZorphyBoundaryResult<IdentifierChangeTokenInvalidError> fromWire(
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
      return BoundaryErr<IdentifierChangeTokenInvalidError>(
        targetType: 'IdentifierChangeTokenInvalidError',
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
      return BoundaryErr<IdentifierChangeTokenInvalidError>(
        targetType: 'IdentifierChangeTokenInvalidError',
        violations: violations,
      );
    }
    return BoundaryOk<IdentifierChangeTokenInvalidError>(
      IdentifierChangeTokenInvalidError.fromTrusted(
        errorCode: _errorCode!,
        message: _message!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding IdentifierChangeTokenInvalidError',
      );
    }
    final map = <String, Object?>{};
    map['errorCode'] = this.errorCode.name;
    map['message'] = this.message;
    return map;
  }

  static ZorphyBoundaryResult<IdentifierChangeTokenInvalidError> fromJson(
    Map<String, dynamic> json,
  ) {
    return IdentifierChangeTokenInvalidError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [IdentifierChangeTokenInvalidError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<IdentifierChangeTokenInvalidError, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      errorCodePointer =>
        ZorphyLens<IdentifierChangeTokenInvalidError, Object?>(
          path: errorCodePointer,
          get: (root) => root.errorCode,
          set: (root, value) => root.copyWith(errorCode: value as ErrorCode),
        ),
      messagePointer => ZorphyLens<IdentifierChangeTokenInvalidError, Object?>(
        path: messagePointer,
        get: (root) => root.message,
        set: (root, value) => root.copyWith(message: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class IdentifierChangeTokenInvalidErrorCopyWith {
  IdentifierChangeTokenInvalidError call({
    ErrorCode? errorCode,
    String? message,
  });
}

final class _IdentifierChangeTokenInvalidErrorCopyWith
    implements IdentifierChangeTokenInvalidErrorCopyWith {
  const _IdentifierChangeTokenInvalidErrorCopyWith(this._value);

  final IdentifierChangeTokenInvalidError _value;

  @override
  IdentifierChangeTokenInvalidError call({Object? errorCode, Object? message}) {
    _value;
    return IdentifierChangeTokenInvalidError.fromTrusted(
      errorCode: errorCode == null ? _value.errorCode : errorCode as ErrorCode,
      message: message == null ? _value.message : message as String,
    );
  }
}

class IdentifierChangeTokenInvalidErrorMockData {
  IdentifierChangeTokenInvalidErrorMockData._();

  static IdentifierChangeTokenInvalidError single({
    int seed = 0,
    int depth = 0,
  }) {
    return IdentifierChangeTokenInvalidError.fromTrusted(
      errorCode: ErrorCode.values[seed % ErrorCode.values.length],
      message: 'message-${seed}',
    );
  }

  static IdentifierChangeTokenInvalidError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<IdentifierChangeTokenInvalidError> list({int count = 10}) {
    return List<IdentifierChangeTokenInvalidError>.generate(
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

/// Typed lenses over [IdentifierChangeTokenInvalidError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `IdentifierChangeTokenInvalidError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class IdentifierChangeTokenInvalidErrorLenses {
  const IdentifierChangeTokenInvalidErrorLenses();

  ZorphyLens<IdentifierChangeTokenInvalidError, ErrorCode> get errorCode =>
      const ZorphyLens<IdentifierChangeTokenInvalidError, ErrorCode>(
        path: IdentifierChangeTokenInvalidError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static ErrorCode _getErrorCode(IdentifierChangeTokenInvalidError root) =>
      root.errorCode;

  static IdentifierChangeTokenInvalidError _setErrorCode(
    IdentifierChangeTokenInvalidError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  ZorphyLens<IdentifierChangeTokenInvalidError, String> get message =>
      const ZorphyLens<IdentifierChangeTokenInvalidError, String>(
        path: IdentifierChangeTokenInvalidError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static String _getMessage(IdentifierChangeTokenInvalidError root) =>
      root.message;

  static IdentifierChangeTokenInvalidError _setMessage(
    IdentifierChangeTokenInvalidError root,
    String value,
  ) => root.copyWith(message: value);
}

/// Typed field descriptors over [IdentifierChangeTokenInvalidError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `IdentifierChangeTokenInvalidErrorFields.all`.
abstract final class IdentifierChangeTokenInvalidErrorFields {
  static const ZorphyField<IdentifierChangeTokenInvalidError, ErrorCode>
  errorCode = ZorphyField<IdentifierChangeTokenInvalidError, ErrorCode>(
    name: 'errorCode',
    jsonKey: 'errorCode',
    pointer: IdentifierChangeTokenInvalidError.errorCodePointer,
    get: _getErrorCode,
    set: _setErrorCode,
  );

  static const ZorphyField<IdentifierChangeTokenInvalidError, String> message =
      ZorphyField<IdentifierChangeTokenInvalidError, String>(
        name: 'message',
        jsonKey: 'message',
        pointer: IdentifierChangeTokenInvalidError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static final List<ZorphyField<IdentifierChangeTokenInvalidError, Object?>>
  all = List.unmodifiable([errorCode.asObject, message.asObject]);

  static ErrorCode _getErrorCode(IdentifierChangeTokenInvalidError root) =>
      root.errorCode;

  static IdentifierChangeTokenInvalidError _setErrorCode(
    IdentifierChangeTokenInvalidError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  static String _getMessage(IdentifierChangeTokenInvalidError root) =>
      root.message;

  static IdentifierChangeTokenInvalidError _setMessage(
    IdentifierChangeTokenInvalidError root,
    String value,
  ) => root.copyWith(message: value);
}

/// The reflection-free value descriptor for [IdentifierChangeTokenInvalidError] (arrrrny/zorphy#1167).
final class _IdentifierChangeTokenInvalidErrorDescriptor
    implements ZorphyValueDescriptor<IdentifierChangeTokenInvalidError> {
  const _IdentifierChangeTokenInvalidErrorDescriptor._();

  String get typeName {
    return 'IdentifierChangeTokenInvalidError';
  }

  List<Field<IdentifierChangeTokenInvalidError, Object?>> get fields {
    return [
      Field<IdentifierChangeTokenInvalidError, Object?>(
        'errorCode',
        (entity) => entity.errorCode,
        (entity, value) => entity.copyWith(errorCode: value as ErrorCode),
      ),
      Field<IdentifierChangeTokenInvalidError, Object?>(
        'message',
        (entity) => entity.message,
        (entity, value) => entity.copyWith(message: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(IdentifierChangeTokenInvalidError entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<IdentifierChangeTokenInvalidError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return IdentifierChangeTokenInvalidError.fromWire(raw, mode: mode);
  }

  Field<IdentifierChangeTokenInvalidError, Object?>? fieldByPath(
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
