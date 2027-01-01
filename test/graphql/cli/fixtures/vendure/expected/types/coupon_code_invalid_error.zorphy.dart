// dart format width=80
part of 'coupon_code_invalid_error.dart';

// ignore_for_file: type=lint
final class CouponCodeInvalidError
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const CouponCodeInvalidError.fromTrusted({
    required this.couponCode,
    required this.errorCode,
    required this.message,
  });

  final String couponCode;

  final ErrorCode errorCode;

  final String message;

  static const CouponCodeInvalidErrorLenses lenses =
      CouponCodeInvalidErrorLenses();

  static const ZorphyValueDescriptor<CouponCodeInvalidError> descriptor =
      _CouponCodeInvalidErrorDescriptor._();

  static const String couponCodePointer = '/couponCode';

  static const String errorCodePointer = '/errorCode';

  static const String messagePointer = '/message';

  CouponCodeInvalidErrorCopyWith get copyWith =>
      _CouponCodeInvalidErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CouponCodeInvalidError &&
        this.couponCode == other.couponCode &&
        this.errorCode == other.errorCode &&
        this.message == other.message;
  }

  @override
  int get hashCode => Object.hashAll([couponCode, errorCode, message]);

  @override
  String toString() =>
      'CouponCodeInvalidError(couponCode: ${couponCode}, errorCode: ${errorCode}, message: ${message})';

  static ZorphyBoundaryResult<CouponCodeInvalidError> fromWire(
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
      return BoundaryErr<CouponCodeInvalidError>(
        targetType: 'CouponCodeInvalidError',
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
    final ErrorCode? _errorCode = ZorphyPatchWire.enumByName<ErrorCode>(
      ErrorCode.values,
      raw_errorCode,
      errorCodePointer,
      violations,
    );
    final Object? raw_message = rawMap['message'];
    final String? _message = _boundaryAs<String>(
      raw_message,
      messagePointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<CouponCodeInvalidError>(
        targetType: 'CouponCodeInvalidError',
        violations: violations,
      );
    }
    return BoundaryOk<CouponCodeInvalidError>(
      CouponCodeInvalidError.fromTrusted(
        couponCode: _couponCode!,
        errorCode: _errorCode!,
        message: _message!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CouponCodeInvalidError',
      );
    }
    final map = <String, Object?>{};
    map['couponCode'] = this.couponCode;
    map['errorCode'] = this.errorCode.name;
    map['message'] = this.message;
    return map;
  }

  static ZorphyBoundaryResult<CouponCodeInvalidError> fromJson(
    Map<String, dynamic> json,
  ) {
    return CouponCodeInvalidError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CouponCodeInvalidError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CouponCodeInvalidError, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      couponCodePointer => ZorphyLens<CouponCodeInvalidError, Object?>(
        path: couponCodePointer,
        get: (root) => root.couponCode,
        set: (root, value) => root.copyWith(couponCode: value as String),
      ),
      errorCodePointer => ZorphyLens<CouponCodeInvalidError, Object?>(
        path: errorCodePointer,
        get: (root) => root.errorCode,
        set: (root, value) => root.copyWith(errorCode: value as ErrorCode),
      ),
      messagePointer => ZorphyLens<CouponCodeInvalidError, Object?>(
        path: messagePointer,
        get: (root) => root.message,
        set: (root, value) => root.copyWith(message: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class CouponCodeInvalidErrorCopyWith {
  CouponCodeInvalidError call({
    String? couponCode,
    ErrorCode? errorCode,
    String? message,
  });
}

final class _CouponCodeInvalidErrorCopyWith
    implements CouponCodeInvalidErrorCopyWith {
  const _CouponCodeInvalidErrorCopyWith(this._value);

  final CouponCodeInvalidError _value;

  @override
  CouponCodeInvalidError call({
    Object? couponCode,
    Object? errorCode,
    Object? message,
  }) {
    _value;
    return CouponCodeInvalidError.fromTrusted(
      couponCode: couponCode == null ? _value.couponCode : couponCode as String,
      errorCode: errorCode == null ? _value.errorCode : errorCode as ErrorCode,
      message: message == null ? _value.message : message as String,
    );
  }
}

class CouponCodeInvalidErrorMockData {
  CouponCodeInvalidErrorMockData._();

  static CouponCodeInvalidError single({int seed = 0, int depth = 0}) {
    return CouponCodeInvalidError.fromTrusted(
      couponCode: 'couponcode-${seed}',
      errorCode: ErrorCode.values[seed % ErrorCode.values.length],
      message: 'message-${seed}',
    );
  }

  static CouponCodeInvalidError? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CouponCodeInvalidError> list({int count = 10}) {
    return List<CouponCodeInvalidError>.generate(
      count,
      (index) => single(seed: index),
    );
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

/// Typed lenses over [CouponCodeInvalidError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CouponCodeInvalidError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CouponCodeInvalidErrorLenses {
  const CouponCodeInvalidErrorLenses();

  ZorphyLens<CouponCodeInvalidError, String> get couponCode =>
      const ZorphyLens<CouponCodeInvalidError, String>(
        path: CouponCodeInvalidError.couponCodePointer,
        get: _getCouponCode,
        set: _setCouponCode,
      );

  static String _getCouponCode(CouponCodeInvalidError root) => root.couponCode;

  static CouponCodeInvalidError _setCouponCode(
    CouponCodeInvalidError root,
    String value,
  ) => root.copyWith(couponCode: value);

  ZorphyLens<CouponCodeInvalidError, ErrorCode> get errorCode =>
      const ZorphyLens<CouponCodeInvalidError, ErrorCode>(
        path: CouponCodeInvalidError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static ErrorCode _getErrorCode(CouponCodeInvalidError root) => root.errorCode;

  static CouponCodeInvalidError _setErrorCode(
    CouponCodeInvalidError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  ZorphyLens<CouponCodeInvalidError, String> get message =>
      const ZorphyLens<CouponCodeInvalidError, String>(
        path: CouponCodeInvalidError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static String _getMessage(CouponCodeInvalidError root) => root.message;

  static CouponCodeInvalidError _setMessage(
    CouponCodeInvalidError root,
    String value,
  ) => root.copyWith(message: value);
}

/// Typed field descriptors over [CouponCodeInvalidError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CouponCodeInvalidErrorFields.all`.
abstract final class CouponCodeInvalidErrorFields {
  static const ZorphyField<CouponCodeInvalidError, String> couponCode =
      ZorphyField<CouponCodeInvalidError, String>(
        name: 'couponCode',
        jsonKey: 'couponCode',
        pointer: CouponCodeInvalidError.couponCodePointer,
        get: _getCouponCode,
        set: _setCouponCode,
      );

  static const ZorphyField<CouponCodeInvalidError, ErrorCode> errorCode =
      ZorphyField<CouponCodeInvalidError, ErrorCode>(
        name: 'errorCode',
        jsonKey: 'errorCode',
        pointer: CouponCodeInvalidError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static const ZorphyField<CouponCodeInvalidError, String> message =
      ZorphyField<CouponCodeInvalidError, String>(
        name: 'message',
        jsonKey: 'message',
        pointer: CouponCodeInvalidError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static final List<ZorphyField<CouponCodeInvalidError, Object?>> all =
      List.unmodifiable([
        couponCode.asObject,
        errorCode.asObject,
        message.asObject,
      ]);

  static String _getCouponCode(CouponCodeInvalidError root) => root.couponCode;

  static CouponCodeInvalidError _setCouponCode(
    CouponCodeInvalidError root,
    String value,
  ) => root.copyWith(couponCode: value);

  static ErrorCode _getErrorCode(CouponCodeInvalidError root) => root.errorCode;

  static CouponCodeInvalidError _setErrorCode(
    CouponCodeInvalidError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  static String _getMessage(CouponCodeInvalidError root) => root.message;

  static CouponCodeInvalidError _setMessage(
    CouponCodeInvalidError root,
    String value,
  ) => root.copyWith(message: value);
}

/// The reflection-free value descriptor for [CouponCodeInvalidError] (arrrrny/zorphy#1167).
final class _CouponCodeInvalidErrorDescriptor
    implements ZorphyValueDescriptor<CouponCodeInvalidError> {
  const _CouponCodeInvalidErrorDescriptor._();

  String get typeName {
    return 'CouponCodeInvalidError';
  }

  List<Field<CouponCodeInvalidError, Object?>> get fields {
    return [
      Field<CouponCodeInvalidError, Object?>(
        'couponCode',
        (entity) => entity.couponCode,
        (entity, value) => entity.copyWith(couponCode: value as String),
      ),
      Field<CouponCodeInvalidError, Object?>(
        'errorCode',
        (entity) => entity.errorCode,
        (entity, value) => entity.copyWith(errorCode: value as ErrorCode),
      ),
      Field<CouponCodeInvalidError, Object?>(
        'message',
        (entity) => entity.message,
        (entity, value) => entity.copyWith(message: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(CouponCodeInvalidError entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CouponCodeInvalidError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CouponCodeInvalidError.fromWire(raw, mode: mode);
  }

  Field<CouponCodeInvalidError, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}
