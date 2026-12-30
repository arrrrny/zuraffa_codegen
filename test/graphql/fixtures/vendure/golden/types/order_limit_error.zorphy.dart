// dart format width=80
part of 'order_limit_error.dart';

// ignore_for_file: type=lint
final class OrderLimitError
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const OrderLimitError.fromTrusted({
    required this.errorCode,
    required this.maxItems,
    required this.message,
  });

  final ErrorCode errorCode;

  final int maxItems;

  final String message;

  static const OrderLimitErrorLenses lenses = OrderLimitErrorLenses();

  static const ZorphyValueDescriptor<OrderLimitError> descriptor =
      _OrderLimitErrorDescriptor._();

  static const String errorCodePointer = '/errorCode';

  static const String maxItemsPointer = '/maxItems';

  static const String messagePointer = '/message';

  OrderLimitErrorCopyWith get copyWith => _OrderLimitErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is OrderLimitError &&
        this.errorCode == other.errorCode &&
        this.maxItems == other.maxItems &&
        this.message == other.message;
  }

  @override
  int get hashCode => Object.hashAll([errorCode, maxItems, message]);

  @override
  String toString() =>
      'OrderLimitError(errorCode: ${errorCode}, maxItems: ${maxItems}, message: ${message})';

  static ZorphyBoundaryResult<OrderLimitError> fromWire(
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
      return BoundaryErr<OrderLimitError>(
        targetType: 'OrderLimitError',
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
        if (!<String>{'errorCode', 'maxItems', 'message'}.contains(key)) {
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
    final Object? raw_maxItems = rawMap['maxItems'];
    final int? _maxItems = _boundaryAs<int>(
      raw_maxItems,
      maxItemsPointer,
      violations,
    );
    final Object? raw_message = rawMap['message'];
    final String? _message = _boundaryAs<String>(
      raw_message,
      messagePointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<OrderLimitError>(
        targetType: 'OrderLimitError',
        violations: violations,
      );
    }
    return BoundaryOk<OrderLimitError>(
      OrderLimitError.fromTrusted(
        errorCode: _errorCode!,
        maxItems: _maxItems!,
        message: _message!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding OrderLimitError',
      );
    }
    final map = <String, Object?>{};
    map['errorCode'] = this.errorCode.name;
    map['maxItems'] = this.maxItems;
    map['message'] = this.message;
    return map;
  }

  static ZorphyBoundaryResult<OrderLimitError> fromJson(
    Map<String, dynamic> json,
  ) {
    return OrderLimitError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [OrderLimitError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<OrderLimitError, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      errorCodePointer => ZorphyLens<OrderLimitError, Object?>(
        path: errorCodePointer,
        get: (root) => root.errorCode,
        set: (root, value) => root.copyWith(errorCode: value as ErrorCode),
      ),
      maxItemsPointer => ZorphyLens<OrderLimitError, Object?>(
        path: maxItemsPointer,
        get: (root) => root.maxItems,
        set: (root, value) => root.copyWith(maxItems: value as int),
      ),
      messagePointer => ZorphyLens<OrderLimitError, Object?>(
        path: messagePointer,
        get: (root) => root.message,
        set: (root, value) => root.copyWith(message: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class OrderLimitErrorCopyWith {
  OrderLimitError call({ErrorCode? errorCode, int? maxItems, String? message});
}

final class _OrderLimitErrorCopyWith implements OrderLimitErrorCopyWith {
  const _OrderLimitErrorCopyWith(this._value);

  final OrderLimitError _value;

  @override
  OrderLimitError call({Object? errorCode, Object? maxItems, Object? message}) {
    _value;
    return OrderLimitError.fromTrusted(
      errorCode: errorCode == null ? _value.errorCode : errorCode as ErrorCode,
      maxItems: maxItems == null ? _value.maxItems : maxItems as int,
      message: message == null ? _value.message : message as String,
    );
  }
}

class OrderLimitErrorMockData {
  OrderLimitErrorMockData._();

  static OrderLimitError single({int seed = 0, int depth = 0}) {
    return OrderLimitError.fromTrusted(
      errorCode: ErrorCode.values[seed % ErrorCode.values.length],
      maxItems: seed % 97 + 620,
      message: 'message-${seed}',
    );
  }

  static OrderLimitError? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<OrderLimitError> list({int count = 10}) {
    return List<OrderLimitError>.generate(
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

/// Typed lenses over [OrderLimitError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `OrderLimitError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class OrderLimitErrorLenses {
  const OrderLimitErrorLenses();

  ZorphyLens<OrderLimitError, ErrorCode> get errorCode =>
      const ZorphyLens<OrderLimitError, ErrorCode>(
        path: OrderLimitError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static ErrorCode _getErrorCode(OrderLimitError root) => root.errorCode;

  static OrderLimitError _setErrorCode(OrderLimitError root, ErrorCode value) =>
      root.copyWith(errorCode: value);

  ZorphyLens<OrderLimitError, int> get maxItems =>
      const ZorphyLens<OrderLimitError, int>(
        path: OrderLimitError.maxItemsPointer,
        get: _getMaxItems,
        set: _setMaxItems,
      );

  static int _getMaxItems(OrderLimitError root) => root.maxItems;

  static OrderLimitError _setMaxItems(OrderLimitError root, int value) =>
      root.copyWith(maxItems: value);

  ZorphyLens<OrderLimitError, String> get message =>
      const ZorphyLens<OrderLimitError, String>(
        path: OrderLimitError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static String _getMessage(OrderLimitError root) => root.message;

  static OrderLimitError _setMessage(OrderLimitError root, String value) =>
      root.copyWith(message: value);
}

/// Typed field descriptors over [OrderLimitError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `OrderLimitErrorFields.all`.
abstract final class OrderLimitErrorFields {
  static const ZorphyField<OrderLimitError, ErrorCode> errorCode =
      ZorphyField<OrderLimitError, ErrorCode>(
        name: 'errorCode',
        jsonKey: 'errorCode',
        pointer: OrderLimitError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static const ZorphyField<OrderLimitError, int> maxItems =
      ZorphyField<OrderLimitError, int>(
        name: 'maxItems',
        jsonKey: 'maxItems',
        pointer: OrderLimitError.maxItemsPointer,
        get: _getMaxItems,
        set: _setMaxItems,
      );

  static const ZorphyField<OrderLimitError, String> message =
      ZorphyField<OrderLimitError, String>(
        name: 'message',
        jsonKey: 'message',
        pointer: OrderLimitError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static final List<ZorphyField<OrderLimitError, Object?>> all =
      List.unmodifiable([
        errorCode.asObject,
        maxItems.asObject,
        message.asObject,
      ]);

  static ErrorCode _getErrorCode(OrderLimitError root) => root.errorCode;

  static OrderLimitError _setErrorCode(OrderLimitError root, ErrorCode value) =>
      root.copyWith(errorCode: value);

  static int _getMaxItems(OrderLimitError root) => root.maxItems;

  static OrderLimitError _setMaxItems(OrderLimitError root, int value) =>
      root.copyWith(maxItems: value);

  static String _getMessage(OrderLimitError root) => root.message;

  static OrderLimitError _setMessage(OrderLimitError root, String value) =>
      root.copyWith(message: value);
}

/// The reflection-free value descriptor for [OrderLimitError] (arrrrny/zorphy#1167).
final class _OrderLimitErrorDescriptor
    implements ZorphyValueDescriptor<OrderLimitError> {
  const _OrderLimitErrorDescriptor._();

  String get typeName {
    return 'OrderLimitError';
  }

  List<Field<OrderLimitError, Object?>> get fields {
    return [
      Field<OrderLimitError, Object?>(
        'errorCode',
        (entity) => entity.errorCode,
        (entity, value) => entity.copyWith(errorCode: value as ErrorCode),
      ),
      Field<OrderLimitError, Object?>(
        'maxItems',
        (entity) => entity.maxItems,
        (entity, value) => entity.copyWith(maxItems: value as int),
      ),
      Field<OrderLimitError, Object?>(
        'message',
        (entity) => entity.message,
        (entity, value) => entity.copyWith(message: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(OrderLimitError entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<OrderLimitError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return OrderLimitError.fromWire(raw, mode: mode);
  }

  Field<OrderLimitError, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}
