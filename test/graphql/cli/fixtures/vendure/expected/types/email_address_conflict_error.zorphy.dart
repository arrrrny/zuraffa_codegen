// dart format width=80
part of 'email_address_conflict_error.dart';

// ignore_for_file: type=lint
final class EmailAddressConflictError
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const EmailAddressConflictError.fromTrusted({
    required this.errorCode,
    required this.message,
  });

  final ErrorCode errorCode;

  final String message;

  static const EmailAddressConflictErrorLenses lenses =
      EmailAddressConflictErrorLenses();

  static const ZorphyValueDescriptor<EmailAddressConflictError> descriptor =
      _EmailAddressConflictErrorDescriptor._();

  static const String errorCodePointer = '/errorCode';

  static const String messagePointer = '/message';

  EmailAddressConflictErrorCopyWith get copyWith =>
      _EmailAddressConflictErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is EmailAddressConflictError &&
        this.errorCode == other.errorCode &&
        this.message == other.message;
  }

  @override
  int get hashCode => Object.hashAll([errorCode, message]);

  @override
  String toString() =>
      'EmailAddressConflictError(errorCode: ${errorCode}, message: ${message})';

  static ZorphyBoundaryResult<EmailAddressConflictError> fromWire(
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
      return BoundaryErr<EmailAddressConflictError>(
        targetType: 'EmailAddressConflictError',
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
      return BoundaryErr<EmailAddressConflictError>(
        targetType: 'EmailAddressConflictError',
        violations: violations,
      );
    }
    return BoundaryOk<EmailAddressConflictError>(
      EmailAddressConflictError.fromTrusted(
        errorCode: _errorCode!,
        message: _message!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding EmailAddressConflictError',
      );
    }
    final map = <String, Object?>{};
    map['errorCode'] = this.errorCode.toWire();
    map['message'] = this.message;
    return map;
  }

  static ZorphyBoundaryResult<EmailAddressConflictError> fromJson(
    Map<String, dynamic> json,
  ) {
    return EmailAddressConflictError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [EmailAddressConflictError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<EmailAddressConflictError, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      errorCodePointer => ZorphyLens<EmailAddressConflictError, Object?>(
        path: errorCodePointer,
        get: (root) => root.errorCode,
        set: (root, value) => root.copyWith(errorCode: value as ErrorCode),
      ),
      messagePointer => ZorphyLens<EmailAddressConflictError, Object?>(
        path: messagePointer,
        get: (root) => root.message,
        set: (root, value) => root.copyWith(message: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class EmailAddressConflictErrorCopyWith {
  EmailAddressConflictError call({ErrorCode? errorCode, String? message});
}

final class _EmailAddressConflictErrorCopyWith
    implements EmailAddressConflictErrorCopyWith {
  const _EmailAddressConflictErrorCopyWith(this._value);

  final EmailAddressConflictError _value;

  @override
  EmailAddressConflictError call({Object? errorCode, Object? message}) {
    _value;
    return EmailAddressConflictError.fromTrusted(
      errorCode: errorCode == null ? _value.errorCode : errorCode as ErrorCode,
      message: message == null ? _value.message : message as String,
    );
  }
}

class EmailAddressConflictErrorMockData {
  EmailAddressConflictErrorMockData._();

  static EmailAddressConflictError single({int seed = 0, int depth = 0}) {
    return EmailAddressConflictError.fromTrusted(
      errorCode: ErrorCode.values[seed % ErrorCode.values.length],
      message: 'message-${seed}',
    );
  }

  static EmailAddressConflictError? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<EmailAddressConflictError> list({int count = 10}) {
    return List<EmailAddressConflictError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class EmailAddressConflictErrorWireFixtures {
  EmailAddressConflictErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return EmailAddressConflictErrorMockData.single(seed: seed).toWire();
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

/// Typed lenses over [EmailAddressConflictError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `EmailAddressConflictError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class EmailAddressConflictErrorLenses {
  const EmailAddressConflictErrorLenses();

  ZorphyLens<EmailAddressConflictError, ErrorCode> get errorCode =>
      const ZorphyLens<EmailAddressConflictError, ErrorCode>(
        path: EmailAddressConflictError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static ErrorCode _getErrorCode(EmailAddressConflictError root) =>
      root.errorCode;

  static EmailAddressConflictError _setErrorCode(
    EmailAddressConflictError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  ZorphyLens<EmailAddressConflictError, String> get message =>
      const ZorphyLens<EmailAddressConflictError, String>(
        path: EmailAddressConflictError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static String _getMessage(EmailAddressConflictError root) => root.message;

  static EmailAddressConflictError _setMessage(
    EmailAddressConflictError root,
    String value,
  ) => root.copyWith(message: value);
}

/// Typed field descriptors over [EmailAddressConflictError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `EmailAddressConflictErrorFields.all`.
abstract final class EmailAddressConflictErrorFields {
  static const ZorphyField<EmailAddressConflictError, ErrorCode> errorCode =
      ZorphyField<EmailAddressConflictError, ErrorCode>(
        name: 'errorCode',
        jsonKey: 'errorCode',
        pointer: EmailAddressConflictError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static const ZorphyField<EmailAddressConflictError, String> message =
      ZorphyField<EmailAddressConflictError, String>(
        name: 'message',
        jsonKey: 'message',
        pointer: EmailAddressConflictError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static final List<ZorphyField<EmailAddressConflictError, Object?>> all =
      List.unmodifiable([errorCode.asObject, message.asObject]);

  static ErrorCode _getErrorCode(EmailAddressConflictError root) =>
      root.errorCode;

  static EmailAddressConflictError _setErrorCode(
    EmailAddressConflictError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  static String _getMessage(EmailAddressConflictError root) => root.message;

  static EmailAddressConflictError _setMessage(
    EmailAddressConflictError root,
    String value,
  ) => root.copyWith(message: value);
}

/// The reflection-free value descriptor for [EmailAddressConflictError] (arrrrny/zorphy#1167).
final class _EmailAddressConflictErrorDescriptor
    implements ZorphyValueDescriptor<EmailAddressConflictError> {
  const _EmailAddressConflictErrorDescriptor._();

  static final List<ZorphyDescriptorField<EmailAddressConflictError, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<EmailAddressConflictError, Object?>(
      'errorCode',
      (entity) => entity.errorCode,
      (entity, value) => entity.copyWith(errorCode: value as ErrorCode),
    )),
    (ZorphyDescriptorField<EmailAddressConflictError, Object?>(
      'message',
      (entity) => entity.message,
      (entity, value) => entity.copyWith(message: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    EmailAddressConflictError.errorCodePointer,
    EmailAddressConflictError.messagePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    EmailAddressConflictError.errorCodePointer,
    EmailAddressConflictError.messagePointer,
  ];

  String get typeName {
    return 'EmailAddressConflictError';
  }

  List<ZorphyDescriptorField<EmailAddressConflictError, Object?>> get fields {
    return [
      ZorphyDescriptorField<EmailAddressConflictError, Object?>(
        'errorCode',
        (entity) => entity.errorCode,
        (entity, value) => entity.copyWith(errorCode: value as ErrorCode),
      ),
      ZorphyDescriptorField<EmailAddressConflictError, Object?>(
        'message',
        (entity) => entity.message,
        (entity, value) => entity.copyWith(message: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(EmailAddressConflictError entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<EmailAddressConflictError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return EmailAddressConflictError.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<EmailAddressConflictError, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<EmailAddressConflictError, Object?>?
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
