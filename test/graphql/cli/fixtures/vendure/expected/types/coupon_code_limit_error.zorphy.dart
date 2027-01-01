// dart format width=80
part of 'coupon_code_limit_error.dart';

// ignore_for_file: type=lint
final class CouponCodeLimitError
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const CouponCodeLimitError.fromTrusted({
    required this.couponCode,
    required this.errorCode,
    required this.limit,
    required this.message,
  });

  final String couponCode;

  final ErrorCode errorCode;

  final int limit;

  final String message;

  static const CouponCodeLimitErrorLenses lenses = CouponCodeLimitErrorLenses();

  static const ZorphyValueDescriptor<CouponCodeLimitError> descriptor =
      _CouponCodeLimitErrorDescriptor._();

  static const String couponCodePointer = '/couponCode';

  static const String errorCodePointer = '/errorCode';

  static const String limitPointer = '/limit';

  static const String messagePointer = '/message';

  CouponCodeLimitErrorCopyWith get copyWith =>
      _CouponCodeLimitErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CouponCodeLimitError &&
        this.couponCode == other.couponCode &&
        this.errorCode == other.errorCode &&
        this.limit == other.limit &&
        this.message == other.message;
  }

  @override
  int get hashCode => Object.hashAll([couponCode, errorCode, limit, message]);

  @override
  String toString() =>
      'CouponCodeLimitError(couponCode: ${couponCode}, errorCode: ${errorCode}, limit: ${limit}, message: ${message})';

  static ZorphyBoundaryResult<CouponCodeLimitError> fromWire(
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
      return BoundaryErr<CouponCodeLimitError>(
        targetType: 'CouponCodeLimitError',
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
          'couponCode',
          'errorCode',
          'limit',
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
    final Object? raw_limit = rawMap['limit'];
    final int? _limit = _boundaryAs<int>(raw_limit, limitPointer, violations);
    final Object? raw_message = rawMap['message'];
    final String? _message = _boundaryAs<String>(
      raw_message,
      messagePointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<CouponCodeLimitError>(
        targetType: 'CouponCodeLimitError',
        violations: violations,
      );
    }
    return BoundaryOk<CouponCodeLimitError>(
      CouponCodeLimitError.fromTrusted(
        couponCode: _couponCode!,
        errorCode: _errorCode!,
        limit: _limit!,
        message: _message!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CouponCodeLimitError',
      );
    }
    final map = <String, Object?>{};
    map['couponCode'] = this.couponCode;
    map['errorCode'] = this.errorCode.name;
    map['limit'] = this.limit;
    map['message'] = this.message;
    return map;
  }

  static ZorphyBoundaryResult<CouponCodeLimitError> fromJson(
    Map<String, dynamic> json,
  ) {
    return CouponCodeLimitError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CouponCodeLimitError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CouponCodeLimitError, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      couponCodePointer => ZorphyLens<CouponCodeLimitError, Object?>(
        path: couponCodePointer,
        get: (root) => root.couponCode,
        set: (root, value) => root.copyWith(couponCode: value as String),
      ),
      errorCodePointer => ZorphyLens<CouponCodeLimitError, Object?>(
        path: errorCodePointer,
        get: (root) => root.errorCode,
        set: (root, value) => root.copyWith(errorCode: value as ErrorCode),
      ),
      limitPointer => ZorphyLens<CouponCodeLimitError, Object?>(
        path: limitPointer,
        get: (root) => root.limit,
        set: (root, value) => root.copyWith(limit: value as int),
      ),
      messagePointer => ZorphyLens<CouponCodeLimitError, Object?>(
        path: messagePointer,
        get: (root) => root.message,
        set: (root, value) => root.copyWith(message: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class CouponCodeLimitErrorCopyWith {
  CouponCodeLimitError call({
    String? couponCode,
    ErrorCode? errorCode,
    int? limit,
    String? message,
  });
}

final class _CouponCodeLimitErrorCopyWith
    implements CouponCodeLimitErrorCopyWith {
  const _CouponCodeLimitErrorCopyWith(this._value);

  final CouponCodeLimitError _value;

  @override
  CouponCodeLimitError call({
    Object? couponCode,
    Object? errorCode,
    Object? limit,
    Object? message,
  }) {
    _value;
    return CouponCodeLimitError.fromTrusted(
      couponCode: couponCode == null ? _value.couponCode : couponCode as String,
      errorCode: errorCode == null ? _value.errorCode : errorCode as ErrorCode,
      limit: limit == null ? _value.limit : limit as int,
      message: message == null ? _value.message : message as String,
    );
  }
}

class CouponCodeLimitErrorMockData {
  CouponCodeLimitErrorMockData._();

  static CouponCodeLimitError single({int seed = 0, int depth = 0}) {
    return CouponCodeLimitError.fromTrusted(
      couponCode: 'couponcode-${seed}',
      errorCode: ErrorCode.values[seed % ErrorCode.values.length],
      limit: seed % 97 + 443,
      message: 'message-${seed}',
    );
  }

  static CouponCodeLimitError? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CouponCodeLimitError> list({int count = 10}) {
    return List<CouponCodeLimitError>.generate(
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

/// Typed lenses over [CouponCodeLimitError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CouponCodeLimitError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CouponCodeLimitErrorLenses {
  const CouponCodeLimitErrorLenses();

  ZorphyLens<CouponCodeLimitError, String> get couponCode =>
      const ZorphyLens<CouponCodeLimitError, String>(
        path: CouponCodeLimitError.couponCodePointer,
        get: _getCouponCode,
        set: _setCouponCode,
      );

  static String _getCouponCode(CouponCodeLimitError root) => root.couponCode;

  static CouponCodeLimitError _setCouponCode(
    CouponCodeLimitError root,
    String value,
  ) => root.copyWith(couponCode: value);

  ZorphyLens<CouponCodeLimitError, ErrorCode> get errorCode =>
      const ZorphyLens<CouponCodeLimitError, ErrorCode>(
        path: CouponCodeLimitError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static ErrorCode _getErrorCode(CouponCodeLimitError root) => root.errorCode;

  static CouponCodeLimitError _setErrorCode(
    CouponCodeLimitError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  ZorphyLens<CouponCodeLimitError, int> get limit =>
      const ZorphyLens<CouponCodeLimitError, int>(
        path: CouponCodeLimitError.limitPointer,
        get: _getLimit,
        set: _setLimit,
      );

  static int _getLimit(CouponCodeLimitError root) => root.limit;

  static CouponCodeLimitError _setLimit(CouponCodeLimitError root, int value) =>
      root.copyWith(limit: value);

  ZorphyLens<CouponCodeLimitError, String> get message =>
      const ZorphyLens<CouponCodeLimitError, String>(
        path: CouponCodeLimitError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static String _getMessage(CouponCodeLimitError root) => root.message;

  static CouponCodeLimitError _setMessage(
    CouponCodeLimitError root,
    String value,
  ) => root.copyWith(message: value);
}

/// Typed field descriptors over [CouponCodeLimitError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CouponCodeLimitErrorFields.all`.
abstract final class CouponCodeLimitErrorFields {
  static const ZorphyField<CouponCodeLimitError, String> couponCode =
      ZorphyField<CouponCodeLimitError, String>(
        name: 'couponCode',
        jsonKey: 'couponCode',
        pointer: CouponCodeLimitError.couponCodePointer,
        get: _getCouponCode,
        set: _setCouponCode,
      );

  static const ZorphyField<CouponCodeLimitError, ErrorCode> errorCode =
      ZorphyField<CouponCodeLimitError, ErrorCode>(
        name: 'errorCode',
        jsonKey: 'errorCode',
        pointer: CouponCodeLimitError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static const ZorphyField<CouponCodeLimitError, int> limit =
      ZorphyField<CouponCodeLimitError, int>(
        name: 'limit',
        jsonKey: 'limit',
        pointer: CouponCodeLimitError.limitPointer,
        get: _getLimit,
        set: _setLimit,
      );

  static const ZorphyField<CouponCodeLimitError, String> message =
      ZorphyField<CouponCodeLimitError, String>(
        name: 'message',
        jsonKey: 'message',
        pointer: CouponCodeLimitError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static final List<ZorphyField<CouponCodeLimitError, Object?>> all =
      List.unmodifiable([
        couponCode.asObject,
        errorCode.asObject,
        limit.asObject,
        message.asObject,
      ]);

  static String _getCouponCode(CouponCodeLimitError root) => root.couponCode;

  static CouponCodeLimitError _setCouponCode(
    CouponCodeLimitError root,
    String value,
  ) => root.copyWith(couponCode: value);

  static ErrorCode _getErrorCode(CouponCodeLimitError root) => root.errorCode;

  static CouponCodeLimitError _setErrorCode(
    CouponCodeLimitError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  static int _getLimit(CouponCodeLimitError root) => root.limit;

  static CouponCodeLimitError _setLimit(CouponCodeLimitError root, int value) =>
      root.copyWith(limit: value);

  static String _getMessage(CouponCodeLimitError root) => root.message;

  static CouponCodeLimitError _setMessage(
    CouponCodeLimitError root,
    String value,
  ) => root.copyWith(message: value);
}

/// The reflection-free value descriptor for [CouponCodeLimitError] (arrrrny/zorphy#1167).
final class _CouponCodeLimitErrorDescriptor
    implements ZorphyValueDescriptor<CouponCodeLimitError> {
  const _CouponCodeLimitErrorDescriptor._();

  String get typeName {
    return 'CouponCodeLimitError';
  }

  List<Field<CouponCodeLimitError, Object?>> get fields {
    return [
      Field<CouponCodeLimitError, Object?>(
        'couponCode',
        (entity) => entity.couponCode,
        (entity, value) => entity.copyWith(couponCode: value as String),
      ),
      Field<CouponCodeLimitError, Object?>(
        'errorCode',
        (entity) => entity.errorCode,
        (entity, value) => entity.copyWith(errorCode: value as ErrorCode),
      ),
      Field<CouponCodeLimitError, Object?>(
        'limit',
        (entity) => entity.limit,
        (entity, value) => entity.copyWith(limit: value as int),
      ),
      Field<CouponCodeLimitError, Object?>(
        'message',
        (entity) => entity.message,
        (entity, value) => entity.copyWith(message: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(CouponCodeLimitError entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CouponCodeLimitError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CouponCodeLimitError.fromWire(raw, mode: mode);
  }

  Field<CouponCodeLimitError, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}
