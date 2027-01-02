// dart format width=80
part of 'password_reset_token_invalid_error.dart';

// ignore_for_file: type=lint
final class PasswordResetTokenInvalidError
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const PasswordResetTokenInvalidError.fromTrusted({
    required this.errorCode,
    required this.message,
  });

  final ErrorCode errorCode;

  final String message;

  static const PasswordResetTokenInvalidErrorLenses lenses =
      PasswordResetTokenInvalidErrorLenses();

  static const ZorphyValueDescriptor<PasswordResetTokenInvalidError>
  descriptor = _PasswordResetTokenInvalidErrorDescriptor._();

  static const String errorCodePointer = '/errorCode';

  static const String messagePointer = '/message';

  PasswordResetTokenInvalidErrorCopyWith get copyWith =>
      _PasswordResetTokenInvalidErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PasswordResetTokenInvalidError &&
        this.errorCode == other.errorCode &&
        this.message == other.message;
  }

  @override
  int get hashCode => Object.hashAll([errorCode, message]);

  @override
  String toString() =>
      'PasswordResetTokenInvalidError(errorCode: ${errorCode}, message: ${message})';

  static ZorphyBoundaryResult<PasswordResetTokenInvalidError> fromWire(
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
      return BoundaryErr<PasswordResetTokenInvalidError>(
        targetType: 'PasswordResetTokenInvalidError',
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
      return BoundaryErr<PasswordResetTokenInvalidError>(
        targetType: 'PasswordResetTokenInvalidError',
        violations: violations,
      );
    }
    return BoundaryOk<PasswordResetTokenInvalidError>(
      PasswordResetTokenInvalidError.fromTrusted(
        errorCode: _errorCode!,
        message: _message!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding PasswordResetTokenInvalidError',
      );
    }
    final map = <String, Object?>{};
    map['errorCode'] = this.errorCode.toWire();
    map['message'] = this.message;
    return map;
  }

  static ZorphyBoundaryResult<PasswordResetTokenInvalidError> fromJson(
    Map<String, dynamic> json,
  ) {
    return PasswordResetTokenInvalidError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [PasswordResetTokenInvalidError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<PasswordResetTokenInvalidError, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      errorCodePointer => ZorphyLens<PasswordResetTokenInvalidError, Object?>(
        path: errorCodePointer,
        get: (root) => root.errorCode,
        set: (root, value) => root.copyWith(errorCode: value as ErrorCode),
      ),
      messagePointer => ZorphyLens<PasswordResetTokenInvalidError, Object?>(
        path: messagePointer,
        get: (root) => root.message,
        set: (root, value) => root.copyWith(message: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class PasswordResetTokenInvalidErrorCopyWith {
  PasswordResetTokenInvalidError call({ErrorCode? errorCode, String? message});
}

final class _PasswordResetTokenInvalidErrorCopyWith
    implements PasswordResetTokenInvalidErrorCopyWith {
  const _PasswordResetTokenInvalidErrorCopyWith(this._value);

  final PasswordResetTokenInvalidError _value;

  @override
  PasswordResetTokenInvalidError call({Object? errorCode, Object? message}) {
    _value;
    return PasswordResetTokenInvalidError.fromTrusted(
      errorCode: errorCode == null ? _value.errorCode : errorCode as ErrorCode,
      message: message == null ? _value.message : message as String,
    );
  }
}

class PasswordResetTokenInvalidErrorMockData {
  PasswordResetTokenInvalidErrorMockData._();

  static PasswordResetTokenInvalidError single({int seed = 0, int depth = 0}) {
    return PasswordResetTokenInvalidError.fromTrusted(
      errorCode: ErrorCode.values[seed % ErrorCode.values.length],
      message: 'message-${seed}',
    );
  }

  static PasswordResetTokenInvalidError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<PasswordResetTokenInvalidError> list({int count = 10}) {
    return List<PasswordResetTokenInvalidError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class PasswordResetTokenInvalidErrorWireFixtures {
  PasswordResetTokenInvalidErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return PasswordResetTokenInvalidErrorMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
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

/// Typed lenses over [PasswordResetTokenInvalidError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `PasswordResetTokenInvalidError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class PasswordResetTokenInvalidErrorLenses {
  const PasswordResetTokenInvalidErrorLenses();

  ZorphyLens<PasswordResetTokenInvalidError, ErrorCode> get errorCode =>
      const ZorphyLens<PasswordResetTokenInvalidError, ErrorCode>(
        path: PasswordResetTokenInvalidError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static ErrorCode _getErrorCode(PasswordResetTokenInvalidError root) =>
      root.errorCode;

  static PasswordResetTokenInvalidError _setErrorCode(
    PasswordResetTokenInvalidError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  ZorphyLens<PasswordResetTokenInvalidError, String> get message =>
      const ZorphyLens<PasswordResetTokenInvalidError, String>(
        path: PasswordResetTokenInvalidError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static String _getMessage(PasswordResetTokenInvalidError root) =>
      root.message;

  static PasswordResetTokenInvalidError _setMessage(
    PasswordResetTokenInvalidError root,
    String value,
  ) => root.copyWith(message: value);
}

/// Typed field descriptors over [PasswordResetTokenInvalidError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `PasswordResetTokenInvalidErrorFields.all`.
abstract final class PasswordResetTokenInvalidErrorFields {
  static const ZorphyField<PasswordResetTokenInvalidError, ErrorCode>
  errorCode = ZorphyField<PasswordResetTokenInvalidError, ErrorCode>(
    name: 'errorCode',
    jsonKey: 'errorCode',
    pointer: PasswordResetTokenInvalidError.errorCodePointer,
    get: _getErrorCode,
    set: _setErrorCode,
  );

  static const ZorphyField<PasswordResetTokenInvalidError, String> message =
      ZorphyField<PasswordResetTokenInvalidError, String>(
        name: 'message',
        jsonKey: 'message',
        pointer: PasswordResetTokenInvalidError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static final List<ZorphyField<PasswordResetTokenInvalidError, Object?>> all =
      List.unmodifiable([errorCode.asObject, message.asObject]);

  static ErrorCode _getErrorCode(PasswordResetTokenInvalidError root) =>
      root.errorCode;

  static PasswordResetTokenInvalidError _setErrorCode(
    PasswordResetTokenInvalidError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  static String _getMessage(PasswordResetTokenInvalidError root) =>
      root.message;

  static PasswordResetTokenInvalidError _setMessage(
    PasswordResetTokenInvalidError root,
    String value,
  ) => root.copyWith(message: value);
}

/// The reflection-free value descriptor for [PasswordResetTokenInvalidError] (arrrrny/zorphy#1167).
final class _PasswordResetTokenInvalidErrorDescriptor
    implements ZorphyValueDescriptor<PasswordResetTokenInvalidError> {
  const _PasswordResetTokenInvalidErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<PasswordResetTokenInvalidError, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<PasswordResetTokenInvalidError, Object?>(
      'errorCode',
      (entity) => entity.errorCode,
      (entity, value) => entity.copyWith(errorCode: value as ErrorCode),
    )),
    (ZorphyDescriptorField<PasswordResetTokenInvalidError, Object?>(
      'message',
      (entity) => entity.message,
      (entity, value) => entity.copyWith(message: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    PasswordResetTokenInvalidError.errorCodePointer,
    PasswordResetTokenInvalidError.messagePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    PasswordResetTokenInvalidError.errorCodePointer,
    PasswordResetTokenInvalidError.messagePointer,
  ];

  String get typeName {
    return 'PasswordResetTokenInvalidError';
  }

  List<ZorphyDescriptorField<PasswordResetTokenInvalidError, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<PasswordResetTokenInvalidError, Object?>(
        'errorCode',
        (entity) => entity.errorCode,
        (entity, value) => entity.copyWith(errorCode: value as ErrorCode),
      ),
      ZorphyDescriptorField<PasswordResetTokenInvalidError, Object?>(
        'message',
        (entity) => entity.message,
        (entity, value) => entity.copyWith(message: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(PasswordResetTokenInvalidError entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<PasswordResetTokenInvalidError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return PasswordResetTokenInvalidError.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<PasswordResetTokenInvalidError, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<PasswordResetTokenInvalidError, Object?>?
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
