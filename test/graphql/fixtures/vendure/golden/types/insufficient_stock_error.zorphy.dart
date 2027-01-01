// dart format width=80
part of 'insufficient_stock_error.dart';

// ignore_for_file: type=lint
final class InsufficientStockError
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const InsufficientStockError.fromTrusted({
    required this.errorCode,
    required this.message,
    required this.order,
    required this.quantityAvailable,
  });

  final ErrorCode errorCode;

  final String message;

  final Order order;

  final int quantityAvailable;

  static const InsufficientStockErrorLenses lenses =
      InsufficientStockErrorLenses();

  static const ZorphyValueDescriptor<InsufficientStockError> descriptor =
      _InsufficientStockErrorDescriptor._();

  static const String errorCodePointer = '/errorCode';

  static const String messagePointer = '/message';

  static const String orderPointer = '/order';

  static const String quantityAvailablePointer = '/quantityAvailable';

  InsufficientStockErrorCopyWith get copyWith =>
      _InsufficientStockErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is InsufficientStockError &&
        this.errorCode == other.errorCode &&
        this.message == other.message &&
        this.order == other.order &&
        this.quantityAvailable == other.quantityAvailable;
  }

  @override
  int get hashCode =>
      Object.hashAll([errorCode, message, order, quantityAvailable]);

  @override
  String toString() =>
      'InsufficientStockError(errorCode: ${errorCode}, message: ${message}, order: ${order}, quantityAvailable: ${quantityAvailable})';

  static ZorphyBoundaryResult<InsufficientStockError> fromWire(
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
      return BoundaryErr<InsufficientStockError>(
        targetType: 'InsufficientStockError',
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
          'order',
          'quantityAvailable',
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
    final Object? raw_order = rawMap['order'];
    Order? _order;
    final map_order = _boundaryObject(raw_order, orderPointer, violations);
    if (map_order != null) {
      Order.fromWire(
        map_order,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _order = value;
        },
        (error) =>
            violations.addAll(_boundaryPrefix(error.violations, orderPointer)),
      );
    }
    final Object? raw_quantityAvailable = rawMap['quantityAvailable'];
    final int? _quantityAvailable = _boundaryAs<int>(
      raw_quantityAvailable,
      quantityAvailablePointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<InsufficientStockError>(
        targetType: 'InsufficientStockError',
        violations: violations,
      );
    }
    return BoundaryOk<InsufficientStockError>(
      InsufficientStockError.fromTrusted(
        errorCode: _errorCode!,
        message: _message!,
        order: _order!,
        quantityAvailable: _quantityAvailable!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding InsufficientStockError',
      );
    }
    final map = <String, Object?>{};
    map['errorCode'] = this.errorCode.toWire();
    map['message'] = this.message;
    map['order'] = this.order.toWire(depth: depth + 1, maxDepth: maxDepth);
    map['quantityAvailable'] = this.quantityAvailable;
    return map;
  }

  static ZorphyBoundaryResult<InsufficientStockError> fromJson(
    Map<String, dynamic> json,
  ) {
    return InsufficientStockError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [InsufficientStockError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<InsufficientStockError, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      errorCodePointer => ZorphyLens<InsufficientStockError, Object?>(
        path: errorCodePointer,
        get: (root) => root.errorCode,
        set: (root, value) => root.copyWith(errorCode: value as ErrorCode),
      ),
      messagePointer => ZorphyLens<InsufficientStockError, Object?>(
        path: messagePointer,
        get: (root) => root.message,
        set: (root, value) => root.copyWith(message: value as String),
      ),
      orderPointer => ZorphyLens<InsufficientStockError, Object?>(
        path: orderPointer,
        get: (root) => root.order,
        set: (root, value) => root.copyWith(order: value as Order),
      ),
      quantityAvailablePointer => ZorphyLens<InsufficientStockError, Object?>(
        path: quantityAvailablePointer,
        get: (root) => root.quantityAvailable,
        set: (root, value) => root.copyWith(quantityAvailable: value as int),
      ),
      _ => null,
    };
  }
}

abstract interface class InsufficientStockErrorCopyWith {
  InsufficientStockError call({
    ErrorCode? errorCode,
    String? message,
    Order? order,
    int? quantityAvailable,
  });
}

