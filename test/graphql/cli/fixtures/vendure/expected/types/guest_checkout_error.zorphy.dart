// dart format width=80
part of 'guest_checkout_error.dart';

// ignore_for_file: type=lint
final class GuestCheckoutError
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GuestCheckoutError.fromTrusted({
    required this.errorCode,
    required this.errorDetail,
    required this.message,
  });

  final ErrorCode errorCode;

  final String errorDetail;

  final String message;

  static const GuestCheckoutErrorLenses lenses = GuestCheckoutErrorLenses();

  static const ZorphyValueDescriptor<GuestCheckoutError> descriptor =
      _GuestCheckoutErrorDescriptor._();

  static const String errorCodePointer = '/errorCode';

  static const String errorDetailPointer = '/errorDetail';

  static const String messagePointer = '/message';

  GuestCheckoutErrorCopyWith get copyWith => _GuestCheckoutErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GuestCheckoutError &&
        this.errorCode == other.errorCode &&
        this.errorDetail == other.errorDetail &&
        this.message == other.message;
  }

  @override
  int get hashCode => Object.hashAll([errorCode, errorDetail, message]);

  @override
  String toString() =>
      'GuestCheckoutError(errorCode: ${errorCode}, errorDetail: ${errorDetail}, message: ${message})';

  static ZorphyBoundaryResult<GuestCheckoutError> fromWire(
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
      return BoundaryErr<GuestCheckoutError>(
        targetType: 'GuestCheckoutError',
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
        if (!<String>{'errorCode', 'errorDetail', 'message'}.contains(key)) {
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
    final Object? raw_errorDetail = rawMap['errorDetail'];
    final String? _errorDetail = _boundaryAs<String>(
      raw_errorDetail,
      errorDetailPointer,
      violations,
    );
    final Object? raw_message = rawMap['message'];
    final String? _message = _boundaryAs<String>(
      raw_message,
      messagePointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<GuestCheckoutError>(
        targetType: 'GuestCheckoutError',
        violations: violations,
      );
    }
    return BoundaryOk<GuestCheckoutError>(
      GuestCheckoutError.fromTrusted(
        errorCode: _errorCode!,
        errorDetail: _errorDetail!,
        message: _message!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GuestCheckoutError',
      );
    }
    final map = <String, Object?>{};
    map['errorCode'] = this.errorCode.toWire();
    map['errorDetail'] = this.errorDetail;
    map['message'] = this.message;
    return map;
  }

  static ZorphyBoundaryResult<GuestCheckoutError> fromJson(
    Map<String, dynamic> json,
  ) {
    return GuestCheckoutError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GuestCheckoutError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GuestCheckoutError, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      errorCodePointer => ZorphyLens<GuestCheckoutError, Object?>(
        path: errorCodePointer,
        get: (root) => root.errorCode,
        set: (root, value) => root.copyWith(errorCode: value as ErrorCode),
      ),
      errorDetailPointer => ZorphyLens<GuestCheckoutError, Object?>(
        path: errorDetailPointer,
        get: (root) => root.errorDetail,
        set: (root, value) => root.copyWith(errorDetail: value as String),
      ),
      messagePointer => ZorphyLens<GuestCheckoutError, Object?>(
        path: messagePointer,
        get: (root) => root.message,
        set: (root, value) => root.copyWith(message: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class GuestCheckoutErrorCopyWith {
  GuestCheckoutError call({
    ErrorCode? errorCode,
    String? errorDetail,
    String? message,
  });
}

final class _GuestCheckoutErrorCopyWith implements GuestCheckoutErrorCopyWith {
  const _GuestCheckoutErrorCopyWith(this._value);

  final GuestCheckoutError _value;

  @override
  GuestCheckoutError call({
    Object? errorCode,
    Object? errorDetail,
    Object? message,
  }) {
    _value;
    return GuestCheckoutError.fromTrusted(
      errorCode: errorCode == null ? _value.errorCode : errorCode as ErrorCode,
      errorDetail: errorDetail == null
          ? _value.errorDetail
          : errorDetail as String,
      message: message == null ? _value.message : message as String,
    );
  }
}

class GuestCheckoutErrorMockData {
  GuestCheckoutErrorMockData._();

  static GuestCheckoutError single({int seed = 0, int depth = 0}) {
    return GuestCheckoutError.fromTrusted(
      errorCode: ErrorCode.values[seed % ErrorCode.values.length],
      errorDetail: 'errordetail-${seed}',
      message: 'message-${seed}',
    );
  }

  static GuestCheckoutError? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GuestCheckoutError> list({int count = 10}) {
    return List<GuestCheckoutError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GuestCheckoutErrorWireFixtures {
  GuestCheckoutErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GuestCheckoutErrorMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('errorCode'));
    maps.add(Map<String, Object?>.of(base)..remove('errorDetail'));
    maps.add(Map<String, Object?>.of(base)..['errorDetail'] = 12345);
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

/// Typed lenses over [GuestCheckoutError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GuestCheckoutError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GuestCheckoutErrorLenses {
  const GuestCheckoutErrorLenses();

  ZorphyLens<GuestCheckoutError, ErrorCode> get errorCode =>
      const ZorphyLens<GuestCheckoutError, ErrorCode>(
        path: GuestCheckoutError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static ErrorCode _getErrorCode(GuestCheckoutError root) => root.errorCode;

  static GuestCheckoutError _setErrorCode(
    GuestCheckoutError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  ZorphyLens<GuestCheckoutError, String> get errorDetail =>
      const ZorphyLens<GuestCheckoutError, String>(
        path: GuestCheckoutError.errorDetailPointer,
        get: _getErrorDetail,
        set: _setErrorDetail,
      );

  static String _getErrorDetail(GuestCheckoutError root) => root.errorDetail;

  static GuestCheckoutError _setErrorDetail(
    GuestCheckoutError root,
    String value,
  ) => root.copyWith(errorDetail: value);

  ZorphyLens<GuestCheckoutError, String> get message =>
      const ZorphyLens<GuestCheckoutError, String>(
        path: GuestCheckoutError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static String _getMessage(GuestCheckoutError root) => root.message;

  static GuestCheckoutError _setMessage(
    GuestCheckoutError root,
    String value,
  ) => root.copyWith(message: value);
}

/// Typed field descriptors over [GuestCheckoutError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GuestCheckoutErrorFields.all`.
abstract final class GuestCheckoutErrorFields {
  static const ZorphyField<GuestCheckoutError, ErrorCode> errorCode =
      ZorphyField<GuestCheckoutError, ErrorCode>(
        name: 'errorCode',
        jsonKey: 'errorCode',
        pointer: GuestCheckoutError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static const ZorphyField<GuestCheckoutError, String> errorDetail =
      ZorphyField<GuestCheckoutError, String>(
        name: 'errorDetail',
        jsonKey: 'errorDetail',
        pointer: GuestCheckoutError.errorDetailPointer,
        get: _getErrorDetail,
        set: _setErrorDetail,
      );

  static const ZorphyField<GuestCheckoutError, String> message =
      ZorphyField<GuestCheckoutError, String>(
        name: 'message',
        jsonKey: 'message',
        pointer: GuestCheckoutError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static final List<ZorphyField<GuestCheckoutError, Object?>> all =
      List.unmodifiable([
        errorCode.asObject,
        errorDetail.asObject,
        message.asObject,
      ]);

  static ErrorCode _getErrorCode(GuestCheckoutError root) => root.errorCode;

  static GuestCheckoutError _setErrorCode(
    GuestCheckoutError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  static String _getErrorDetail(GuestCheckoutError root) => root.errorDetail;

  static GuestCheckoutError _setErrorDetail(
    GuestCheckoutError root,
    String value,
  ) => root.copyWith(errorDetail: value);

  static String _getMessage(GuestCheckoutError root) => root.message;

  static GuestCheckoutError _setMessage(
    GuestCheckoutError root,
    String value,
  ) => root.copyWith(message: value);
}

/// The reflection-free value descriptor for [GuestCheckoutError] (arrrrny/zorphy#1167).
final class _GuestCheckoutErrorDescriptor
    implements ZorphyValueDescriptor<GuestCheckoutError> {
  const _GuestCheckoutErrorDescriptor._();

  static final List<ZorphyDescriptorField<GuestCheckoutError, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<GuestCheckoutError, Object?>(
      'errorCode',
      (entity) => entity.errorCode,
      (entity, value) => entity.copyWith(errorCode: value as ErrorCode),
    )),
    (ZorphyDescriptorField<GuestCheckoutError, Object?>(
      'errorDetail',
      (entity) => entity.errorDetail,
      (entity, value) => entity.copyWith(errorDetail: value as String),
    )),
    (ZorphyDescriptorField<GuestCheckoutError, Object?>(
      'message',
      (entity) => entity.message,
      (entity, value) => entity.copyWith(message: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GuestCheckoutError.errorCodePointer,
    GuestCheckoutError.errorDetailPointer,
    GuestCheckoutError.messagePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GuestCheckoutError.errorCodePointer,
    GuestCheckoutError.errorDetailPointer,
    GuestCheckoutError.messagePointer,
  ];

  String get typeName {
    return 'GuestCheckoutError';
  }

  List<ZorphyDescriptorField<GuestCheckoutError, Object?>> get fields {
    return [
      ZorphyDescriptorField<GuestCheckoutError, Object?>(
        'errorCode',
        (entity) => entity.errorCode,
        (entity, value) => entity.copyWith(errorCode: value as ErrorCode),
      ),
      ZorphyDescriptorField<GuestCheckoutError, Object?>(
        'errorDetail',
        (entity) => entity.errorDetail,
        (entity, value) => entity.copyWith(errorDetail: value as String),
      ),
      ZorphyDescriptorField<GuestCheckoutError, Object?>(
        'message',
        (entity) => entity.message,
        (entity, value) => entity.copyWith(message: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(GuestCheckoutError entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GuestCheckoutError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GuestCheckoutError.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GuestCheckoutError, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GuestCheckoutError, Object?>?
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
