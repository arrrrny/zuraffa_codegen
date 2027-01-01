// dart format width=80
part of 'ineligible_payment_method_error.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class IneligiblePaymentMethodError
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const IneligiblePaymentMethodError.fromTrusted({
    this.eligibilityCheckerMessage,
    required this.errorCode,
    required this.message,
  });

  final String? eligibilityCheckerMessage;

  final ErrorCode errorCode;

  final String message;

  static const IneligiblePaymentMethodErrorLenses lenses =
      IneligiblePaymentMethodErrorLenses();

  static const ZorphyValueDescriptor<IneligiblePaymentMethodError> descriptor =
      _IneligiblePaymentMethodErrorDescriptor._();

  static const String eligibilityCheckerMessagePointer =
      '/eligibilityCheckerMessage';

  static const String errorCodePointer = '/errorCode';

  static const String messagePointer = '/message';

  IneligiblePaymentMethodErrorCopyWith get copyWith =>
      _IneligiblePaymentMethodErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is IneligiblePaymentMethodError &&
        this.eligibilityCheckerMessage == other.eligibilityCheckerMessage &&
        this.errorCode == other.errorCode &&
        this.message == other.message;
  }

  @override
  int get hashCode =>
      Object.hashAll([eligibilityCheckerMessage, errorCode, message]);

  @override
  String toString() =>
      'IneligiblePaymentMethodError(eligibilityCheckerMessage: ${eligibilityCheckerMessage}, errorCode: ${errorCode}, message: ${message})';

  static ZorphyBoundaryResult<IneligiblePaymentMethodError> fromWire(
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
      return BoundaryErr<IneligiblePaymentMethodError>(
        targetType: 'IneligiblePaymentMethodError',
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
          'eligibilityCheckerMessage',
          'errorCode',
          'message',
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
    final Object? raw_eligibilityCheckerMessage =
        rawMap['eligibilityCheckerMessage'];
    String? _eligibilityCheckerMessage;
    if (raw_eligibilityCheckerMessage != null) {
      _eligibilityCheckerMessage = _boundaryAs<String>(
        raw_eligibilityCheckerMessage,
        eligibilityCheckerMessagePointer,
        violations,
      );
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
      return BoundaryErr<IneligiblePaymentMethodError>(
        targetType: 'IneligiblePaymentMethodError',
        violations: violations,
      );
    }
    return BoundaryOk<IneligiblePaymentMethodError>(
      IneligiblePaymentMethodError.fromTrusted(
        eligibilityCheckerMessage: _eligibilityCheckerMessage,
        errorCode: _errorCode!,
        message: _message!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding IneligiblePaymentMethodError',
      );
    }
    final map = <String, Object?>{};
    final _eligibilityCheckerMessage = this.eligibilityCheckerMessage;
    if (_eligibilityCheckerMessage != null) {
      map['eligibilityCheckerMessage'] = _eligibilityCheckerMessage;
    }
    map['errorCode'] = this.errorCode.toWire();
    map['message'] = this.message;
    return map;
  }

  static ZorphyBoundaryResult<IneligiblePaymentMethodError> fromJson(
    Map<String, dynamic> json,
  ) {
    return IneligiblePaymentMethodError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [IneligiblePaymentMethodError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<IneligiblePaymentMethodError, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      eligibilityCheckerMessagePointer =>
        ZorphyLens<IneligiblePaymentMethodError, Object?>(
          path: eligibilityCheckerMessagePointer,
          get: (root) => root.eligibilityCheckerMessage,
          set: (root, value) =>
              root.copyWith(eligibilityCheckerMessage: value as String?),
        ),
      errorCodePointer => ZorphyLens<IneligiblePaymentMethodError, Object?>(
        path: errorCodePointer,
        get: (root) => root.errorCode,
        set: (root, value) => root.copyWith(errorCode: value as ErrorCode),
      ),
      messagePointer => ZorphyLens<IneligiblePaymentMethodError, Object?>(
        path: messagePointer,
        get: (root) => root.message,
        set: (root, value) => root.copyWith(message: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class IneligiblePaymentMethodErrorCopyWith {
  IneligiblePaymentMethodError call({
    Object? eligibilityCheckerMessage = _sentinel,
    ErrorCode? errorCode,
    String? message,
  });
}

final class _IneligiblePaymentMethodErrorCopyWith
    implements IneligiblePaymentMethodErrorCopyWith {
  const _IneligiblePaymentMethodErrorCopyWith(this._value);

  final IneligiblePaymentMethodError _value;

  @override
  IneligiblePaymentMethodError call({
    Object? eligibilityCheckerMessage = _sentinel,
    Object? errorCode,
    Object? message,
  }) {
    _value;
    return IneligiblePaymentMethodError.fromTrusted(
      eligibilityCheckerMessage:
          _zorphyCopyWithIdentical(eligibilityCheckerMessage, _sentinel)
          ? _value.eligibilityCheckerMessage
          : eligibilityCheckerMessage as String?,
      errorCode: errorCode == null ? _value.errorCode : errorCode as ErrorCode,
      message: message == null ? _value.message : message as String,
    );
  }
}

class IneligiblePaymentMethodErrorMockData {
  IneligiblePaymentMethodErrorMockData._();

  static IneligiblePaymentMethodError single({int seed = 0, int depth = 0}) {
    return IneligiblePaymentMethodError.fromTrusted(
      eligibilityCheckerMessage: 'eligibilitycheckermessage-${seed}',
      errorCode: ErrorCode.values[seed % ErrorCode.values.length],
      message: 'message-${seed}',
    );
  }

  static IneligiblePaymentMethodError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<IneligiblePaymentMethodError> list({int count = 10}) {
    return List<IneligiblePaymentMethodError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class IneligiblePaymentMethodErrorWireFixtures {
  IneligiblePaymentMethodErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return IneligiblePaymentMethodErrorMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(
      Map<String, Object?>.of(base)..['eligibilityCheckerMessage'] = 12345,
    );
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

/// Typed lenses over [IneligiblePaymentMethodError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `IneligiblePaymentMethodError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class IneligiblePaymentMethodErrorLenses {
  const IneligiblePaymentMethodErrorLenses();

  ZorphyLens<IneligiblePaymentMethodError, String?>
  get eligibilityCheckerMessage =>
      const ZorphyLens<IneligiblePaymentMethodError, String?>(
        path: IneligiblePaymentMethodError.eligibilityCheckerMessagePointer,
        get: _getEligibilityCheckerMessage,
        set: _setEligibilityCheckerMessage,
      );

  static String? _getEligibilityCheckerMessage(
    IneligiblePaymentMethodError root,
  ) => root.eligibilityCheckerMessage;

  static IneligiblePaymentMethodError _setEligibilityCheckerMessage(
    IneligiblePaymentMethodError root,
    String? value,
  ) => root.copyWith(eligibilityCheckerMessage: value);

  ZorphyLens<IneligiblePaymentMethodError, ErrorCode> get errorCode =>
      const ZorphyLens<IneligiblePaymentMethodError, ErrorCode>(
        path: IneligiblePaymentMethodError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static ErrorCode _getErrorCode(IneligiblePaymentMethodError root) =>
      root.errorCode;

  static IneligiblePaymentMethodError _setErrorCode(
    IneligiblePaymentMethodError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  ZorphyLens<IneligiblePaymentMethodError, String> get message =>
      const ZorphyLens<IneligiblePaymentMethodError, String>(
        path: IneligiblePaymentMethodError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static String _getMessage(IneligiblePaymentMethodError root) => root.message;

  static IneligiblePaymentMethodError _setMessage(
    IneligiblePaymentMethodError root,
    String value,
  ) => root.copyWith(message: value);
}

/// Typed field descriptors over [IneligiblePaymentMethodError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `IneligiblePaymentMethodErrorFields.all`.
abstract final class IneligiblePaymentMethodErrorFields {
  static const ZorphyField<IneligiblePaymentMethodError, String?>
  eligibilityCheckerMessage =
      ZorphyField<IneligiblePaymentMethodError, String?>(
        name: 'eligibilityCheckerMessage',
        jsonKey: 'eligibilityCheckerMessage',
        pointer: IneligiblePaymentMethodError.eligibilityCheckerMessagePointer,
        get: _getEligibilityCheckerMessage,
        set: _setEligibilityCheckerMessage,
      );

  static const ZorphyField<IneligiblePaymentMethodError, ErrorCode> errorCode =
      ZorphyField<IneligiblePaymentMethodError, ErrorCode>(
        name: 'errorCode',
        jsonKey: 'errorCode',
        pointer: IneligiblePaymentMethodError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static const ZorphyField<IneligiblePaymentMethodError, String> message =
      ZorphyField<IneligiblePaymentMethodError, String>(
        name: 'message',
        jsonKey: 'message',
        pointer: IneligiblePaymentMethodError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static final List<ZorphyField<IneligiblePaymentMethodError, Object?>> all =
      List.unmodifiable([
        eligibilityCheckerMessage.asObject,
        errorCode.asObject,
        message.asObject,
      ]);

  static String? _getEligibilityCheckerMessage(
    IneligiblePaymentMethodError root,
  ) => root.eligibilityCheckerMessage;

  static IneligiblePaymentMethodError _setEligibilityCheckerMessage(
    IneligiblePaymentMethodError root,
    String? value,
  ) => root.copyWith(eligibilityCheckerMessage: value);

  static ErrorCode _getErrorCode(IneligiblePaymentMethodError root) =>
      root.errorCode;

  static IneligiblePaymentMethodError _setErrorCode(
    IneligiblePaymentMethodError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  static String _getMessage(IneligiblePaymentMethodError root) => root.message;

  static IneligiblePaymentMethodError _setMessage(
    IneligiblePaymentMethodError root,
    String value,
  ) => root.copyWith(message: value);
}

/// The reflection-free value descriptor for [IneligiblePaymentMethodError] (arrrrny/zorphy#1167).
final class _IneligiblePaymentMethodErrorDescriptor
    implements ZorphyValueDescriptor<IneligiblePaymentMethodError> {
  const _IneligiblePaymentMethodErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<IneligiblePaymentMethodError, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<IneligiblePaymentMethodError, Object?>(
      'eligibilityCheckerMessage',
      (entity) => entity.eligibilityCheckerMessage,
      (entity, value) =>
          entity.copyWith(eligibilityCheckerMessage: value as String?),
    )),
    (ZorphyDescriptorField<IneligiblePaymentMethodError, Object?>(
      'errorCode',
      (entity) => entity.errorCode,
      (entity, value) => entity.copyWith(errorCode: value as ErrorCode),
    )),
    (ZorphyDescriptorField<IneligiblePaymentMethodError, Object?>(
      'message',
      (entity) => entity.message,
      (entity, value) => entity.copyWith(message: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    IneligiblePaymentMethodError.eligibilityCheckerMessagePointer,
    IneligiblePaymentMethodError.errorCodePointer,
    IneligiblePaymentMethodError.messagePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    IneligiblePaymentMethodError.eligibilityCheckerMessagePointer,
    IneligiblePaymentMethodError.errorCodePointer,
    IneligiblePaymentMethodError.messagePointer,
  ];

  String get typeName {
    return 'IneligiblePaymentMethodError';
  }

  List<ZorphyDescriptorField<IneligiblePaymentMethodError, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<IneligiblePaymentMethodError, Object?>(
        'eligibilityCheckerMessage',
        (entity) => entity.eligibilityCheckerMessage,
        (entity, value) =>
            entity.copyWith(eligibilityCheckerMessage: value as String?),
      ),
      ZorphyDescriptorField<IneligiblePaymentMethodError, Object?>(
        'errorCode',
        (entity) => entity.errorCode,
        (entity, value) => entity.copyWith(errorCode: value as ErrorCode),
      ),
      ZorphyDescriptorField<IneligiblePaymentMethodError, Object?>(
        'message',
        (entity) => entity.message,
        (entity, value) => entity.copyWith(message: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(IneligiblePaymentMethodError entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<IneligiblePaymentMethodError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return IneligiblePaymentMethodError.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<IneligiblePaymentMethodError, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<IneligiblePaymentMethodError, Object?>?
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
