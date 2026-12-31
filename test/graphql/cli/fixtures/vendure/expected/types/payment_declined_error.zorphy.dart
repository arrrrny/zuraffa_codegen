// dart format width=80
part of 'payment_declined_error.dart';

// ignore_for_file: type=lint
final class PaymentDeclinedError
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const PaymentDeclinedError.fromTrusted({
    required this.errorCode,
    required this.message,
    required this.paymentErrorMessage,
  });

  final ErrorCode errorCode;

  final String message;

  final String paymentErrorMessage;

  static const PaymentDeclinedErrorLenses lenses = PaymentDeclinedErrorLenses();

  static const ZorphyValueDescriptor<PaymentDeclinedError> descriptor =
      _PaymentDeclinedErrorDescriptor._();

  static const String errorCodePointer = '/errorCode';

  static const String messagePointer = '/message';

  static const String paymentErrorMessagePointer = '/paymentErrorMessage';

  PaymentDeclinedErrorCopyWith get copyWith =>
      _PaymentDeclinedErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PaymentDeclinedError &&
        this.errorCode == other.errorCode &&
        this.message == other.message &&
        this.paymentErrorMessage == other.paymentErrorMessage;
  }

  @override
  int get hashCode => Object.hashAll([errorCode, message, paymentErrorMessage]);

  @override
  String toString() =>
      'PaymentDeclinedError(errorCode: ${errorCode}, message: ${message}, paymentErrorMessage: ${paymentErrorMessage})';

  static ZorphyBoundaryResult<PaymentDeclinedError> fromWire(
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
      return BoundaryErr<PaymentDeclinedError>(
        targetType: 'PaymentDeclinedError',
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
      return BoundaryErr<PaymentDeclinedError>(
        targetType: 'PaymentDeclinedError',
        violations: violations,
      );
    }
    return BoundaryOk<PaymentDeclinedError>(
      PaymentDeclinedError.fromTrusted(
        errorCode: _errorCode!,
        message: _message!,
        paymentErrorMessage: _paymentErrorMessage!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding PaymentDeclinedError',
      );
    }
    final map = <String, Object?>{};
    map['errorCode'] = this.errorCode.name;
    map['message'] = this.message;
    map['paymentErrorMessage'] = this.paymentErrorMessage;
    return map;
  }

  static ZorphyBoundaryResult<PaymentDeclinedError> fromJson(
    Map<String, dynamic> json,
  ) {
    return PaymentDeclinedError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [PaymentDeclinedError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<PaymentDeclinedError, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      errorCodePointer => ZorphyLens<PaymentDeclinedError, Object?>(
        path: errorCodePointer,
        get: (root) => root.errorCode,
        set: (root, value) => root.copyWith(errorCode: value as ErrorCode),
      ),
      messagePointer => ZorphyLens<PaymentDeclinedError, Object?>(
        path: messagePointer,
        get: (root) => root.message,
        set: (root, value) => root.copyWith(message: value as String),
      ),
      paymentErrorMessagePointer => ZorphyLens<PaymentDeclinedError, Object?>(
        path: paymentErrorMessagePointer,
        get: (root) => root.paymentErrorMessage,
        set: (root, value) =>
            root.copyWith(paymentErrorMessage: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class PaymentDeclinedErrorCopyWith {
  PaymentDeclinedError call({
    ErrorCode? errorCode,
    String? message,
    String? paymentErrorMessage,
  });
}

final class _PaymentDeclinedErrorCopyWith
    implements PaymentDeclinedErrorCopyWith {
  const _PaymentDeclinedErrorCopyWith(this._value);

  final PaymentDeclinedError _value;

  @override
  PaymentDeclinedError call({
    Object? errorCode,
    Object? message,
    Object? paymentErrorMessage,
  }) {
    _value;
    return PaymentDeclinedError.fromTrusted(
      errorCode: errorCode == null ? _value.errorCode : errorCode as ErrorCode,
      message: message == null ? _value.message : message as String,
      paymentErrorMessage: paymentErrorMessage == null
          ? _value.paymentErrorMessage
          : paymentErrorMessage as String,
    );
  }
}

class PaymentDeclinedErrorMockData {
  PaymentDeclinedErrorMockData._();

  static PaymentDeclinedError single({int seed = 0, int depth = 0}) {
    return PaymentDeclinedError.fromTrusted(
      errorCode: ErrorCode.values[seed % ErrorCode.values.length],
      message: 'message-${seed}',
      paymentErrorMessage: 'paymenterrormessage-${seed}',
    );
  }

  static PaymentDeclinedError? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<PaymentDeclinedError> list({int count = 10}) {
    return List<PaymentDeclinedError>.generate(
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

/// Typed lenses over [PaymentDeclinedError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `PaymentDeclinedError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class PaymentDeclinedErrorLenses {
  const PaymentDeclinedErrorLenses();

  ZorphyLens<PaymentDeclinedError, ErrorCode> get errorCode =>
      const ZorphyLens<PaymentDeclinedError, ErrorCode>(
        path: PaymentDeclinedError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static ErrorCode _getErrorCode(PaymentDeclinedError root) => root.errorCode;

  static PaymentDeclinedError _setErrorCode(
    PaymentDeclinedError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  ZorphyLens<PaymentDeclinedError, String> get message =>
      const ZorphyLens<PaymentDeclinedError, String>(
        path: PaymentDeclinedError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static String _getMessage(PaymentDeclinedError root) => root.message;

  static PaymentDeclinedError _setMessage(
    PaymentDeclinedError root,
    String value,
  ) => root.copyWith(message: value);

  ZorphyLens<PaymentDeclinedError, String> get paymentErrorMessage =>
      const ZorphyLens<PaymentDeclinedError, String>(
        path: PaymentDeclinedError.paymentErrorMessagePointer,
        get: _getPaymentErrorMessage,
        set: _setPaymentErrorMessage,
      );

  static String _getPaymentErrorMessage(PaymentDeclinedError root) =>
      root.paymentErrorMessage;

  static PaymentDeclinedError _setPaymentErrorMessage(
    PaymentDeclinedError root,
    String value,
  ) => root.copyWith(paymentErrorMessage: value);
}

/// Typed field descriptors over [PaymentDeclinedError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `PaymentDeclinedErrorFields.all`.
abstract final class PaymentDeclinedErrorFields {
  static const ZorphyField<PaymentDeclinedError, ErrorCode> errorCode =
      ZorphyField<PaymentDeclinedError, ErrorCode>(
        name: 'errorCode',
        jsonKey: 'errorCode',
        pointer: PaymentDeclinedError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static const ZorphyField<PaymentDeclinedError, String> message =
      ZorphyField<PaymentDeclinedError, String>(
        name: 'message',
        jsonKey: 'message',
        pointer: PaymentDeclinedError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static const ZorphyField<PaymentDeclinedError, String> paymentErrorMessage =
      ZorphyField<PaymentDeclinedError, String>(
        name: 'paymentErrorMessage',
        jsonKey: 'paymentErrorMessage',
        pointer: PaymentDeclinedError.paymentErrorMessagePointer,
        get: _getPaymentErrorMessage,
        set: _setPaymentErrorMessage,
      );

  static final List<ZorphyField<PaymentDeclinedError, Object?>> all =
      List.unmodifiable([
        errorCode.asObject,
        message.asObject,
        paymentErrorMessage.asObject,
      ]);

  static ErrorCode _getErrorCode(PaymentDeclinedError root) => root.errorCode;

  static PaymentDeclinedError _setErrorCode(
    PaymentDeclinedError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  static String _getMessage(PaymentDeclinedError root) => root.message;

  static PaymentDeclinedError _setMessage(
    PaymentDeclinedError root,
    String value,
  ) => root.copyWith(message: value);

  static String _getPaymentErrorMessage(PaymentDeclinedError root) =>
      root.paymentErrorMessage;

  static PaymentDeclinedError _setPaymentErrorMessage(
    PaymentDeclinedError root,
    String value,
  ) => root.copyWith(paymentErrorMessage: value);
}

/// The reflection-free value descriptor for [PaymentDeclinedError] (arrrrny/zorphy#1167).
final class _PaymentDeclinedErrorDescriptor
    implements ZorphyValueDescriptor<PaymentDeclinedError> {
  const _PaymentDeclinedErrorDescriptor._();

  String get typeName {
    return 'PaymentDeclinedError';
  }

  List<Field<PaymentDeclinedError, Object?>> get fields {
    return [
      Field<PaymentDeclinedError, Object?>(
        'errorCode',
        (entity) => entity.errorCode,
        (entity, value) => entity.copyWith(errorCode: value as ErrorCode),
      ),
      Field<PaymentDeclinedError, Object?>(
        'message',
        (entity) => entity.message,
        (entity, value) => entity.copyWith(message: value as String),
      ),
      Field<PaymentDeclinedError, Object?>(
        'paymentErrorMessage',
        (entity) => entity.paymentErrorMessage,
        (entity, value) =>
            entity.copyWith(paymentErrorMessage: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(PaymentDeclinedError entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<PaymentDeclinedError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return PaymentDeclinedError.fromWire(raw, mode: mode);
  }

  Field<PaymentDeclinedError, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}
