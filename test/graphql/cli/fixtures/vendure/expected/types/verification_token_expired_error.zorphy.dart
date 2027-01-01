// dart format width=80
part of 'verification_token_expired_error.dart';

// ignore_for_file: type=lint
final class VerificationTokenExpiredError
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const VerificationTokenExpiredError.fromTrusted({
    required this.errorCode,
    required this.message,
  });

  final ErrorCode errorCode;

  final String message;

  static const VerificationTokenExpiredErrorLenses lenses =
      VerificationTokenExpiredErrorLenses();

  static const ZorphyValueDescriptor<VerificationTokenExpiredError> descriptor =
      _VerificationTokenExpiredErrorDescriptor._();

  static const String errorCodePointer = '/errorCode';

  static const String messagePointer = '/message';

  VerificationTokenExpiredErrorCopyWith get copyWith =>
      _VerificationTokenExpiredErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VerificationTokenExpiredError &&
        this.errorCode == other.errorCode &&
        this.message == other.message;
  }

  @override
  int get hashCode => Object.hashAll([errorCode, message]);

  @override
  String toString() =>
      'VerificationTokenExpiredError(errorCode: ${errorCode}, message: ${message})';

  static ZorphyBoundaryResult<VerificationTokenExpiredError> fromWire(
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
      return BoundaryErr<VerificationTokenExpiredError>(
        targetType: 'VerificationTokenExpiredError',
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
      return BoundaryErr<VerificationTokenExpiredError>(
        targetType: 'VerificationTokenExpiredError',
        violations: violations,
      );
    }
    return BoundaryOk<VerificationTokenExpiredError>(
      VerificationTokenExpiredError.fromTrusted(
        errorCode: _errorCode!,
        message: _message!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding VerificationTokenExpiredError',
      );
    }
    final map = <String, Object?>{};
    map['errorCode'] = this.errorCode.toWire();
    map['message'] = this.message;
    return map;
  }

  static ZorphyBoundaryResult<VerificationTokenExpiredError> fromJson(
    Map<String, dynamic> json,
  ) {
    return VerificationTokenExpiredError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [VerificationTokenExpiredError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<VerificationTokenExpiredError, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      errorCodePointer => ZorphyLens<VerificationTokenExpiredError, Object?>(
        path: errorCodePointer,
        get: (root) => root.errorCode,
        set: (root, value) => root.copyWith(errorCode: value as ErrorCode),
      ),
      messagePointer => ZorphyLens<VerificationTokenExpiredError, Object?>(
        path: messagePointer,
        get: (root) => root.message,
        set: (root, value) => root.copyWith(message: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class VerificationTokenExpiredErrorCopyWith {
  VerificationTokenExpiredError call({ErrorCode? errorCode, String? message});
}

final class _VerificationTokenExpiredErrorCopyWith
    implements VerificationTokenExpiredErrorCopyWith {
  const _VerificationTokenExpiredErrorCopyWith(this._value);

  final VerificationTokenExpiredError _value;

  @override
  VerificationTokenExpiredError call({Object? errorCode, Object? message}) {
    _value;
    return VerificationTokenExpiredError.fromTrusted(
      errorCode: errorCode == null ? _value.errorCode : errorCode as ErrorCode,
      message: message == null ? _value.message : message as String,
    );
  }
}

class VerificationTokenExpiredErrorMockData {
  VerificationTokenExpiredErrorMockData._();

  static VerificationTokenExpiredError single({int seed = 0, int depth = 0}) {
    return VerificationTokenExpiredError.fromTrusted(
      errorCode: ErrorCode.values[seed % ErrorCode.values.length],
      message: 'message-${seed}',
    );
  }

  static VerificationTokenExpiredError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<VerificationTokenExpiredError> list({int count = 10}) {
    return List<VerificationTokenExpiredError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class VerificationTokenExpiredErrorWireFixtures {
  VerificationTokenExpiredErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return VerificationTokenExpiredErrorMockData.single(seed: seed).toWire();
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

/// Typed lenses over [VerificationTokenExpiredError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `VerificationTokenExpiredError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class VerificationTokenExpiredErrorLenses {
  const VerificationTokenExpiredErrorLenses();

  ZorphyLens<VerificationTokenExpiredError, ErrorCode> get errorCode =>
      const ZorphyLens<VerificationTokenExpiredError, ErrorCode>(
        path: VerificationTokenExpiredError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static ErrorCode _getErrorCode(VerificationTokenExpiredError root) =>
      root.errorCode;

  static VerificationTokenExpiredError _setErrorCode(
    VerificationTokenExpiredError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  ZorphyLens<VerificationTokenExpiredError, String> get message =>
      const ZorphyLens<VerificationTokenExpiredError, String>(
        path: VerificationTokenExpiredError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static String _getMessage(VerificationTokenExpiredError root) => root.message;

  static VerificationTokenExpiredError _setMessage(
    VerificationTokenExpiredError root,
    String value,
  ) => root.copyWith(message: value);
}

/// Typed field descriptors over [VerificationTokenExpiredError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `VerificationTokenExpiredErrorFields.all`.
abstract final class VerificationTokenExpiredErrorFields {
  static const ZorphyField<VerificationTokenExpiredError, ErrorCode> errorCode =
      ZorphyField<VerificationTokenExpiredError, ErrorCode>(
        name: 'errorCode',
        jsonKey: 'errorCode',
        pointer: VerificationTokenExpiredError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static const ZorphyField<VerificationTokenExpiredError, String> message =
      ZorphyField<VerificationTokenExpiredError, String>(
        name: 'message',
        jsonKey: 'message',
        pointer: VerificationTokenExpiredError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static final List<ZorphyField<VerificationTokenExpiredError, Object?>> all =
      List.unmodifiable([errorCode.asObject, message.asObject]);

  static ErrorCode _getErrorCode(VerificationTokenExpiredError root) =>
      root.errorCode;

  static VerificationTokenExpiredError _setErrorCode(
    VerificationTokenExpiredError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  static String _getMessage(VerificationTokenExpiredError root) => root.message;

  static VerificationTokenExpiredError _setMessage(
    VerificationTokenExpiredError root,
    String value,
  ) => root.copyWith(message: value);
}

/// The reflection-free value descriptor for [VerificationTokenExpiredError] (arrrrny/zorphy#1167).
final class _VerificationTokenExpiredErrorDescriptor
    implements ZorphyValueDescriptor<VerificationTokenExpiredError> {
  const _VerificationTokenExpiredErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<VerificationTokenExpiredError, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<VerificationTokenExpiredError, Object?>(
      'errorCode',
      (entity) => entity.errorCode,
      (entity, value) => entity.copyWith(errorCode: value as ErrorCode),
    )),
    (ZorphyDescriptorField<VerificationTokenExpiredError, Object?>(
      'message',
      (entity) => entity.message,
      (entity, value) => entity.copyWith(message: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    VerificationTokenExpiredError.errorCodePointer,
    VerificationTokenExpiredError.messagePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    VerificationTokenExpiredError.errorCodePointer,
    VerificationTokenExpiredError.messagePointer,
  ];

  String get typeName {
    return 'VerificationTokenExpiredError';
  }

  List<ZorphyDescriptorField<VerificationTokenExpiredError, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<VerificationTokenExpiredError, Object?>(
        'errorCode',
        (entity) => entity.errorCode,
        (entity, value) => entity.copyWith(errorCode: value as ErrorCode),
      ),
      ZorphyDescriptorField<VerificationTokenExpiredError, Object?>(
        'message',
        (entity) => entity.message,
        (entity, value) => entity.copyWith(message: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(VerificationTokenExpiredError entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<VerificationTokenExpiredError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return VerificationTokenExpiredError.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<VerificationTokenExpiredError, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<VerificationTokenExpiredError, Object?>?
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
