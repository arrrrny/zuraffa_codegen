// dart format width=80
part of 'identifier_change_token_expired_error.dart';

// ignore_for_file: type=lint
final class IdentifierChangeTokenExpiredError
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const IdentifierChangeTokenExpiredError.fromTrusted({
    required this.errorCode,
    required this.message,
  });

  final ErrorCode errorCode;

  final String message;

  static const IdentifierChangeTokenExpiredErrorLenses lenses =
      IdentifierChangeTokenExpiredErrorLenses();

  static const ZorphyValueDescriptor<IdentifierChangeTokenExpiredError>
  descriptor = _IdentifierChangeTokenExpiredErrorDescriptor._();

  static const String errorCodePointer = '/errorCode';

  static const String messagePointer = '/message';

  IdentifierChangeTokenExpiredErrorCopyWith get copyWith =>
      _IdentifierChangeTokenExpiredErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is IdentifierChangeTokenExpiredError &&
        this.errorCode == other.errorCode &&
        this.message == other.message;
  }

  @override
  int get hashCode => Object.hashAll([errorCode, message]);

  @override
  String toString() =>
      'IdentifierChangeTokenExpiredError(errorCode: ${errorCode}, message: ${message})';

  static ZorphyBoundaryResult<IdentifierChangeTokenExpiredError> fromWire(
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
      return BoundaryErr<IdentifierChangeTokenExpiredError>(
        targetType: 'IdentifierChangeTokenExpiredError',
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
      return BoundaryErr<IdentifierChangeTokenExpiredError>(
        targetType: 'IdentifierChangeTokenExpiredError',
        violations: violations,
      );
    }
    return BoundaryOk<IdentifierChangeTokenExpiredError>(
      IdentifierChangeTokenExpiredError.fromTrusted(
        errorCode: _errorCode!,
        message: _message!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding IdentifierChangeTokenExpiredError',
      );
    }
    final map = <String, Object?>{};
    map['errorCode'] = this.errorCode.toWire();
    map['message'] = this.message;
    return map;
  }

  static ZorphyBoundaryResult<IdentifierChangeTokenExpiredError> fromJson(
    Map<String, dynamic> json,
  ) {
    return IdentifierChangeTokenExpiredError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [IdentifierChangeTokenExpiredError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<IdentifierChangeTokenExpiredError, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      errorCodePointer =>
        ZorphyLens<IdentifierChangeTokenExpiredError, Object?>(
          path: errorCodePointer,
          get: (root) => root.errorCode,
          set: (root, value) => root.copyWith(errorCode: value as ErrorCode),
        ),
      messagePointer => ZorphyLens<IdentifierChangeTokenExpiredError, Object?>(
        path: messagePointer,
        get: (root) => root.message,
        set: (root, value) => root.copyWith(message: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class IdentifierChangeTokenExpiredErrorCopyWith {
  IdentifierChangeTokenExpiredError call({
    ErrorCode? errorCode,
    String? message,
  });
}

final class _IdentifierChangeTokenExpiredErrorCopyWith
    implements IdentifierChangeTokenExpiredErrorCopyWith {
  const _IdentifierChangeTokenExpiredErrorCopyWith(this._value);

  final IdentifierChangeTokenExpiredError _value;

  @override
  IdentifierChangeTokenExpiredError call({Object? errorCode, Object? message}) {
    _value;
    return IdentifierChangeTokenExpiredError.fromTrusted(
      errorCode: errorCode == null ? _value.errorCode : errorCode as ErrorCode,
      message: message == null ? _value.message : message as String,
    );
  }
}

class IdentifierChangeTokenExpiredErrorMockData {
  IdentifierChangeTokenExpiredErrorMockData._();

  static IdentifierChangeTokenExpiredError single({
    int seed = 0,
    int depth = 0,
  }) {
    return IdentifierChangeTokenExpiredError.fromTrusted(
      errorCode: ErrorCode.values[seed % ErrorCode.values.length],
      message: 'message-${seed}',
    );
  }

  static IdentifierChangeTokenExpiredError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<IdentifierChangeTokenExpiredError> list({int count = 10}) {
    return List<IdentifierChangeTokenExpiredError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class IdentifierChangeTokenExpiredErrorWireFixtures {
  IdentifierChangeTokenExpiredErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return IdentifierChangeTokenExpiredErrorMockData.single(seed: seed)
        .toWire();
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

/// Typed lenses over [IdentifierChangeTokenExpiredError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `IdentifierChangeTokenExpiredError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class IdentifierChangeTokenExpiredErrorLenses {
  const IdentifierChangeTokenExpiredErrorLenses();

  ZorphyLens<IdentifierChangeTokenExpiredError, ErrorCode> get errorCode =>
      const ZorphyLens<IdentifierChangeTokenExpiredError, ErrorCode>(
        path: IdentifierChangeTokenExpiredError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static ErrorCode _getErrorCode(IdentifierChangeTokenExpiredError root) =>
      root.errorCode;

  static IdentifierChangeTokenExpiredError _setErrorCode(
    IdentifierChangeTokenExpiredError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  ZorphyLens<IdentifierChangeTokenExpiredError, String> get message =>
      const ZorphyLens<IdentifierChangeTokenExpiredError, String>(
        path: IdentifierChangeTokenExpiredError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static String _getMessage(IdentifierChangeTokenExpiredError root) =>
      root.message;

  static IdentifierChangeTokenExpiredError _setMessage(
    IdentifierChangeTokenExpiredError root,
    String value,
  ) => root.copyWith(message: value);
}

/// Typed field descriptors over [IdentifierChangeTokenExpiredError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `IdentifierChangeTokenExpiredErrorFields.all`.
abstract final class IdentifierChangeTokenExpiredErrorFields {
  static const ZorphyField<IdentifierChangeTokenExpiredError, ErrorCode>
  errorCode = ZorphyField<IdentifierChangeTokenExpiredError, ErrorCode>(
    name: 'errorCode',
    jsonKey: 'errorCode',
    pointer: IdentifierChangeTokenExpiredError.errorCodePointer,
    get: _getErrorCode,
    set: _setErrorCode,
  );

  static const ZorphyField<IdentifierChangeTokenExpiredError, String> message =
      ZorphyField<IdentifierChangeTokenExpiredError, String>(
        name: 'message',
        jsonKey: 'message',
        pointer: IdentifierChangeTokenExpiredError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static final List<ZorphyField<IdentifierChangeTokenExpiredError, Object?>>
  all = List.unmodifiable([errorCode.asObject, message.asObject]);

  static ErrorCode _getErrorCode(IdentifierChangeTokenExpiredError root) =>
      root.errorCode;

  static IdentifierChangeTokenExpiredError _setErrorCode(
    IdentifierChangeTokenExpiredError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  static String _getMessage(IdentifierChangeTokenExpiredError root) =>
      root.message;

  static IdentifierChangeTokenExpiredError _setMessage(
    IdentifierChangeTokenExpiredError root,
    String value,
  ) => root.copyWith(message: value);
}

/// The reflection-free value descriptor for [IdentifierChangeTokenExpiredError] (arrrrny/zorphy#1167).
final class _IdentifierChangeTokenExpiredErrorDescriptor
    implements ZorphyValueDescriptor<IdentifierChangeTokenExpiredError> {
  const _IdentifierChangeTokenExpiredErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<IdentifierChangeTokenExpiredError, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<IdentifierChangeTokenExpiredError, Object?>(
      'errorCode',
      (entity) => entity.errorCode,
      (entity, value) => entity.copyWith(errorCode: value as ErrorCode),
    )),
    (ZorphyDescriptorField<IdentifierChangeTokenExpiredError, Object?>(
      'message',
      (entity) => entity.message,
      (entity, value) => entity.copyWith(message: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    IdentifierChangeTokenExpiredError.errorCodePointer,
    IdentifierChangeTokenExpiredError.messagePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    IdentifierChangeTokenExpiredError.errorCodePointer,
    IdentifierChangeTokenExpiredError.messagePointer,
  ];

  String get typeName {
    return 'IdentifierChangeTokenExpiredError';
  }

  List<ZorphyDescriptorField<IdentifierChangeTokenExpiredError, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<IdentifierChangeTokenExpiredError, Object?>(
        'errorCode',
        (entity) => entity.errorCode,
        (entity, value) => entity.copyWith(errorCode: value as ErrorCode),
      ),
      ZorphyDescriptorField<IdentifierChangeTokenExpiredError, Object?>(
        'message',
        (entity) => entity.message,
        (entity, value) => entity.copyWith(message: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(IdentifierChangeTokenExpiredError entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<IdentifierChangeTokenExpiredError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return IdentifierChangeTokenExpiredError.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<IdentifierChangeTokenExpiredError, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<IdentifierChangeTokenExpiredError, Object?>?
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
