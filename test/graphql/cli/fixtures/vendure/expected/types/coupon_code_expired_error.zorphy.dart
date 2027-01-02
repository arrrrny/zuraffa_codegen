// dart format width=80
part of 'coupon_code_expired_error.dart';

// ignore_for_file: type=lint
final class CouponCodeExpiredError
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const CouponCodeExpiredError.fromTrusted({
    required this.couponCode,
    required this.errorCode,
    required this.message,
  });

  final String couponCode;

  final ErrorCode errorCode;

  final String message;

  static const CouponCodeExpiredErrorLenses lenses =
      CouponCodeExpiredErrorLenses();

  static const ZorphyValueDescriptor<CouponCodeExpiredError> descriptor =
      _CouponCodeExpiredErrorDescriptor._();

  static const String couponCodePointer = '/couponCode';

  static const String errorCodePointer = '/errorCode';

  static const String messagePointer = '/message';

  CouponCodeExpiredErrorCopyWith get copyWith =>
      _CouponCodeExpiredErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CouponCodeExpiredError &&
        this.couponCode == other.couponCode &&
        this.errorCode == other.errorCode &&
        this.message == other.message;
  }

  @override
  int get hashCode => Object.hashAll([couponCode, errorCode, message]);

  @override
  String toString() =>
      'CouponCodeExpiredError(couponCode: ${couponCode}, errorCode: ${errorCode}, message: ${message})';

  static ZorphyBoundaryResult<CouponCodeExpiredError> fromWire(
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
      return BoundaryErr<CouponCodeExpiredError>(
        targetType: 'CouponCodeExpiredError',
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
        if (!<String>{'couponCode', 'errorCode', 'message'}.contains(key)) {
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
    final Object? raw_couponCode = rawMap['couponCode'];
    final String? _couponCode = _boundaryAs<String>(
      raw_couponCode,
      couponCodePointer,
      violations,
    );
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
      return BoundaryErr<CouponCodeExpiredError>(
        targetType: 'CouponCodeExpiredError',
        violations: violations,
      );
    }
    return BoundaryOk<CouponCodeExpiredError>(
      CouponCodeExpiredError.fromTrusted(
        couponCode: _couponCode!,
        errorCode: _errorCode!,
        message: _message!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CouponCodeExpiredError',
      );
    }
    final map = <String, Object?>{};
    map['couponCode'] = this.couponCode;
    map['errorCode'] = this.errorCode.toWire();
    map['message'] = this.message;
    return map;
  }

  static ZorphyBoundaryResult<CouponCodeExpiredError> fromJson(
    Map<String, dynamic> json,
  ) {
    return CouponCodeExpiredError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CouponCodeExpiredError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CouponCodeExpiredError, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      couponCodePointer => ZorphyLens<CouponCodeExpiredError, Object?>(
        path: couponCodePointer,
        get: (root) => root.couponCode,
        set: (root, value) => root.copyWith(couponCode: value as String),
      ),
      errorCodePointer => ZorphyLens<CouponCodeExpiredError, Object?>(
        path: errorCodePointer,
        get: (root) => root.errorCode,
        set: (root, value) => root.copyWith(errorCode: value as ErrorCode),
      ),
      messagePointer => ZorphyLens<CouponCodeExpiredError, Object?>(
        path: messagePointer,
        get: (root) => root.message,
        set: (root, value) => root.copyWith(message: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class CouponCodeExpiredErrorCopyWith {
  CouponCodeExpiredError call({
    String? couponCode,
    ErrorCode? errorCode,
    String? message,
  });
}

final class _CouponCodeExpiredErrorCopyWith
    implements CouponCodeExpiredErrorCopyWith {
  const _CouponCodeExpiredErrorCopyWith(this._value);

  final CouponCodeExpiredError _value;

  @override
  CouponCodeExpiredError call({
    Object? couponCode,
    Object? errorCode,
    Object? message,
  }) {
    _value;
    return CouponCodeExpiredError.fromTrusted(
      couponCode: couponCode == null ? _value.couponCode : couponCode as String,
      errorCode: errorCode == null ? _value.errorCode : errorCode as ErrorCode,
      message: message == null ? _value.message : message as String,
    );
  }
}

class CouponCodeExpiredErrorMockData {
  CouponCodeExpiredErrorMockData._();

  static CouponCodeExpiredError single({int seed = 0, int depth = 0}) {
    return CouponCodeExpiredError.fromTrusted(
      couponCode: 'couponcode-${seed}',
      errorCode: ErrorCode.values[seed % ErrorCode.values.length],
      message: 'message-${seed}',
    );
  }

  static CouponCodeExpiredError? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CouponCodeExpiredError> list({int count = 10}) {
    return List<CouponCodeExpiredError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class CouponCodeExpiredErrorWireFixtures {
  CouponCodeExpiredErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CouponCodeExpiredErrorMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('couponCode'));
    maps.add(Map<String, Object?>.of(base)..['couponCode'] = 12345);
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

/// Typed lenses over [CouponCodeExpiredError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CouponCodeExpiredError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CouponCodeExpiredErrorLenses {
  const CouponCodeExpiredErrorLenses();

  ZorphyLens<CouponCodeExpiredError, String> get couponCode =>
      const ZorphyLens<CouponCodeExpiredError, String>(
        path: CouponCodeExpiredError.couponCodePointer,
        get: _getCouponCode,
        set: _setCouponCode,
      );

  static String _getCouponCode(CouponCodeExpiredError root) => root.couponCode;

  static CouponCodeExpiredError _setCouponCode(
    CouponCodeExpiredError root,
    String value,
  ) => root.copyWith(couponCode: value);

  ZorphyLens<CouponCodeExpiredError, ErrorCode> get errorCode =>
      const ZorphyLens<CouponCodeExpiredError, ErrorCode>(
        path: CouponCodeExpiredError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static ErrorCode _getErrorCode(CouponCodeExpiredError root) => root.errorCode;

  static CouponCodeExpiredError _setErrorCode(
    CouponCodeExpiredError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  ZorphyLens<CouponCodeExpiredError, String> get message =>
      const ZorphyLens<CouponCodeExpiredError, String>(
        path: CouponCodeExpiredError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static String _getMessage(CouponCodeExpiredError root) => root.message;

  static CouponCodeExpiredError _setMessage(
    CouponCodeExpiredError root,
    String value,
  ) => root.copyWith(message: value);
}

/// Typed field descriptors over [CouponCodeExpiredError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CouponCodeExpiredErrorFields.all`.
abstract final class CouponCodeExpiredErrorFields {
  static const ZorphyField<CouponCodeExpiredError, String> couponCode =
      ZorphyField<CouponCodeExpiredError, String>(
        name: 'couponCode',
        jsonKey: 'couponCode',
        pointer: CouponCodeExpiredError.couponCodePointer,
        get: _getCouponCode,
        set: _setCouponCode,
      );

  static const ZorphyField<CouponCodeExpiredError, ErrorCode> errorCode =
      ZorphyField<CouponCodeExpiredError, ErrorCode>(
        name: 'errorCode',
        jsonKey: 'errorCode',
        pointer: CouponCodeExpiredError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static const ZorphyField<CouponCodeExpiredError, String> message =
      ZorphyField<CouponCodeExpiredError, String>(
        name: 'message',
        jsonKey: 'message',
        pointer: CouponCodeExpiredError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static final List<ZorphyField<CouponCodeExpiredError, Object?>> all =
      List.unmodifiable([
        couponCode.asObject,
        errorCode.asObject,
        message.asObject,
      ]);

  static String _getCouponCode(CouponCodeExpiredError root) => root.couponCode;

  static CouponCodeExpiredError _setCouponCode(
    CouponCodeExpiredError root,
    String value,
  ) => root.copyWith(couponCode: value);

  static ErrorCode _getErrorCode(CouponCodeExpiredError root) => root.errorCode;

  static CouponCodeExpiredError _setErrorCode(
    CouponCodeExpiredError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  static String _getMessage(CouponCodeExpiredError root) => root.message;

  static CouponCodeExpiredError _setMessage(
    CouponCodeExpiredError root,
    String value,
  ) => root.copyWith(message: value);
}

/// The reflection-free value descriptor for [CouponCodeExpiredError] (arrrrny/zorphy#1167).
final class _CouponCodeExpiredErrorDescriptor
    implements ZorphyValueDescriptor<CouponCodeExpiredError> {
  const _CouponCodeExpiredErrorDescriptor._();

  static final List<ZorphyDescriptorField<CouponCodeExpiredError, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<CouponCodeExpiredError, Object?>(
      'couponCode',
      (entity) => entity.couponCode,
      (entity, value) => entity.copyWith(couponCode: value as String),
    )),
    (ZorphyDescriptorField<CouponCodeExpiredError, Object?>(
      'errorCode',
      (entity) => entity.errorCode,
      (entity, value) => entity.copyWith(errorCode: value as ErrorCode),
    )),
    (ZorphyDescriptorField<CouponCodeExpiredError, Object?>(
      'message',
      (entity) => entity.message,
      (entity, value) => entity.copyWith(message: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    CouponCodeExpiredError.couponCodePointer,
    CouponCodeExpiredError.errorCodePointer,
    CouponCodeExpiredError.messagePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    CouponCodeExpiredError.couponCodePointer,
    CouponCodeExpiredError.errorCodePointer,
    CouponCodeExpiredError.messagePointer,
  ];

  String get typeName {
    return 'CouponCodeExpiredError';
  }

  List<ZorphyDescriptorField<CouponCodeExpiredError, Object?>> get fields {
    return [
      ZorphyDescriptorField<CouponCodeExpiredError, Object?>(
        'couponCode',
        (entity) => entity.couponCode,
        (entity, value) => entity.copyWith(couponCode: value as String),
      ),
      ZorphyDescriptorField<CouponCodeExpiredError, Object?>(
        'errorCode',
        (entity) => entity.errorCode,
        (entity, value) => entity.copyWith(errorCode: value as ErrorCode),
      ),
      ZorphyDescriptorField<CouponCodeExpiredError, Object?>(
        'message',
        (entity) => entity.message,
        (entity, value) => entity.copyWith(message: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(CouponCodeExpiredError entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CouponCodeExpiredError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CouponCodeExpiredError.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<CouponCodeExpiredError, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<CouponCodeExpiredError, Object?>?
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
