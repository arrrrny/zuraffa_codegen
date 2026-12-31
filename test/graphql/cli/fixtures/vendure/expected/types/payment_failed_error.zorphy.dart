// dart format width=80
part of 'payment_failed_error.dart';

// ignore_for_file: type=lint
final class PaymentFailedError
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const PaymentFailedError.fromTrusted({
    required this.errorCode,
    required this.message,
    required this.paymentErrorMessage,
  });

  final ErrorCode errorCode;

  final String message;

  final String paymentErrorMessage;

  static const PaymentFailedErrorLenses lenses = PaymentFailedErrorLenses();

  static const ZorphyValueDescriptor<PaymentFailedError> descriptor =
      _PaymentFailedErrorDescriptor._();

  static const String errorCodePointer = '/errorCode';

  static const String messagePointer = '/message';

  static const String paymentErrorMessagePointer = '/paymentErrorMessage';

  PaymentFailedErrorCopyWith get copyWith => _PaymentFailedErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PaymentFailedError &&
        this.errorCode == other.errorCode &&
        this.message == other.message &&
        this.paymentErrorMessage == other.paymentErrorMessage;
  }

  @override
  int get hashCode => Object.hashAll([errorCode, message, paymentErrorMessage]);

  @override
  String toString() =>
      'PaymentFailedError(errorCode: ${errorCode}, message: ${message}, paymentErrorMessage: ${paymentErrorMessage})';

  static ZorphyBoundaryResult<PaymentFailedError> fromWire(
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
      return BoundaryErr<PaymentFailedError>(
        targetType: 'PaymentFailedError',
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
          'errorCode',
          'message',
          'paymentErrorMessage',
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
    final Object? raw_paymentErrorMessage = rawMap['paymentErrorMessage'];
    final String? _paymentErrorMessage = _boundaryAs<String>(
      raw_paymentErrorMessage,
      paymentErrorMessagePointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<PaymentFailedError>(
        targetType: 'PaymentFailedError',
        violations: violations,
      );
    }
    return BoundaryOk<PaymentFailedError>(
      PaymentFailedError.fromTrusted(
        errorCode: _errorCode!,
        message: _message!,
        paymentErrorMessage: _paymentErrorMessage!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding PaymentFailedError',
      );
    }
    final map = <String, Object?>{};
    map['errorCode'] = this.errorCode.name;
    map['message'] = this.message;
    map['paymentErrorMessage'] = this.paymentErrorMessage;
    return map;
  }

  static ZorphyBoundaryResult<PaymentFailedError> fromJson(
    Map<String, dynamic> json,
  ) {
    return PaymentFailedError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [PaymentFailedError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<PaymentFailedError, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      errorCodePointer => ZorphyLens<PaymentFailedError, Object?>(
        path: errorCodePointer,
        get: (root) => root.errorCode,
        set: (root, value) => root.copyWith(errorCode: value as ErrorCode),
      ),
      messagePointer => ZorphyLens<PaymentFailedError, Object?>(
        path: messagePointer,
        get: (root) => root.message,
        set: (root, value) => root.copyWith(message: value as String),
      ),
      paymentErrorMessagePointer => ZorphyLens<PaymentFailedError, Object?>(
        path: paymentErrorMessagePointer,
        get: (root) => root.paymentErrorMessage,
        set: (root, value) =>
            root.copyWith(paymentErrorMessage: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class PaymentFailedErrorCopyWith {
  PaymentFailedError call({
    ErrorCode? errorCode,
    String? message,
    String? paymentErrorMessage,
  });
}

final class _PaymentFailedErrorCopyWith implements PaymentFailedErrorCopyWith {
  const _PaymentFailedErrorCopyWith(this._value);

  final PaymentFailedError _value;

  @override
  PaymentFailedError call({
    Object? errorCode,
    Object? message,
    Object? paymentErrorMessage,
  }) {
    _value;
    return PaymentFailedError.fromTrusted(
      errorCode: errorCode == null ? _value.errorCode : errorCode as ErrorCode,
      message: message == null ? _value.message : message as String,
      paymentErrorMessage: paymentErrorMessage == null
          ? _value.paymentErrorMessage
          : paymentErrorMessage as String,
    );
  }
}

class PaymentFailedErrorMockData {
  PaymentFailedErrorMockData._();

  static PaymentFailedError single({int seed = 0, int depth = 0}) {
    return PaymentFailedError.fromTrusted(
      errorCode: ErrorCode.values[seed % ErrorCode.values.length],
      message: 'message-${seed}',
      paymentErrorMessage: 'paymenterrormessage-${seed}',
    );
  }

  static PaymentFailedError? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<PaymentFailedError> list({int count = 10}) {
    return List<PaymentFailedError>.generate(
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

/// Typed lenses over [PaymentFailedError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `PaymentFailedError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class PaymentFailedErrorLenses {
  const PaymentFailedErrorLenses();

  ZorphyLens<PaymentFailedError, ErrorCode> get errorCode =>
      const ZorphyLens<PaymentFailedError, ErrorCode>(
        path: PaymentFailedError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static ErrorCode _getErrorCode(PaymentFailedError root) => root.errorCode;

  static PaymentFailedError _setErrorCode(
    PaymentFailedError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  ZorphyLens<PaymentFailedError, String> get message =>
      const ZorphyLens<PaymentFailedError, String>(
        path: PaymentFailedError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static String _getMessage(PaymentFailedError root) => root.message;

  static PaymentFailedError _setMessage(
    PaymentFailedError root,
    String value,
  ) => root.copyWith(message: value);

  ZorphyLens<PaymentFailedError, String> get paymentErrorMessage =>
      const ZorphyLens<PaymentFailedError, String>(
        path: PaymentFailedError.paymentErrorMessagePointer,
        get: _getPaymentErrorMessage,
        set: _setPaymentErrorMessage,
      );

  static String _getPaymentErrorMessage(PaymentFailedError root) =>
      root.paymentErrorMessage;

  static PaymentFailedError _setPaymentErrorMessage(
    PaymentFailedError root,
    String value,
  ) => root.copyWith(paymentErrorMessage: value);
}

/// Typed field descriptors over [PaymentFailedError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `PaymentFailedErrorFields.all`.
abstract final class PaymentFailedErrorFields {
  static const ZorphyField<PaymentFailedError, ErrorCode> errorCode =
      ZorphyField<PaymentFailedError, ErrorCode>(
        name: 'errorCode',
        jsonKey: 'errorCode',
        pointer: PaymentFailedError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static const ZorphyField<PaymentFailedError, String> message =
      ZorphyField<PaymentFailedError, String>(
        name: 'message',
        jsonKey: 'message',
        pointer: PaymentFailedError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static const ZorphyField<PaymentFailedError, String> paymentErrorMessage =
      ZorphyField<PaymentFailedError, String>(
        name: 'paymentErrorMessage',
        jsonKey: 'paymentErrorMessage',
        pointer: PaymentFailedError.paymentErrorMessagePointer,
        get: _getPaymentErrorMessage,
        set: _setPaymentErrorMessage,
      );

  static final List<ZorphyField<PaymentFailedError, Object?>> all =
      List.unmodifiable([
        errorCode.asObject,
        message.asObject,
        paymentErrorMessage.asObject,
      ]);

  static ErrorCode _getErrorCode(PaymentFailedError root) => root.errorCode;

  static PaymentFailedError _setErrorCode(
    PaymentFailedError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  static String _getMessage(PaymentFailedError root) => root.message;

  static PaymentFailedError _setMessage(
    PaymentFailedError root,
    String value,
  ) => root.copyWith(message: value);

  static String _getPaymentErrorMessage(PaymentFailedError root) =>
      root.paymentErrorMessage;

  static PaymentFailedError _setPaymentErrorMessage(
    PaymentFailedError root,
    String value,
  ) => root.copyWith(paymentErrorMessage: value);
}

/// The reflection-free value descriptor for [PaymentFailedError] (arrrrny/zorphy#1167).
final class _PaymentFailedErrorDescriptor
    implements ZorphyValueDescriptor<PaymentFailedError> {
  const _PaymentFailedErrorDescriptor._();

  String get typeName {
    return 'PaymentFailedError';
  }

  List<Field<PaymentFailedError, Object?>> get fields {
    return [
      Field<PaymentFailedError, Object?>(
        'errorCode',
        (entity) => entity.errorCode,
        (entity, value) => entity.copyWith(errorCode: value as ErrorCode),
      ),
      Field<PaymentFailedError, Object?>(
        'message',
        (entity) => entity.message,
        (entity, value) => entity.copyWith(message: value as String),
      ),
      Field<PaymentFailedError, Object?>(
        'paymentErrorMessage',
        (entity) => entity.paymentErrorMessage,
        (entity, value) =>
            entity.copyWith(paymentErrorMessage: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(PaymentFailedError entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<PaymentFailedError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return PaymentFailedError.fromWire(raw, mode: mode);
  }

  Field<PaymentFailedError, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}