final class _InsufficientStockErrorCopyWith
    implements InsufficientStockErrorCopyWith {
  const _InsufficientStockErrorCopyWith(this._value);

  final InsufficientStockError _value;

  @override
  InsufficientStockError call({
    Object? errorCode,
    Object? message,
    Object? order,
    Object? quantityAvailable,
  }) {
    _value;
    return InsufficientStockError.fromTrusted(
      errorCode: errorCode == null ? _value.errorCode : errorCode as ErrorCode,
      message: message == null ? _value.message : message as String,
      order: order == null ? _value.order : order as Order,
      quantityAvailable: quantityAvailable == null
          ? _value.quantityAvailable
          : quantityAvailable as int,
    );
  }
}

class InsufficientStockErrorMockData {
  InsufficientStockErrorMockData._();

  static InsufficientStockError single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'InsufficientStockErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return InsufficientStockError.fromTrusted(
      errorCode: ErrorCode.values[seed % ErrorCode.values.length],
      message: 'message-${seed}',
      order: OrderMockData.single(seed: seed, depth: depth + 1),
      quantityAvailable: seed % 97 + 702,
    );
  }

  static InsufficientStockError? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<InsufficientStockError> list({int count = 10}) {
    return List<InsufficientStockError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class InsufficientStockErrorWireFixtures {
  InsufficientStockErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return InsufficientStockErrorMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('errorCode'));
    maps.add(Map<String, Object?>.of(base)..remove('message'));
    maps.add(Map<String, Object?>.of(base)..['message'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('order'));
    maps.add(Map<String, Object?>.of(base)..remove('quantityAvailable'));
    maps.add(
      Map<String, Object?>.of(base)..['quantityAvailable'] = 'not-an-int',
    );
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

List<FieldViolation> _boundaryPrefix(
  List<FieldViolation> violations,
  String path,
) {
  return violations
      .map(
        (violation) => FieldViolation(
          path: path + violation.path,
          expected: violation.expected,
          actual: violation.actual,
          code: violation.code,
        ),
      )
      .toList();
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

Map<String, Object?>? _boundaryObject(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is Map<String, Object?>) {
    return value;
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'Map<String, Object?>',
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

/// Typed lenses over [InsufficientStockError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `InsufficientStockError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class InsufficientStockErrorLenses {
  const InsufficientStockErrorLenses();

  ZorphyLens<InsufficientStockError, ErrorCode> get errorCode =>
      const ZorphyLens<InsufficientStockError, ErrorCode>(
        path: InsufficientStockError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static ErrorCode _getErrorCode(InsufficientStockError root) => root.errorCode;

  static InsufficientStockError _setErrorCode(
    InsufficientStockError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  ZorphyLens<InsufficientStockError, String> get message =>
      const ZorphyLens<InsufficientStockError, String>(
        path: InsufficientStockError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static String _getMessage(InsufficientStockError root) => root.message;

  static InsufficientStockError _setMessage(
    InsufficientStockError root,
    String value,
  ) => root.copyWith(message: value);

  ZorphyLens<InsufficientStockError, Order> get order =>
      const ZorphyLens<InsufficientStockError, Order>(
        path: InsufficientStockError.orderPointer,
        get: _getOrder,
        set: _setOrder,
      );

  static Order _getOrder(InsufficientStockError root) => root.order;

  static InsufficientStockError _setOrder(
    InsufficientStockError root,
    Order value,
  ) => root.copyWith(order: value);

  ZorphyLens<InsufficientStockError, int> get quantityAvailable =>
      const ZorphyLens<InsufficientStockError, int>(
        path: InsufficientStockError.quantityAvailablePointer,
        get: _getQuantityAvailable,
        set: _setQuantityAvailable,
      );

  static int _getQuantityAvailable(InsufficientStockError root) =>
      root.quantityAvailable;

  static InsufficientStockError _setQuantityAvailable(
    InsufficientStockError root,
    int value,
  ) => root.copyWith(quantityAvailable: value);
}

/// Typed field descriptors over [InsufficientStockError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `InsufficientStockErrorFields.all`.
abstract final class InsufficientStockErrorFields {
  static const ZorphyField<InsufficientStockError, ErrorCode> errorCode =
      ZorphyField<InsufficientStockError, ErrorCode>(
        name: 'errorCode',
        jsonKey: 'errorCode',
        pointer: InsufficientStockError.errorCodePointer,
        get: _getErrorCode,
        set: _setErrorCode,
      );

  static const ZorphyField<InsufficientStockError, String> message =
      ZorphyField<InsufficientStockError, String>(
        name: 'message',
        jsonKey: 'message',
        pointer: InsufficientStockError.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static const ZorphyField<InsufficientStockError, Order> order =
      ZorphyField<InsufficientStockError, Order>(
        name: 'order',
        jsonKey: 'order',
        pointer: InsufficientStockError.orderPointer,
        get: _getOrder,
        set: _setOrder,
      );

  static const ZorphyField<InsufficientStockError, int> quantityAvailable =
      ZorphyField<InsufficientStockError, int>(
        name: 'quantityAvailable',
        jsonKey: 'quantityAvailable',
        pointer: InsufficientStockError.quantityAvailablePointer,
        get: _getQuantityAvailable,
        set: _setQuantityAvailable,
      );

  static final List<ZorphyField<InsufficientStockError, Object?>> all =
      List.unmodifiable([
        errorCode.asObject,
        message.asObject,
        order.asObject,
        quantityAvailable.asObject,
      ]);

  static ErrorCode _getErrorCode(InsufficientStockError root) => root.errorCode;

  static InsufficientStockError _setErrorCode(
    InsufficientStockError root,
    ErrorCode value,
  ) => root.copyWith(errorCode: value);

  static String _getMessage(InsufficientStockError root) => root.message;

  static InsufficientStockError _setMessage(
    InsufficientStockError root,
    String value,
  ) => root.copyWith(message: value);

  static Order _getOrder(InsufficientStockError root) => root.order;

  static InsufficientStockError _setOrder(
    InsufficientStockError root,
    Order value,
  ) => root.copyWith(order: value);

  static int _getQuantityAvailable(InsufficientStockError root) =>
      root.quantityAvailable;

  static InsufficientStockError _setQuantityAvailable(
    InsufficientStockError root,
    int value,
  ) => root.copyWith(quantityAvailable: value);
}

/// The reflection-free value descriptor for [InsufficientStockError] (arrrrny/zorphy#1167).
final class _InsufficientStockErrorDescriptor
    implements ZorphyValueDescriptor<InsufficientStockError> {
  const _InsufficientStockErrorDescriptor._();

  static final List<ZorphyDescriptorField<InsufficientStockError, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<InsufficientStockError, Object?>(
      'errorCode',
      (entity) => entity.errorCode,
      (entity, value) => entity.copyWith(errorCode: value as ErrorCode),
    )),
    (ZorphyDescriptorField<InsufficientStockError, Object?>(
      'message',
      (entity) => entity.message,
      (entity, value) => entity.copyWith(message: value as String),
    )),
    (ZorphyDescriptorField<InsufficientStockError, Object?>(
      'order',
      (entity) => entity.order,
      (entity, value) => entity.copyWith(order: value as Order),
    )),
    (ZorphyDescriptorField<InsufficientStockError, Object?>(
      'quantityAvailable',
      (entity) => entity.quantityAvailable,
      (entity, value) => entity.copyWith(quantityAvailable: value as int),
    )),
  ];

  static final List<String> _descriptorPointers = [
    InsufficientStockError.errorCodePointer,
    InsufficientStockError.messagePointer,
    InsufficientStockError.orderPointer,
    InsufficientStockError.quantityAvailablePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    InsufficientStockError.errorCodePointer,
    InsufficientStockError.messagePointer,
    InsufficientStockError.orderPointer,
    InsufficientStockError.quantityAvailablePointer,
  ];

  String get typeName {
    return 'InsufficientStockError';
  }

  List<ZorphyDescriptorField<InsufficientStockError, Object?>> get fields {
    return [
      ZorphyDescriptorField<InsufficientStockError, Object?>(
        'errorCode',
        (entity) => entity.errorCode,
        (entity, value) => entity.copyWith(errorCode: value as ErrorCode),
      ),
      ZorphyDescriptorField<InsufficientStockError, Object?>(
        'message',
        (entity) => entity.message,
        (entity, value) => entity.copyWith(message: value as String),
      ),
      ZorphyDescriptorField<InsufficientStockError, Object?>(
        'order',
        (entity) => entity.order,
        (entity, value) => entity.copyWith(order: value as Order),
      ),
      ZorphyDescriptorField<InsufficientStockError, Object?>(
        'quantityAvailable',
        (entity) => entity.quantityAvailable,
        (entity, value) => entity.copyWith(quantityAvailable: value as int),
      ),
    ];
  }

  Map<String, Object?> toWire(InsufficientStockError entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<InsufficientStockError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return InsufficientStockError.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<InsufficientStockError, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<InsufficientStockError, Object?>?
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
