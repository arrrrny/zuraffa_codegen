// dart format width=80
part of 'password_validation_error.dart';

// ignore_for_file: type=lint
final class PasswordValidationError
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const PasswordValidationError.fromTrusted({
    required this.errorCode,
    required this.message,
    required this.validationErrorMessage,
  });

  final ErrorCode errorCode;

  final String message;

  final String validationErrorMessage;

  static const PasswordValidationErrorLenses lenses =
      PasswordValidationErrorLenses();

  static const ZorphyValueDescriptor<PasswordValidationError> descriptor =
      _PasswordValidationErrorDescriptor._();

  static const String errorCodePointer = '/errorCode';

  static const String messagePointer = '/message';

  static const String validationErrorMessagePointer = '/validationErrorMessage';

  PasswordValidationErrorCopyWith get copyWith =>
      _PasswordValidationErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PasswordValidationError &&
        this.errorCode == other.errorCode &&
        this.message == other.message &&
        this.validationErrorMessage == other.validationErrorMessage;
  }

  @override
  int get hashCode =>
      Object.hashAll([errorCode, message, validationErrorMessage]);

  @override
  String toString() =>
      'PasswordValidationError(errorCode: ${errorCode}, message: ${message}, validationErrorMessage: ${validationErrorMessage})';

  static ZorphyBoundaryResult<PasswordValidationError> fromWire(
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
      return BoundaryErr<PasswordValidationError>(
        targetType: 'PasswordValidationError',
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
          'errorCode',
          'message',
          'validationErrorMessage',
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
    final Object? raw_validationErrorMessage = rawMap['validationErrorMessage'];
    final String? _validationErrorMessage = _boundaryAs<String>(
      raw_validationErrorMessage,
      validationErrorMessagePointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<PasswordValidationError>(
        targetType: 'PasswordValidationError',
        violations: violations,
      );
    }
    return BoundaryOk<PasswordValidationError>(
      PasswordValidationError.fromTrusted(
        errorCode: _errorCode!,
        message: _message!,
        validationErrorMessage: _validationErrorMessage!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding PasswordValidationError',
      );
    }
    final map = <String, Object?>{};
    map['errorCode'] = this.errorCode.toWire();
    map['message'] = this.message;
    map['validationErrorMessage'] = this.validationErrorMessage;
    return map;
  }

  static ZorphyBoundaryResult<PasswordValidationError> fromJson(
    Map<String, dynamic> json,
  ) {
    return PasswordValidationError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [PasswordValidationError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<PasswordValidationError, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      errorCodePointer => ZorphyLens<PasswordValidationError, Object?>(
        path: errorCodePointer,
        get: (root) => root.errorCode,
        set: (root, value) => root.copyWith(errorCode: value as ErrorCode),
      ),
      messagePointer => ZorphyLens<PasswordValidationError, Object?>(
        path: messagePointer,
        get: (root) => root.message,
        set: (root, value) => root.copyWith(message: value as String),
      ),
      validationErrorMessagePointer =>
        ZorphyLens<PasswordValidationError, Object?>(
          path: validationErrorMessagePointer,
          get: (root) => root.validationErrorMessage,
          set: (root, value) =>
              root.copyWith(validationErrorMessage: value as String),
        ),
      _ => null,
    };
  }
}

abstract interface class PasswordValidationErrorCopyWith {
  PasswordValidationError call({
    ErrorCode? errorCode,
    String? message,
    String? validationErrorMessage,
  });
}

final class _PasswordValidationErrorCopyWith
    implements PasswordValidationErrorCopyWith {
  const _PasswordValidationErrorCopyWith(this._value);

  final PasswordValidationError _value;

  @override
  PasswordValidationError call({
    Object? errorCode,
    Object? message,
    Object? validationErrorMessage,
  }) {
    _value;
    return PasswordValidationError.fromTrusted(
      errorCode: errorCode == null ? _value.errorCode : errorCode as ErrorCode,
      message: message == null ? _value.message : message as String,
      validationErrorMessage: validationErrorMessage == null
          ? _value.validationErrorMessage
          : validationErrorMessage as String,
    );
  }
}

class PasswordValidationErrorMockData {
  PasswordValidationErrorMockData._();

  static PasswordValidationError single({int seed = 0, int depth = 0}) {
    return PasswordValidationError.fromTrusted(
      errorCode: ErrorCode.values[seed % ErrorCode.values.length],
      message: 'message-${seed}',
      validationErrorMessage: 'validationerrormessage-${seed}',
    );
  }

