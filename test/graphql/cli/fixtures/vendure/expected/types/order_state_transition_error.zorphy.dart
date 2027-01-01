// dart format width=80
part of 'order_state_transition_error.dart';

// ignore_for_file: type=lint
final class OrderStateTransitionError
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const OrderStateTransitionError.fromTrusted({
    required this.errorCode,
    required this.fromState,
    required this.message,
    required this.toState,
    required this.transitionError,
  });

  final ErrorCode errorCode;

  final String fromState;

  final String message;

  final String toState;

  final String transitionError;

  static const OrderStateTransitionErrorLenses lenses =
      OrderStateTransitionErrorLenses();

  static const ZorphyValueDescriptor<OrderStateTransitionError> descriptor =
      _OrderStateTransitionErrorDescriptor._();

  static const String errorCodePointer = '/errorCode';

  static const String fromStatePointer = '/fromState';

  static const String messagePointer = '/message';

  static const String toStatePointer = '/toState';

  static const String transitionErrorPointer = '/transitionError';

  OrderStateTransitionErrorCopyWith get copyWith =>
      _OrderStateTransitionErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is OrderStateTransitionError &&
        this.errorCode == other.errorCode &&
        this.fromState == other.fromState &&
        this.message == other.message &&
        this.toState == other.toState &&
        this.transitionError == other.transitionError;
  }

  @override
  int get hashCode =>
      Object.hashAll([errorCode, fromState, message, toState, transitionError]);

  @override
  String toString() =>
      'OrderStateTransitionError(errorCode: ${errorCode}, fromState: ${fromState}, message: ${message}, toState: ${toState}, transitionError: ${transitionError})';

  static ZorphyBoundaryResult<OrderStateTransitionError> fromWire(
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
      return BoundaryErr<OrderStateTransitionError>(
        targetType: 'OrderStateTransitionError',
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
          'fromState',
          'message',
          'toState',
          'transitionError',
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
    final Object? raw_fromState = rawMap['fromState'];
    final String? _fromState = _boundaryAs<String>(
      raw_fromState,
      fromStatePointer,
      violations,
    );
    final Object? raw_message = rawMap['message'];
    final String? _message = _boundaryAs<String>(
      raw_message,
      messagePointer,
      violations,
    );
    final Object? raw_toState = rawMap['toState'];
    final String? _toState = _boundaryAs<String>(
      raw_toState,
      toStatePointer,
      violations,
    );
    final Object? raw_transitionError = rawMap['transitionError'];
    final String? _transitionError = _boundaryAs<String>(
      raw_transitionError,
      transitionErrorPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<OrderStateTransitionError>(
        targetType: 'OrderStateTransitionError',
        violations: violations,
      );
    }
    return BoundaryOk<OrderStateTransitionError>(
      OrderStateTransitionError.fromTrusted(
        errorCode: _errorCode!,
        fromState: _fromState!,
        message: _message!,
        toState: _toState!,
        transitionError: _transitionError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding OrderStateTransitionError',
      );
    }
    final map = <String, Object?>{};
    map['errorCode'] = this.errorCode.name;
    map['fromState'] = this.fromState;
    map['message'] = this.message;
    map['toState'] = this.toState;
    map['transitionError'] = this.transitionError;
    return map;
  }

  static ZorphyBoundaryResult<OrderStateTransitionError> fromJson(
    Map<String, dynamic> json,
  ) {
    return OrderStateTransitionError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [OrderStateTransitionError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<OrderStateTransitionError, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      errorCodePointer => ZorphyLens<OrderStateTransitionError, Object?>(
        path: errorCodePointer,
        get: (root) => root.errorCode,
        set: (root, value) => root.copyWith(errorCode: value as ErrorCode),
      ),
      fromStatePointer => ZorphyLens<OrderStateTransitionError, Object?>(
        path: fromStatePointer,
        get: (root) => root.fromState,
        set: (root, value) => root.copyWith(fromState: value as String),
      ),
      messagePointer => ZorphyLens<OrderStateTransitionError, Object?>(
        path: messagePointer,
        get: (root) => root.message,
        set: (root, value) => root.copyWith(message: value as String),
      ),
      toStatePointer => ZorphyLens<OrderStateTransitionError, Object?>(
        path: toStatePointer,
        get: (root) => root.toState,
        set: (root, value) => root.copyWith(toState: value as String),
      ),
      transitionErrorPointer => ZorphyLens<OrderStateTransitionError, Object?>(
        path: transitionErrorPointer,
        get: (root) => root.transitionError,
        set: (root, value) => root.copyWith(transitionError: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class OrderStateTransitionErrorCopyWith {
  OrderStateTransitionError call({
    ErrorCode? errorCode,
    String? fromState,
    String? message,
    String? toState,
    String? transitionError,
  });
}

final class _OrderStateTransitionErrorCopyWith
    implements OrderStateTransitionErrorCopyWith {
  const _OrderStateTransitionErrorCopyWith(this._value);

  final OrderStateTransitionError _value;

  @override
  OrderStateTransitionError call({
    Object? errorCode,
    Object? fromState,
    Object? message,
    Object? toState,
    Object? transitionError,
  }) {
    _value;
    return OrderStateTransitionError.fromTrusted(
      errorCode: errorCode == null ? _value.errorCode : errorCode as ErrorCode,
      fromState: fromState == null ? _value.fromState : fromState as String,
      message: message == null ? _value.message : message as String,
      toState: toState == null ? _value.toState : toState as String,
      transitionError: transitionError == null
          ? _value.transitionError
          : transitionError as String,
    );
  }
}

class OrderStateTransitionErrorMockData {
  OrderStateTransitionErrorMockData._();

  static OrderStateTransitionError single({int seed = 0, int depth = 0}) {
    return OrderStateTransitionError.fromTrusted(
      errorCode: ErrorCode.values[seed % ErrorCode.values.length],
      fromState: 'fromstate-${seed}',
      message: 'message-${seed}',
      toState: 'tostate-${seed}',
      transitionError: 'transitionerror-${seed}',
    );
  }

  static OrderStateTransitionError? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<OrderStateTransitionError> list({int count = 10}) {
    return List<OrderStateTransitionError>.generate(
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

/// Typed lenses over [OrderStateTransitionError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `OrderStateTransitionError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class OrderStateTransitionErrorLenses {
  const OrderStateTransitionErrorLenses();

  ZorphyLens<OrderStateTransitionError, ErrorCode> get errorCode =>
      const ZorphyLens<OrderStateTransitionError, ErrorCode>(
        path: OrderStateTransitionError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static ErrorCode _getErrorCode(OrderStateTransitionError root) =>
      root.errorCode;

  static OrderStateTransitionError _setErrorCode(
    OrderStateTransitionError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  ZorphyLens<OrderStateTransitionError, String> get fromState =>
      const ZorphyLens<OrderStateTransitionError, String>(
        path: OrderStateTransitionError.fromStatePointer,
        get: _getFromState,
        set: _setFromState,
      );

  static String _getFromState(OrderStateTransitionError root) => root.fromState;

  static OrderStateTransitionError _setFromState(
    OrderStateTransitionError root,
    String value,
  ) => root.copyWith(fromState: value);

  ZorphyLens<OrderStateTransitionError, String> get message =>
      const ZorphyLens<OrderStateTransitionError, String>(
        path: OrderStateTransitionError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static String _getMessage(OrderStateTransitionError root) => root.message;

  static OrderStateTransitionError _setMessage(
    OrderStateTransitionError root,
    String value,
  ) => root.copyWith(message: value);

  ZorphyLens<OrderStateTransitionError, String> get toState =>
      const ZorphyLens<OrderStateTransitionError, String>(
        path: OrderStateTransitionError.toStatePointer,
        get: _getToState,
        set: _setToState,
      );

  static String _getToState(OrderStateTransitionError root) => root.toState;

  static OrderStateTransitionError _setToState(
    OrderStateTransitionError root,
    String value,
  ) => root.copyWith(toState: value);

  ZorphyLens<OrderStateTransitionError, String> get transitionError =>
      const ZorphyLens<OrderStateTransitionError, String>(
        path: OrderStateTransitionError.transitionErrorPointer,
        get: _getTransitionError,
        set: _setTransitionError,
      );

  static String _getTransitionError(OrderStateTransitionError root) =>
      root.transitionError;

  static OrderStateTransitionError _setTransitionError(
    OrderStateTransitionError root,
    String value,
  ) => root.copyWith(transitionError: value);
}

/// Typed field descriptors over [OrderStateTransitionError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `OrderStateTransitionErrorFields.all`.
abstract final class OrderStateTransitionErrorFields {
  static const ZorphyField<OrderStateTransitionError, ErrorCode> errorCode =
      ZorphyField<OrderStateTransitionError, ErrorCode>(
        name: 'errorCode',
        jsonKey: 'errorCode',
        pointer: OrderStateTransitionError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static const ZorphyField<OrderStateTransitionError, String> fromState =
      ZorphyField<OrderStateTransitionError, String>(
        name: 'fromState',
        jsonKey: 'fromState',
        pointer: OrderStateTransitionError.fromStatePointer,
        get: _getFromState,
        set: _setFromState,
      );

  static const ZorphyField<OrderStateTransitionError, String> message =
      ZorphyField<OrderStateTransitionError, String>(
        name: 'message',
        jsonKey: 'message',
        pointer: OrderStateTransitionError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static const ZorphyField<OrderStateTransitionError, String> toState =
      ZorphyField<OrderStateTransitionError, String>(
        name: 'toState',
        jsonKey: 'toState',
        pointer: OrderStateTransitionError.toStatePointer,
        get: _getToState,
        set: _setToState,
      );

  static const ZorphyField<OrderStateTransitionError, String> transitionError =
      ZorphyField<OrderStateTransitionError, String>(
        name: 'transitionError',
        jsonKey: 'transitionError',
        pointer: OrderStateTransitionError.transitionErrorPointer,
        get: _getTransitionError,
        set: _setTransitionError,
      );

  static final List<ZorphyField<OrderStateTransitionError, Object?>> all =
      List.unmodifiable([
        errorCode.asObject,
        fromState.asObject,
        message.asObject,
        toState.asObject,
        transitionError.asObject,
      ]);

  static ErrorCode _getErrorCode(OrderStateTransitionError root) =>
      root.errorCode;

  static OrderStateTransitionError _setErrorCode(
    OrderStateTransitionError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  static String _getFromState(OrderStateTransitionError root) => root.fromState;

  static OrderStateTransitionError _setFromState(
    OrderStateTransitionError root,
    String value,
  ) => root.copyWith(fromState: value);

  static String _getMessage(OrderStateTransitionError root) => root.message;

  static OrderStateTransitionError _setMessage(
    OrderStateTransitionError root,
    String value,
  ) => root.copyWith(message: value);

  static String _getToState(OrderStateTransitionError root) => root.toState;

  static OrderStateTransitionError _setToState(
    OrderStateTransitionError root,
    String value,
  ) => root.copyWith(toState: value);

  static String _getTransitionError(OrderStateTransitionError root) =>
      root.transitionError;

  static OrderStateTransitionError _setTransitionError(
    OrderStateTransitionError root,
    String value,
  ) => root.copyWith(transitionError: value);
}

/// The reflection-free value descriptor for [OrderStateTransitionError] (arrrrny/zorphy#1167).
final class _OrderStateTransitionErrorDescriptor
    implements ZorphyValueDescriptor<OrderStateTransitionError> {
  const _OrderStateTransitionErrorDescriptor._();

  String get typeName {
    return 'OrderStateTransitionError';
  }

  List<Field<OrderStateTransitionError, Object?>> get fields {
    return [
      Field<OrderStateTransitionError, Object?>(
        'errorCode',
        (entity) => entity.errorCode,
        (entity, value) => entity.copyWith(errorCode: value as ErrorCode),
      ),
      Field<OrderStateTransitionError, Object?>(
        'fromState',
        (entity) => entity.fromState,
        (entity, value) => entity.copyWith(fromState: value as String),
      ),
      Field<OrderStateTransitionError, Object?>(
        'message',
        (entity) => entity.message,
        (entity, value) => entity.copyWith(message: value as String),
      ),
      Field<OrderStateTransitionError, Object?>(
        'toState',
        (entity) => entity.toState,
        (entity, value) => entity.copyWith(toState: value as String),
      ),
      Field<OrderStateTransitionError, Object?>(
        'transitionError',
        (entity) => entity.transitionError,
        (entity, value) => entity.copyWith(transitionError: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(OrderStateTransitionError entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<OrderStateTransitionError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return OrderStateTransitionError.fromWire(raw, mode: mode);
  }

  Field<OrderStateTransitionError, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}
