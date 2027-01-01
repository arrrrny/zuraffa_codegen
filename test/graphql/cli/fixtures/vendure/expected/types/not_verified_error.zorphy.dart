// dart format width=80
part of 'not_verified_error.dart';

// ignore_for_file: type=lint
final class NotVerifiedError
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const NotVerifiedError.fromTrusted({
    required this.errorCode,
    required this.message,
  });

  final ErrorCode errorCode;

  final String message;

  static const NotVerifiedErrorLenses lenses = NotVerifiedErrorLenses();

  static const ZorphyValueDescriptor<NotVerifiedError> descriptor =
      _NotVerifiedErrorDescriptor._();

  static const String errorCodePointer = '/errorCode';

  static const String messagePointer = '/message';

  NotVerifiedErrorCopyWith get copyWith => _NotVerifiedErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NotVerifiedError &&
        this.errorCode == other.errorCode &&
        this.message == other.message;
  }

  @override
  int get hashCode => Object.hashAll([errorCode, message]);

  @override
  String toString() =>
      'NotVerifiedError(errorCode: ${errorCode}, message: ${message})';

  static ZorphyBoundaryResult<NotVerifiedError> fromWire(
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
      return BoundaryErr<NotVerifiedError>(
        targetType: 'NotVerifiedError',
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
      return BoundaryErr<NotVerifiedError>(
        targetType: 'NotVerifiedError',
        violations: violations,
      );
    }
    return BoundaryOk<NotVerifiedError>(
      NotVerifiedError.fromTrusted(errorCode: _errorCode!, message: _message!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding NotVerifiedError',
      );
    }
    final map = <String, Object?>{};
    map['errorCode'] = this.errorCode.name;
    map['message'] = this.message;
    return map;
  }

  static ZorphyBoundaryResult<NotVerifiedError> fromJson(
    Map<String, dynamic> json,
  ) {
    return NotVerifiedError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [NotVerifiedError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<NotVerifiedError, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      errorCodePointer => ZorphyLens<NotVerifiedError, Object?>(
        path: errorCodePointer,
        get: (root) => root.errorCode,
        set: (root, value) => root.copyWith(errorCode: value as ErrorCode),
      ),
      messagePointer => ZorphyLens<NotVerifiedError, Object?>(
        path: messagePointer,
        get: (root) => root.message,
        set: (root, value) => root.copyWith(message: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class NotVerifiedErrorCopyWith {
  NotVerifiedError call({ErrorCode? errorCode, String? message});
}

final class _NotVerifiedErrorCopyWith implements NotVerifiedErrorCopyWith {
  const _NotVerifiedErrorCopyWith(this._value);

  final NotVerifiedError _value;

  @override
  NotVerifiedError call({Object? errorCode, Object? message}) {
    _value;
    return NotVerifiedError.fromTrusted(
      errorCode: errorCode == null ? _value.errorCode : errorCode as ErrorCode,
      message: message == null ? _value.message : message as String,
    );
  }
}

class NotVerifiedErrorMockData {
  NotVerifiedErrorMockData._();

  static NotVerifiedError single({int seed = 0, int depth = 0}) {
    return NotVerifiedError.fromTrusted(
      errorCode: ErrorCode.values[seed % ErrorCode.values.length],
      message: 'message-${seed}',
    );
  }

  static NotVerifiedError? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<NotVerifiedError> list({int count = 10}) {
    return List<NotVerifiedError>.generate(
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

/// Typed lenses over [NotVerifiedError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `NotVerifiedError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class NotVerifiedErrorLenses {
  const NotVerifiedErrorLenses();

  ZorphyLens<NotVerifiedError, ErrorCode> get errorCode =>
      const ZorphyLens<NotVerifiedError, ErrorCode>(
        path: NotVerifiedError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static ErrorCode _getErrorCode(NotVerifiedError root) => root.errorCode;

  static NotVerifiedError _setErrorCode(
    NotVerifiedError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  ZorphyLens<NotVerifiedError, String> get message =>
      const ZorphyLens<NotVerifiedError, String>(
        path: NotVerifiedError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static String _getMessage(NotVerifiedError root) => root.message;

  static NotVerifiedError _setMessage(NotVerifiedError root, String value) =>
      root.copyWith(message: value);
}

/// Typed field descriptors over [NotVerifiedError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `NotVerifiedErrorFields.all`.
abstract final class NotVerifiedErrorFields {
  static const ZorphyField<NotVerifiedError, ErrorCode> errorCode =
      ZorphyField<NotVerifiedError, ErrorCode>(
        name: 'errorCode',
        jsonKey: 'errorCode',
        pointer: NotVerifiedError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static const ZorphyField<NotVerifiedError, String> message =
      ZorphyField<NotVerifiedError, String>(
        name: 'message',
        jsonKey: 'message',
        pointer: NotVerifiedError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static final List<ZorphyField<NotVerifiedError, Object?>> all =
      List.unmodifiable([errorCode.asObject, message.asObject]);

  static ErrorCode _getErrorCode(NotVerifiedError root) => root.errorCode;

  static NotVerifiedError _setErrorCode(
    NotVerifiedError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  static String _getMessage(NotVerifiedError root) => root.message;

  static NotVerifiedError _setMessage(NotVerifiedError root, String value) =>
      root.copyWith(message: value);
}

/// The reflection-free value descriptor for [NotVerifiedError] (arrrrny/zorphy#1167).
final class _NotVerifiedErrorDescriptor
    implements ZorphyValueDescriptor<NotVerifiedError> {
  const _NotVerifiedErrorDescriptor._();

  String get typeName {
    return 'NotVerifiedError';
  }

  List<Field<NotVerifiedError, Object?>> get fields {
    return [
      Field<NotVerifiedError, Object?>(
        'errorCode',
        (entity) => entity.errorCode,
        (entity, value) => entity.copyWith(errorCode: value as ErrorCode),
      ),
      Field<NotVerifiedError, Object?>(
        'message',
        (entity) => entity.message,
        (entity, value) => entity.copyWith(message: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(NotVerifiedError entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<NotVerifiedError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return NotVerifiedError.fromWire(raw, mode: mode);
  }

  Field<NotVerifiedError, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}
