// dart format width=80
part of 'negative_quantity_error.dart';

// ignore_for_file: type=lint
final class NegativeQuantityError
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const NegativeQuantityError.fromTrusted({
    required this.errorCode,
    required this.message,
  });

  final ErrorCode errorCode;

  final String message;

  static const NegativeQuantityErrorLenses lenses =
      NegativeQuantityErrorLenses();

  static const ZorphyValueDescriptor<NegativeQuantityError> descriptor =
      _NegativeQuantityErrorDescriptor._();

  static const String errorCodePointer = '/errorCode';

  static const String messagePointer = '/message';

  NegativeQuantityErrorCopyWith get copyWith =>
      _NegativeQuantityErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NegativeQuantityError &&
        this.errorCode == other.errorCode &&
        this.message == other.message;
  }

  @override
  int get hashCode => Object.hashAll([errorCode, message]);

  @override
  String toString() =>
      'NegativeQuantityError(errorCode: ${errorCode}, message: ${message})';

  static ZorphyBoundaryResult<NegativeQuantityError> fromWire(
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
      return BoundaryErr<NegativeQuantityError>(
        targetType: 'NegativeQuantityError',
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
      return BoundaryErr<NegativeQuantityError>(
        targetType: 'NegativeQuantityError',
        violations: violations,
      );
    }
    return BoundaryOk<NegativeQuantityError>(
      NegativeQuantityError.fromTrusted(
        errorCode: _errorCode!,
        message: _message!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding NegativeQuantityError',
      );
    }
    final map = <String, Object?>{};
    map['errorCode'] = this.errorCode.name;
    map['message'] = this.message;
    return map;
  }

  static ZorphyBoundaryResult<NegativeQuantityError> fromJson(
    Map<String, dynamic> json,
  ) {
    return NegativeQuantityError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [NegativeQuantityError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<NegativeQuantityError, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      errorCodePointer => ZorphyLens<NegativeQuantityError, Object?>(
        path: errorCodePointer,
        get: (root) => root.errorCode,
        set: (root, value) => root.copyWith(errorCode: value as ErrorCode),
      ),
      messagePointer => ZorphyLens<NegativeQuantityError, Object?>(
        path: messagePointer,
        get: (root) => root.message,
        set: (root, value) => root.copyWith(message: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class NegativeQuantityErrorCopyWith {
  NegativeQuantityError call({ErrorCode? errorCode, String? message});
}

final class _NegativeQuantityErrorCopyWith
    implements NegativeQuantityErrorCopyWith {
  const _NegativeQuantityErrorCopyWith(this._value);

  final NegativeQuantityError _value;

  @override
  NegativeQuantityError call({Object? errorCode, Object? message}) {
    _value;
    return NegativeQuantityError.fromTrusted(
      errorCode: errorCode == null ? _value.errorCode : errorCode as ErrorCode,
      message: message == null ? _value.message : message as String,
    );
  }
}

class NegativeQuantityErrorMockData {
  NegativeQuantityErrorMockData._();

  static NegativeQuantityError single({int seed = 0, int depth = 0}) {
    return NegativeQuantityError.fromTrusted(
      errorCode: ErrorCode.values[seed % ErrorCode.values.length],
      message: 'message-${seed}',
    );
  }

  static NegativeQuantityError? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<NegativeQuantityError> list({int count = 10}) {
    return List<NegativeQuantityError>.generate(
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

/// Typed lenses over [NegativeQuantityError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `NegativeQuantityError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class NegativeQuantityErrorLenses {
  const NegativeQuantityErrorLenses();

  ZorphyLens<NegativeQuantityError, ErrorCode> get errorCode =>
      const ZorphyLens<NegativeQuantityError, ErrorCode>(
        path: NegativeQuantityError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static ErrorCode _getErrorCode(NegativeQuantityError root) => root.errorCode;

  static NegativeQuantityError _setErrorCode(
    NegativeQuantityError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  ZorphyLens<NegativeQuantityError, String> get message =>
      const ZorphyLens<NegativeQuantityError, String>(
        path: NegativeQuantityError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static String _getMessage(NegativeQuantityError root) => root.message;

  static NegativeQuantityError _setMessage(
    NegativeQuantityError root,
    String value,
  ) => root.copyWith(message: value);
}

/// Typed field descriptors over [NegativeQuantityError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `NegativeQuantityErrorFields.all`.
abstract final class NegativeQuantityErrorFields {
  static const ZorphyField<NegativeQuantityError, ErrorCode> errorCode =
      ZorphyField<NegativeQuantityError, ErrorCode>(
        name: 'errorCode',
        jsonKey: 'errorCode',
        pointer: NegativeQuantityError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static const ZorphyField<NegativeQuantityError, String> message =
      ZorphyField<NegativeQuantityError, String>(
        name: 'message',
        jsonKey: 'message',
        pointer: NegativeQuantityError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static final List<ZorphyField<NegativeQuantityError, Object?>> all =
      List.unmodifiable([errorCode.asObject, message.asObject]);

  static ErrorCode _getErrorCode(NegativeQuantityError root) => root.errorCode;

  static NegativeQuantityError _setErrorCode(
    NegativeQuantityError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  static String _getMessage(NegativeQuantityError root) => root.message;

  static NegativeQuantityError _setMessage(
    NegativeQuantityError root,
    String value,
  ) => root.copyWith(message: value);
}

/// The reflection-free value descriptor for [NegativeQuantityError] (arrrrny/zorphy#1167).
final class _NegativeQuantityErrorDescriptor
    implements ZorphyValueDescriptor<NegativeQuantityError> {
  const _NegativeQuantityErrorDescriptor._();

  String get typeName {
    return 'NegativeQuantityError';
  }

  List<Field<NegativeQuantityError, Object?>> get fields {
    return [
      Field<NegativeQuantityError, Object?>(
        'errorCode',
        (entity) => entity.errorCode,
        (entity, value) => entity.copyWith(errorCode: value as ErrorCode),
      ),
      Field<NegativeQuantityError, Object?>(
        'message',
        (entity) => entity.message,
        (entity, value) => entity.copyWith(message: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(NegativeQuantityError entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<NegativeQuantityError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return NegativeQuantityError.fromWire(raw, mode: mode);
  }

  Field<NegativeQuantityError, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}
