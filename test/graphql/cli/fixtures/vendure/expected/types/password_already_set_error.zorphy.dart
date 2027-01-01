// dart format width=80
part of 'password_already_set_error.dart';

// ignore_for_file: type=lint
final class PasswordAlreadySetError
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const PasswordAlreadySetError.fromTrusted({
    required this.errorCode,
    required this.message,
  });

  final ErrorCode errorCode;

  final String message;

  static const PasswordAlreadySetErrorLenses lenses =
      PasswordAlreadySetErrorLenses();

  static const ZorphyValueDescriptor<PasswordAlreadySetError> descriptor =
      _PasswordAlreadySetErrorDescriptor._();

  static const String errorCodePointer = '/errorCode';

  static const String messagePointer = '/message';

  PasswordAlreadySetErrorCopyWith get copyWith =>
      _PasswordAlreadySetErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PasswordAlreadySetError &&
        this.errorCode == other.errorCode &&
        this.message == other.message;
  }

  @override
  int get hashCode => Object.hashAll([errorCode, message]);

  @override
  String toString() =>
      'PasswordAlreadySetError(errorCode: ${errorCode}, message: ${message})';

  static ZorphyBoundaryResult<PasswordAlreadySetError> fromWire(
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
      return BoundaryErr<PasswordAlreadySetError>(
        targetType: 'PasswordAlreadySetError',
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
      return BoundaryErr<PasswordAlreadySetError>(
        targetType: 'PasswordAlreadySetError',
        violations: violations,
      );
    }
    return BoundaryOk<PasswordAlreadySetError>(
      PasswordAlreadySetError.fromTrusted(
        errorCode: _errorCode!,
        message: _message!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding PasswordAlreadySetError',
      );
    }
    final map = <String, Object?>{};
    map['errorCode'] = this.errorCode.toWire();
    map['message'] = this.message;
    return map;
  }

  static ZorphyBoundaryResult<PasswordAlreadySetError> fromJson(
    Map<String, dynamic> json,
  ) {
    return PasswordAlreadySetError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [PasswordAlreadySetError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<PasswordAlreadySetError, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      errorCodePointer => ZorphyLens<PasswordAlreadySetError, Object?>(
        path: errorCodePointer,
        get: (root) => root.errorCode,
        set: (root, value) => root.copyWith(errorCode: value as ErrorCode),
      ),
      messagePointer => ZorphyLens<PasswordAlreadySetError, Object?>(
        path: messagePointer,
        get: (root) => root.message,
        set: (root, value) => root.copyWith(message: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class PasswordAlreadySetErrorCopyWith {
  PasswordAlreadySetError call({ErrorCode? errorCode, String? message});
}

final class _PasswordAlreadySetErrorCopyWith
    implements PasswordAlreadySetErrorCopyWith {
  const _PasswordAlreadySetErrorCopyWith(this._value);

  final PasswordAlreadySetError _value;

  @override
  PasswordAlreadySetError call({Object? errorCode, Object? message}) {
    _value;
    return PasswordAlreadySetError.fromTrusted(
      errorCode: errorCode == null ? _value.errorCode : errorCode as ErrorCode,
      message: message == null ? _value.message : message as String,
    );
  }
}

class PasswordAlreadySetErrorMockData {
  PasswordAlreadySetErrorMockData._();

  static PasswordAlreadySetError single({int seed = 0, int depth = 0}) {
    return PasswordAlreadySetError.fromTrusted(
      errorCode: ErrorCode.values[seed % ErrorCode.values.length],
      message: 'message-${seed}',
    );
  }

  static PasswordAlreadySetError? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<PasswordAlreadySetError> list({int count = 10}) {
    return List<PasswordAlreadySetError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class PasswordAlreadySetErrorWireFixtures {
  PasswordAlreadySetErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return PasswordAlreadySetErrorMockData.single(seed: seed).toWire();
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

/// Typed lenses over [PasswordAlreadySetError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `PasswordAlreadySetError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class PasswordAlreadySetErrorLenses {
  const PasswordAlreadySetErrorLenses();

  ZorphyLens<PasswordAlreadySetError, ErrorCode> get errorCode =>
      const ZorphyLens<PasswordAlreadySetError, ErrorCode>(
        path: PasswordAlreadySetError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static ErrorCode _getErrorCode(PasswordAlreadySetError root) =>
      root.errorCode;

  static PasswordAlreadySetError _setErrorCode(
    PasswordAlreadySetError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  ZorphyLens<PasswordAlreadySetError, String> get message =>
      const ZorphyLens<PasswordAlreadySetError, String>(
        path: PasswordAlreadySetError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static String _getMessage(PasswordAlreadySetError root) => root.message;

  static PasswordAlreadySetError _setMessage(
    PasswordAlreadySetError root,
    String value,
  ) => root.copyWith(message: value);
}

/// Typed field descriptors over [PasswordAlreadySetError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `PasswordAlreadySetErrorFields.all`.
abstract final class PasswordAlreadySetErrorFields {
  static const ZorphyField<PasswordAlreadySetError, ErrorCode> errorCode =
      ZorphyField<PasswordAlreadySetError, ErrorCode>(
        name: 'errorCode',
        jsonKey: 'errorCode',
        pointer: PasswordAlreadySetError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static const ZorphyField<PasswordAlreadySetError, String> message =
      ZorphyField<PasswordAlreadySetError, String>(
        name: 'message',
        jsonKey: 'message',
        pointer: PasswordAlreadySetError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static final List<ZorphyField<PasswordAlreadySetError, Object?>> all =
      List.unmodifiable([errorCode.asObject, message.asObject]);

  static ErrorCode _getErrorCode(PasswordAlreadySetError root) =>
      root.errorCode;

  static PasswordAlreadySetError _setErrorCode(
    PasswordAlreadySetError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  static String _getMessage(PasswordAlreadySetError root) => root.message;

  static PasswordAlreadySetError _setMessage(
    PasswordAlreadySetError root,
    String value,
  ) => root.copyWith(message: value);
}

/// The reflection-free value descriptor for [PasswordAlreadySetError] (arrrrny/zorphy#1167).
final class _PasswordAlreadySetErrorDescriptor
    implements ZorphyValueDescriptor<PasswordAlreadySetError> {
  const _PasswordAlreadySetErrorDescriptor._();

  static final List<ZorphyDescriptorField<PasswordAlreadySetError, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<PasswordAlreadySetError, Object?>(
      'errorCode',
      (entity) => entity.errorCode,
      (entity, value) => entity.copyWith(errorCode: value as ErrorCode),
    )),
    (ZorphyDescriptorField<PasswordAlreadySetError, Object?>(
      'message',
      (entity) => entity.message,
      (entity, value) => entity.copyWith(message: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    PasswordAlreadySetError.errorCodePointer,
    PasswordAlreadySetError.messagePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    PasswordAlreadySetError.errorCodePointer,
    PasswordAlreadySetError.messagePointer,
  ];

  String get typeName {
    return 'PasswordAlreadySetError';
  }

  List<ZorphyDescriptorField<PasswordAlreadySetError, Object?>> get fields {
    return [
      ZorphyDescriptorField<PasswordAlreadySetError, Object?>(
        'errorCode',
        (entity) => entity.errorCode,
        (entity, value) => entity.copyWith(errorCode: value as ErrorCode),
      ),
      ZorphyDescriptorField<PasswordAlreadySetError, Object?>(
        'message',
        (entity) => entity.message,
        (entity, value) => entity.copyWith(message: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(PasswordAlreadySetError entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<PasswordAlreadySetError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return PasswordAlreadySetError.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<PasswordAlreadySetError, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<PasswordAlreadySetError, Object?>?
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
