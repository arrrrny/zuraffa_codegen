// dart format width=80
part of 'no_active_order_error.dart';

// ignore_for_file: type=lint
final class NoActiveOrderError
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const NoActiveOrderError.fromTrusted({
    required this.errorCode,
    required this.message,
  });

  final ErrorCode errorCode;

  final String message;

  static const NoActiveOrderErrorLenses lenses = NoActiveOrderErrorLenses();

  static const ZorphyValueDescriptor<NoActiveOrderError> descriptor =
      _NoActiveOrderErrorDescriptor._();

  static const String errorCodePointer = '/errorCode';

  static const String messagePointer = '/message';

  NoActiveOrderErrorCopyWith get copyWith => _NoActiveOrderErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NoActiveOrderError &&
        this.errorCode == other.errorCode &&
        this.message == other.message;
  }

  @override
  int get hashCode => Object.hashAll([errorCode, message]);

  @override
  String toString() =>
      'NoActiveOrderError(errorCode: ${errorCode}, message: ${message})';

  static ZorphyBoundaryResult<NoActiveOrderError> fromWire(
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
      return BoundaryErr<NoActiveOrderError>(
        targetType: 'NoActiveOrderError',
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
      return BoundaryErr<NoActiveOrderError>(
        targetType: 'NoActiveOrderError',
        violations: violations,
      );
    }
    return BoundaryOk<NoActiveOrderError>(
      NoActiveOrderError.fromTrusted(
        errorCode: _errorCode!,
        message: _message!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding NoActiveOrderError',
      );
    }
    final map = <String, Object?>{};
    map['errorCode'] = this.errorCode.toWire();
    map['message'] = this.message;
    return map;
  }

  static ZorphyBoundaryResult<NoActiveOrderError> fromJson(
    Map<String, dynamic> json,
  ) {
    return NoActiveOrderError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [NoActiveOrderError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<NoActiveOrderError, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      errorCodePointer => ZorphyLens<NoActiveOrderError, Object?>(
        path: errorCodePointer,
        get: (root) => root.errorCode,
        set: (root, value) => root.copyWith(errorCode: value as ErrorCode),
      ),
      messagePointer => ZorphyLens<NoActiveOrderError, Object?>(
        path: messagePointer,
        get: (root) => root.message,
        set: (root, value) => root.copyWith(message: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class NoActiveOrderErrorCopyWith {
  NoActiveOrderError call({ErrorCode? errorCode, String? message});
}

final class _NoActiveOrderErrorCopyWith implements NoActiveOrderErrorCopyWith {
  const _NoActiveOrderErrorCopyWith(this._value);

  final NoActiveOrderError _value;

  @override
  NoActiveOrderError call({Object? errorCode, Object? message}) {
    _value;
    return NoActiveOrderError.fromTrusted(
      errorCode: errorCode == null ? _value.errorCode : errorCode as ErrorCode,
      message: message == null ? _value.message : message as String,
    );
  }
}

class NoActiveOrderErrorMockData {
  NoActiveOrderErrorMockData._();

  static NoActiveOrderError single({int seed = 0, int depth = 0}) {
    return NoActiveOrderError.fromTrusted(
      errorCode: ErrorCode.values[seed % ErrorCode.values.length],
      message: 'message-${seed}',
    );
  }

  static NoActiveOrderError? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<NoActiveOrderError> list({int count = 10}) {
    return List<NoActiveOrderError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class NoActiveOrderErrorWireFixtures {
  NoActiveOrderErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return NoActiveOrderErrorMockData.single(seed: seed).toWire();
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

/// Typed lenses over [NoActiveOrderError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `NoActiveOrderError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class NoActiveOrderErrorLenses {
  const NoActiveOrderErrorLenses();

  ZorphyLens<NoActiveOrderError, ErrorCode> get errorCode =>
      const ZorphyLens<NoActiveOrderError, ErrorCode>(
        path: NoActiveOrderError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static ErrorCode _getErrorCode(NoActiveOrderError root) => root.errorCode;

  static NoActiveOrderError _setErrorCode(
    NoActiveOrderError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  ZorphyLens<NoActiveOrderError, String> get message =>
      const ZorphyLens<NoActiveOrderError, String>(
        path: NoActiveOrderError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static String _getMessage(NoActiveOrderError root) => root.message;

  static NoActiveOrderError _setMessage(
    NoActiveOrderError root,
    String value,
  ) => root.copyWith(message: value);
}

/// Typed field descriptors over [NoActiveOrderError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `NoActiveOrderErrorFields.all`.
abstract final class NoActiveOrderErrorFields {
  static const ZorphyField<NoActiveOrderError, ErrorCode> errorCode =
      ZorphyField<NoActiveOrderError, ErrorCode>(
        name: 'errorCode',
        jsonKey: 'errorCode',
        pointer: NoActiveOrderError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static const ZorphyField<NoActiveOrderError, String> message =
      ZorphyField<NoActiveOrderError, String>(
        name: 'message',
        jsonKey: 'message',
        pointer: NoActiveOrderError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static final List<ZorphyField<NoActiveOrderError, Object?>> all =
      List.unmodifiable([errorCode.asObject, message.asObject]);

  static ErrorCode _getErrorCode(NoActiveOrderError root) => root.errorCode;

  static NoActiveOrderError _setErrorCode(
    NoActiveOrderError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  static String _getMessage(NoActiveOrderError root) => root.message;

  static NoActiveOrderError _setMessage(
    NoActiveOrderError root,
    String value,
  ) => root.copyWith(message: value);
}

/// The reflection-free value descriptor for [NoActiveOrderError] (arrrrny/zorphy#1167).
final class _NoActiveOrderErrorDescriptor
    implements ZorphyValueDescriptor<NoActiveOrderError> {
  const _NoActiveOrderErrorDescriptor._();

  static final List<ZorphyDescriptorField<NoActiveOrderError, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<NoActiveOrderError, Object?>(
      'errorCode',
      (entity) => entity.errorCode,
      (entity, value) => entity.copyWith(errorCode: value as ErrorCode),
    )),
    (ZorphyDescriptorField<NoActiveOrderError, Object?>(
      'message',
      (entity) => entity.message,
      (entity, value) => entity.copyWith(message: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    NoActiveOrderError.errorCodePointer,
    NoActiveOrderError.messagePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    NoActiveOrderError.errorCodePointer,
    NoActiveOrderError.messagePointer,
  ];

  String get typeName {
    return 'NoActiveOrderError';
  }

  List<ZorphyDescriptorField<NoActiveOrderError, Object?>> get fields {
    return [
      ZorphyDescriptorField<NoActiveOrderError, Object?>(
        'errorCode',
        (entity) => entity.errorCode,
        (entity, value) => entity.copyWith(errorCode: value as ErrorCode),
      ),
      ZorphyDescriptorField<NoActiveOrderError, Object?>(
        'message',
        (entity) => entity.message,
        (entity, value) => entity.copyWith(message: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(NoActiveOrderError entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<NoActiveOrderError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return NoActiveOrderError.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<NoActiveOrderError, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<NoActiveOrderError, Object?>?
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
