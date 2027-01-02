// dart format width=80
part of 'already_logged_in_error.dart';

// ignore_for_file: type=lint
final class AlreadyLoggedInError
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const AlreadyLoggedInError.fromTrusted({
    required this.errorCode,
    required this.message,
  });

  final ErrorCode errorCode;

  final String message;

  static const AlreadyLoggedInErrorLenses lenses = AlreadyLoggedInErrorLenses();

  static const ZorphyValueDescriptor<AlreadyLoggedInError> descriptor =
      _AlreadyLoggedInErrorDescriptor._();

  static const String errorCodePointer = '/errorCode';

  static const String messagePointer = '/message';

  AlreadyLoggedInErrorCopyWith get copyWith =>
      _AlreadyLoggedInErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AlreadyLoggedInError &&
        this.errorCode == other.errorCode &&
        this.message == other.message;
  }

  @override
  int get hashCode => Object.hashAll([errorCode, message]);

  @override
  String toString() =>
      'AlreadyLoggedInError(errorCode: ${errorCode}, message: ${message})';

  static ZorphyBoundaryResult<AlreadyLoggedInError> fromWire(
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
      return BoundaryErr<AlreadyLoggedInError>(
        targetType: 'AlreadyLoggedInError',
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
      return BoundaryErr<AlreadyLoggedInError>(
        targetType: 'AlreadyLoggedInError',
        violations: violations,
      );
    }
    return BoundaryOk<AlreadyLoggedInError>(
      AlreadyLoggedInError.fromTrusted(
        errorCode: _errorCode!,
        message: _message!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding AlreadyLoggedInError',
      );
    }
    final map = <String, Object?>{};
    map['errorCode'] = this.errorCode.toWire();
    map['message'] = this.message;
    return map;
  }

  static ZorphyBoundaryResult<AlreadyLoggedInError> fromJson(
    Map<String, dynamic> json,
  ) {
    return AlreadyLoggedInError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [AlreadyLoggedInError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<AlreadyLoggedInError, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      errorCodePointer => ZorphyLens<AlreadyLoggedInError, Object?>(
        path: errorCodePointer,
        get: (root) => root.errorCode,
        set: (root, value) => root.copyWith(errorCode: value as ErrorCode),
      ),
      messagePointer => ZorphyLens<AlreadyLoggedInError, Object?>(
        path: messagePointer,
        get: (root) => root.message,
        set: (root, value) => root.copyWith(message: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class AlreadyLoggedInErrorCopyWith {
  AlreadyLoggedInError call({ErrorCode? errorCode, String? message});
}

final class _AlreadyLoggedInErrorCopyWith
    implements AlreadyLoggedInErrorCopyWith {
  const _AlreadyLoggedInErrorCopyWith(this._value);

  final AlreadyLoggedInError _value;

  @override
  AlreadyLoggedInError call({Object? errorCode, Object? message}) {
    _value;
    return AlreadyLoggedInError.fromTrusted(
      errorCode: errorCode == null ? _value.errorCode : errorCode as ErrorCode,
      message: message == null ? _value.message : message as String,
    );
  }
}

class AlreadyLoggedInErrorMockData {
  AlreadyLoggedInErrorMockData._();

  static AlreadyLoggedInError single({int seed = 0, int depth = 0}) {
    return AlreadyLoggedInError.fromTrusted(
      errorCode: ErrorCode.values[seed % ErrorCode.values.length],
      message: 'message-${seed}',
    );
  }

  static AlreadyLoggedInError? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<AlreadyLoggedInError> list({int count = 10}) {
    return List<AlreadyLoggedInError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class AlreadyLoggedInErrorWireFixtures {
  AlreadyLoggedInErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return AlreadyLoggedInErrorMockData.single(seed: seed).toWire();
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

/// Typed lenses over [AlreadyLoggedInError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `AlreadyLoggedInError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class AlreadyLoggedInErrorLenses {
  const AlreadyLoggedInErrorLenses();

  ZorphyLens<AlreadyLoggedInError, ErrorCode> get errorCode =>
      const ZorphyLens<AlreadyLoggedInError, ErrorCode>(
        path: AlreadyLoggedInError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static ErrorCode _getErrorCode(AlreadyLoggedInError root) => root.errorCode;

  static AlreadyLoggedInError _setErrorCode(
    AlreadyLoggedInError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  ZorphyLens<AlreadyLoggedInError, String> get message =>
      const ZorphyLens<AlreadyLoggedInError, String>(
        path: AlreadyLoggedInError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static String _getMessage(AlreadyLoggedInError root) => root.message;

  static AlreadyLoggedInError _setMessage(
    AlreadyLoggedInError root,
    String value,
  ) => root.copyWith(message: value);
}

/// Typed field descriptors over [AlreadyLoggedInError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `AlreadyLoggedInErrorFields.all`.
abstract final class AlreadyLoggedInErrorFields {
  static const ZorphyField<AlreadyLoggedInError, ErrorCode> errorCode =
      ZorphyField<AlreadyLoggedInError, ErrorCode>(
        name: 'errorCode',
        jsonKey: 'errorCode',
        pointer: AlreadyLoggedInError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static const ZorphyField<AlreadyLoggedInError, String> message =
      ZorphyField<AlreadyLoggedInError, String>(
        name: 'message',
        jsonKey: 'message',
        pointer: AlreadyLoggedInError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static final List<ZorphyField<AlreadyLoggedInError, Object?>> all =
      List.unmodifiable([errorCode.asObject, message.asObject]);

  static ErrorCode _getErrorCode(AlreadyLoggedInError root) => root.errorCode;

  static AlreadyLoggedInError _setErrorCode(
    AlreadyLoggedInError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  static String _getMessage(AlreadyLoggedInError root) => root.message;

  static AlreadyLoggedInError _setMessage(
    AlreadyLoggedInError root,
    String value,
  ) => root.copyWith(message: value);
}

/// The reflection-free value descriptor for [AlreadyLoggedInError] (arrrrny/zorphy#1167).
final class _AlreadyLoggedInErrorDescriptor
    implements ZorphyValueDescriptor<AlreadyLoggedInError> {
  const _AlreadyLoggedInErrorDescriptor._();

  static final List<ZorphyDescriptorField<AlreadyLoggedInError, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<AlreadyLoggedInError, Object?>(
      'errorCode',
      (entity) => entity.errorCode,
      (entity, value) => entity.copyWith(errorCode: value as ErrorCode),
    )),
    (ZorphyDescriptorField<AlreadyLoggedInError, Object?>(
      'message',
      (entity) => entity.message,
      (entity, value) => entity.copyWith(message: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    AlreadyLoggedInError.errorCodePointer,
    AlreadyLoggedInError.messagePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    AlreadyLoggedInError.errorCodePointer,
    AlreadyLoggedInError.messagePointer,
  ];

  String get typeName {
    return 'AlreadyLoggedInError';
  }

  List<ZorphyDescriptorField<AlreadyLoggedInError, Object?>> get fields {
    return [
      ZorphyDescriptorField<AlreadyLoggedInError, Object?>(
        'errorCode',
        (entity) => entity.errorCode,
        (entity, value) => entity.copyWith(errorCode: value as ErrorCode),
      ),
      ZorphyDescriptorField<AlreadyLoggedInError, Object?>(
        'message',
        (entity) => entity.message,
        (entity, value) => entity.copyWith(message: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(AlreadyLoggedInError entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<AlreadyLoggedInError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return AlreadyLoggedInError.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<AlreadyLoggedInError, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<AlreadyLoggedInError, Object?>?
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