  static PasswordValidationError? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<PasswordValidationError> list({int count = 10}) {
    return List<PasswordValidationError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class PasswordValidationErrorWireFixtures {
  PasswordValidationErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return PasswordValidationErrorMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('errorCode'));
    maps.add(Map<String, Object?>.of(base)..remove('message'));
    maps.add(Map<String, Object?>.of(base)..['message'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('validationErrorMessage'));
    maps.add(Map<String, Object?>.of(base)..['validationErrorMessage'] = 12345);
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

/// Typed lenses over [PasswordValidationError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `PasswordValidationError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class PasswordValidationErrorLenses {
  const PasswordValidationErrorLenses();

  ZorphyLens<PasswordValidationError, ErrorCode> get errorCode =>
      const ZorphyLens<PasswordValidationError, ErrorCode>(
        path: PasswordValidationError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static ErrorCode _getErrorCode(PasswordValidationError root) =>
      root.errorCode;

  static PasswordValidationError _setErrorCode(
    PasswordValidationError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  ZorphyLens<PasswordValidationError, String> get message =>
      const ZorphyLens<PasswordValidationError, String>(
        path: PasswordValidationError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static String _getMessage(PasswordValidationError root) => root.message;

  static PasswordValidationError _setMessage(
    PasswordValidationError root,
    String value,
  ) => root.copyWith(message: value);

  ZorphyLens<PasswordValidationError, String> get validationErrorMessage =>
      const ZorphyLens<PasswordValidationError, String>(
        path: PasswordValidationError.validationErrorMessagePointer,
        get: _getValidationErrorMessage,
        set: _setValidationErrorMessage,
      );

  static String _getValidationErrorMessage(PasswordValidationError root) =>
      root.validationErrorMessage;

  static PasswordValidationError _setValidationErrorMessage(
    PasswordValidationError root,
    String value,
  ) => root.copyWith(validationErrorMessage: value);
}

/// Typed field descriptors over [PasswordValidationError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `PasswordValidationErrorFields.all`.
abstract final class PasswordValidationErrorFields {
  static const ZorphyField<PasswordValidationError, ErrorCode> errorCode =
      ZorphyField<PasswordValidationError, ErrorCode>(
        name: 'errorCode',
        jsonKey: 'errorCode',
        pointer: PasswordValidationError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static const ZorphyField<PasswordValidationError, String> message =
      ZorphyField<PasswordValidationError, String>(
        name: 'message',
        jsonKey: 'message',
        pointer: PasswordValidationError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static const ZorphyField<PasswordValidationError, String>
  validationErrorMessage = ZorphyField<PasswordValidationError, String>(
    name: 'validationErrorMessage',
    jsonKey: 'validationErrorMessage',
    pointer: PasswordValidationError.validationErrorMessagePointer,
    get: _getValidationErrorMessage,
    set: _setValidationErrorMessage,
  );

  static final List<ZorphyField<PasswordValidationError, Object?>> all =
      List.unmodifiable([
        errorCode.asObject,
        message.asObject,
        validationErrorMessage.asObject,
      ]);

  static ErrorCode _getErrorCode(PasswordValidationError root) =>
      root.errorCode;

  static PasswordValidationError _setErrorCode(
    PasswordValidationError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  static String _getMessage(PasswordValidationError root) => root.message;

  static PasswordValidationError _setMessage(
    PasswordValidationError root,
    String value,
  ) => root.copyWith(message: value);

  static String _getValidationErrorMessage(PasswordValidationError root) =>
      root.validationErrorMessage;

  static PasswordValidationError _setValidationErrorMessage(
    PasswordValidationError root,
    String value,
  ) => root.copyWith(validationErrorMessage: value);
}

/// The reflection-free value descriptor for [PasswordValidationError] (arrrrny/zorphy#1167).
final class _PasswordValidationErrorDescriptor
    implements ZorphyValueDescriptor<PasswordValidationError> {
  const _PasswordValidationErrorDescriptor._();

  static final List<ZorphyDescriptorField<PasswordValidationError, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<PasswordValidationError, Object?>(
      'errorCode',
      (entity) => entity.errorCode,
      (entity, value) => entity.copyWith(errorCode: value as ErrorCode),
    )),
    (ZorphyDescriptorField<PasswordValidationError, Object?>(
      'message',
      (entity) => entity.message,
      (entity, value) => entity.copyWith(message: value as String),
    )),
    (ZorphyDescriptorField<PasswordValidationError, Object?>(
      'validationErrorMessage',
      (entity) => entity.validationErrorMessage,
      (entity, value) =>
          entity.copyWith(validationErrorMessage: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    PasswordValidationError.errorCodePointer,
    PasswordValidationError.messagePointer,
    PasswordValidationError.validationErrorMessagePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    PasswordValidationError.errorCodePointer,
    PasswordValidationError.messagePointer,
    PasswordValidationError.validationErrorMessagePointer,
  ];

  String get typeName {
    return 'PasswordValidationError';
  }

  List<ZorphyDescriptorField<PasswordValidationError, Object?>> get fields {
    return [
      ZorphyDescriptorField<PasswordValidationError, Object?>(
        'errorCode',
        (entity) => entity.errorCode,
        (entity, value) => entity.copyWith(errorCode: value as ErrorCode),
      ),
      ZorphyDescriptorField<PasswordValidationError, Object?>(
        'message',
        (entity) => entity.message,
        (entity, value) => entity.copyWith(message: value as String),
      ),
      ZorphyDescriptorField<PasswordValidationError, Object?>(
        'validationErrorMessage',
        (entity) => entity.validationErrorMessage,
        (entity, value) =>
            entity.copyWith(validationErrorMessage: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(PasswordValidationError entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<PasswordValidationError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return PasswordValidationError.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<PasswordValidationError, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<PasswordValidationError, Object?>?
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
