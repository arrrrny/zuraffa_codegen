// dart format width=80
part of 'transition_order_to_state_result.dart';

// ignore_for_file: type=lint
sealed class TransitionOrderToStateResult
    implements
        ZorphyUnionBase,
        ZorphyBoundedWireEncodable,
        TransitionOrderToStateResultGraphqlWire {
  const TransitionOrderToStateResult();

  static const ZorphyValueDescriptor<TransitionOrderToStateResult> descriptor =
      _TransitionOrderToStateResultDescriptor._();

  static const String orderPointer = '/order';

  static const String orderStateTransitionErrorPointer =
      '/orderStateTransitionError';

  static ZorphyBoundaryResult<TransitionOrderToStateResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final Object? tag = raw['kind'];
    if (tag is String) {
      switch (tag) {
        case 'transition_order_to_state_result_order':
          return TransitionOrderToStateResultOrder.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<TransitionOrderToStateResult>>(
            (value) => BoundaryOk<TransitionOrderToStateResult>(value),
            (error) => BoundaryErr<TransitionOrderToStateResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'transition_order_to_state_result_order_state_transition_error':
          return TransitionOrderToStateResultOrderStateTransitionError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<TransitionOrderToStateResult>>(
            (value) => BoundaryOk<TransitionOrderToStateResult>(value),
            (error) => BoundaryErr<TransitionOrderToStateResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
      }
    }
    return BoundaryErr<TransitionOrderToStateResult>(
      targetType: 'TransitionOrderToStateResult',
      violations: <FieldViolation>[
        FieldViolation(
          path: '/kind',
          expected: 'String (one of: transition_order_to_state_result_order, transition_order_to_state_result_order_state_transition_error)',
          actual: _boundaryDescribe(tag),
        ),
      ],
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64});
  static ZorphyBoundaryResult<TransitionOrderToStateResult> fromJson(
    Map<String, dynamic> json,
  ) {
    return TransitionOrderToStateResult.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [TransitionOrderToStateResult].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<TransitionOrderToStateResult, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      orderPointer => ZorphyLens<TransitionOrderToStateResult, Object?>(
        path: orderPointer,
        get: (root) => switch (root) {
          TransitionOrderToStateResultOrder _node => _node.order,
          _ => null,
        },
        set: (root, value) => switch (root) {
          TransitionOrderToStateResultOrder _node => _node.copyWith(
            order: value as Order,
          ),
          _ => root,
        },
      ),
      orderStateTransitionErrorPointer =>
        ZorphyLens<TransitionOrderToStateResult, Object?>(
          path: orderStateTransitionErrorPointer,
          get: (root) => switch (root) {
            TransitionOrderToStateResultOrderStateTransitionError _node =>
              _node.orderStateTransitionError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            TransitionOrderToStateResultOrderStateTransitionError _node =>
              _node.copyWith(
                orderStateTransitionError: value as OrderStateTransitionError,
              ),
            _ => root,
          },
        ),
      _ => null,
    };
  }
}

final class TransitionOrderToStateResultOrder
    extends TransitionOrderToStateResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const TransitionOrderToStateResultOrder.fromTrusted({required this.order});

  final Order order;

  static const TransitionOrderToStateResultOrderLenses lenses =
      TransitionOrderToStateResultOrderLenses();

  static const ZorphyValueDescriptor<TransitionOrderToStateResultOrder>
  descriptor = _TransitionOrderToStateResultOrderDescriptor._();

  static const String orderPointer = '/order';

  TransitionOrderToStateResultOrderCopyWith get copyWith =>
      _TransitionOrderToStateResultOrderCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TransitionOrderToStateResultOrder &&
        this.order == other.order;
  }

  @override
  int get hashCode => Object.hashAll([order]);

  @override
  String toString() => 'TransitionOrderToStateResultOrder(order: ${order})';

  static ZorphyBoundaryResult<TransitionOrderToStateResultOrder> fromWire(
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
      return BoundaryErr<TransitionOrderToStateResultOrder>(
        targetType: 'TransitionOrderToStateResultOrder',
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
        if (!<String>{'order', 'kind'}.contains(key)) {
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
    if (violations.isNotEmpty) {
      return BoundaryErr<TransitionOrderToStateResultOrder>(
        targetType: 'TransitionOrderToStateResultOrder',
        violations: violations,
      );
    }
    return BoundaryOk<TransitionOrderToStateResultOrder>(
      TransitionOrderToStateResultOrder.fromTrusted(order: _order!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding TransitionOrderToStateResultOrder',
      );
    }
    final map = <String, Object?>{
      'kind': 'transition_order_to_state_result_order',
    };
    map['order'] = this.order.toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<TransitionOrderToStateResultOrder> fromJson(
    Map<String, dynamic> json,
  ) {
    return TransitionOrderToStateResultOrder.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [TransitionOrderToStateResultOrder].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<TransitionOrderToStateResultOrder, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      orderPointer => ZorphyLens<TransitionOrderToStateResultOrder, Object?>(
        path: orderPointer,
        get: (root) => root.order,
        set: (root, value) => root.copyWith(order: value as Order),
      ),
      _ => null,
    };
  }
}

abstract interface class TransitionOrderToStateResultOrderCopyWith {
  TransitionOrderToStateResultOrder call({Order? order});
}

final class _TransitionOrderToStateResultOrderCopyWith
    implements TransitionOrderToStateResultOrderCopyWith {
  const _TransitionOrderToStateResultOrderCopyWith(this._value);

  final TransitionOrderToStateResultOrder _value;

  @override
  TransitionOrderToStateResultOrder call({Object? order}) {
    _value;
    return TransitionOrderToStateResultOrder.fromTrusted(
      order: order == null ? _value.order : order as Order,
    );
  }
}

final class TransitionOrderToStateResultOrderStateTransitionError
    extends TransitionOrderToStateResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const TransitionOrderToStateResultOrderStateTransitionError.fromTrusted({
    required this.orderStateTransitionError,
  });

  final OrderStateTransitionError orderStateTransitionError;

  static const TransitionOrderToStateResultOrderStateTransitionErrorLenses
  lenses = TransitionOrderToStateResultOrderStateTransitionErrorLenses();

  static const ZorphyValueDescriptor<
    TransitionOrderToStateResultOrderStateTransitionError
  >
  descriptor =
      _TransitionOrderToStateResultOrderStateTransitionErrorDescriptor._();

  static const String orderStateTransitionErrorPointer =
      '/orderStateTransitionError';

  TransitionOrderToStateResultOrderStateTransitionErrorCopyWith get copyWith =>
      _TransitionOrderToStateResultOrderStateTransitionErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TransitionOrderToStateResultOrderStateTransitionError &&
        this.orderStateTransitionError == other.orderStateTransitionError;
  }

  @override
  int get hashCode => Object.hashAll([orderStateTransitionError]);

  @override
  String toString() =>
      'TransitionOrderToStateResultOrderStateTransitionError(orderStateTransitionError: ${orderStateTransitionError})';

  static ZorphyBoundaryResult<
    TransitionOrderToStateResultOrderStateTransitionError
  >
  fromWire(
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
      return BoundaryErr<TransitionOrderToStateResultOrderStateTransitionError>(
        targetType: 'TransitionOrderToStateResultOrderStateTransitionError',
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
        if (!<String>{'orderStateTransitionError', 'kind'}.contains(key)) {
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
    final Object? raw_orderStateTransitionError =
        rawMap['orderStateTransitionError'];
    OrderStateTransitionError? _orderStateTransitionError;
    final map_orderStateTransitionError = _boundaryObject(
      raw_orderStateTransitionError,
      orderStateTransitionErrorPointer,
      violations,
    );
    if (map_orderStateTransitionError != null) {
      OrderStateTransitionError.fromWire(
        map_orderStateTransitionError,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _orderStateTransitionError = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, orderStateTransitionErrorPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<TransitionOrderToStateResultOrderStateTransitionError>(
        targetType: 'TransitionOrderToStateResultOrderStateTransitionError',
        violations: violations,
      );
    }
    return BoundaryOk<TransitionOrderToStateResultOrderStateTransitionError>(
      TransitionOrderToStateResultOrderStateTransitionError.fromTrusted(
        orderStateTransitionError: _orderStateTransitionError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding TransitionOrderToStateResultOrderStateTransitionError',
      );
    }
    final map = <String, Object?>{
      'kind': 'transition_order_to_state_result_order_state_transition_error',
    };
    map['orderStateTransitionError'] = this.orderStateTransitionError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<
    TransitionOrderToStateResultOrderStateTransitionError
  >
  fromJson(Map<String, dynamic> json) {
    return TransitionOrderToStateResultOrderStateTransitionError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [TransitionOrderToStateResultOrderStateTransitionError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    TransitionOrderToStateResultOrderStateTransitionError,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      orderStateTransitionErrorPointer =>
        ZorphyLens<
          TransitionOrderToStateResultOrderStateTransitionError,
          Object?
        >(
          path: orderStateTransitionErrorPointer,
          get: (root) => root.orderStateTransitionError,
          set: (root, value) => root.copyWith(
            orderStateTransitionError: value as OrderStateTransitionError,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class TransitionOrderToStateResultOrderStateTransitionErrorCopyWith {
  TransitionOrderToStateResultOrderStateTransitionError call({
    OrderStateTransitionError? orderStateTransitionError,
  });
}

final class _TransitionOrderToStateResultOrderStateTransitionErrorCopyWith
    implements TransitionOrderToStateResultOrderStateTransitionErrorCopyWith {
  const _TransitionOrderToStateResultOrderStateTransitionErrorCopyWith(
    this._value,
  );

  final TransitionOrderToStateResultOrderStateTransitionError _value;

  @override
  TransitionOrderToStateResultOrderStateTransitionError call({
    Object? orderStateTransitionError,
  }) {
    _value;
    return TransitionOrderToStateResultOrderStateTransitionError.fromTrusted(
      orderStateTransitionError: orderStateTransitionError == null
          ? _value.orderStateTransitionError
          : orderStateTransitionError as OrderStateTransitionError,
    );
  }
}

class TransitionOrderToStateResultMockData {
  TransitionOrderToStateResultMockData._();

  static TransitionOrderToStateResult single({int seed = 0, int depth = 0}) {
    return switch (seed % 2) {
      0 => TransitionOrderToStateResultOrderMockData.single(
        seed: seed,
        depth: depth,
      ),
      1 => TransitionOrderToStateResultOrderStateTransitionErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      _ => throw StateError('seed outside the rotation'),
    };
  }

  static TransitionOrderToStateResult? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<TransitionOrderToStateResult> list({int count = 10}) {
    return List<TransitionOrderToStateResult>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class TransitionOrderToStateResultWireFixtures {
  TransitionOrderToStateResultWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return TransitionOrderToStateResultMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(
      Map<String, Object?>.of(base)..remove('kind'),
    ); // missing discriminator
    maps.add(
      Map<String, Object?>.of(base)..['kind'] = '__unknown_discriminator__',
    ); // unknown discriminator
    maps.add(Map<String, Object?>.of(base)..remove('order'));
    final base1 = validMap(seed: 1);
    maps.add(
      Map<String, Object?>.of(base1)..remove('orderStateTransitionError'),
    );
    return maps;
  }
}

class TransitionOrderToStateResultOrderMockData {
  TransitionOrderToStateResultOrderMockData._();

  static TransitionOrderToStateResultOrder single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'TransitionOrderToStateResultOrderMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return TransitionOrderToStateResultOrder.fromTrusted(
      order: OrderMockData.single(seed: seed, depth: depth + 1),
    );
  }

  static TransitionOrderToStateResultOrder? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<TransitionOrderToStateResultOrder> list({int count = 10}) {
    return List<TransitionOrderToStateResultOrder>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class TransitionOrderToStateResultOrderWireFixtures {
  TransitionOrderToStateResultOrderWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return TransitionOrderToStateResultOrderMockData.single(seed: seed)
        .toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('order'));
    return maps;
  }
}

class TransitionOrderToStateResultOrderStateTransitionErrorMockData {
  TransitionOrderToStateResultOrderStateTransitionErrorMockData._();

  static TransitionOrderToStateResultOrderStateTransitionError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'TransitionOrderToStateResultOrderStateTransitionErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return TransitionOrderToStateResultOrderStateTransitionError.fromTrusted(
      orderStateTransitionError: OrderStateTransitionErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static TransitionOrderToStateResultOrderStateTransitionError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<TransitionOrderToStateResultOrderStateTransitionError> list({
    int count = 10,
  }) {
    return List<TransitionOrderToStateResultOrderStateTransitionError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class TransitionOrderToStateResultOrderStateTransitionErrorWireFixtures {
  TransitionOrderToStateResultOrderStateTransitionErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return TransitionOrderToStateResultOrderStateTransitionErrorMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(
      Map<String, Object?>.of(base)..remove('orderStateTransitionError'),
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

/// Typed lenses over [TransitionOrderToStateResultOrder] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `TransitionOrderToStateResultOrder.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class TransitionOrderToStateResultOrderLenses {
  const TransitionOrderToStateResultOrderLenses();

  ZorphyLens<TransitionOrderToStateResultOrder, Order> get order =>
      const ZorphyLens<TransitionOrderToStateResultOrder, Order>(
        path: TransitionOrderToStateResultOrder.orderPointer,
        get: _getOrder,
        set: _setOrder,
      );

  static Order _getOrder(TransitionOrderToStateResultOrder root) => root.order;

  static TransitionOrderToStateResultOrder _setOrder(
    TransitionOrderToStateResultOrder root,
    Order value,
  ) => root.copyWith(order: value);
}

/// Typed lenses over [TransitionOrderToStateResultOrderStateTransitionError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `TransitionOrderToStateResultOrderStateTransitionError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class TransitionOrderToStateResultOrderStateTransitionErrorLenses {
  const TransitionOrderToStateResultOrderStateTransitionErrorLenses();

  ZorphyLens<
    TransitionOrderToStateResultOrderStateTransitionError,
    OrderStateTransitionError
  >
  get orderStateTransitionError =>
      const ZorphyLens<
        TransitionOrderToStateResultOrderStateTransitionError,
        OrderStateTransitionError
      >(
        path: TransitionOrderToStateResultOrderStateTransitionError
            .orderStateTransitionErrorPointer,
        get: _getOrderStateTransitionError,
        set: _setOrderStateTransitionError,
      );

  static OrderStateTransitionError _getOrderStateTransitionError(
    TransitionOrderToStateResultOrderStateTransitionError root,
  ) => root.orderStateTransitionError;

  static TransitionOrderToStateResultOrderStateTransitionError
  _setOrderStateTransitionError(
    TransitionOrderToStateResultOrderStateTransitionError root,
    OrderStateTransitionError value,
  ) => root.copyWith(orderStateTransitionError: value);
}

/// Typed field descriptors over [TransitionOrderToStateResultOrder] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `TransitionOrderToStateResultOrderFields.all`.
abstract final class TransitionOrderToStateResultOrderFields {
  static const ZorphyField<TransitionOrderToStateResultOrder, Order> order =
      ZorphyField<TransitionOrderToStateResultOrder, Order>(
        name: 'order',
        jsonKey: 'order',
        pointer: TransitionOrderToStateResultOrder.orderPointer,
        get: _getOrder,
        set: _setOrder,
      );

  static final List<ZorphyField<TransitionOrderToStateResultOrder, Object?>>
  all = List.unmodifiable([order.asObject]);

  static Order _getOrder(TransitionOrderToStateResultOrder root) => root.order;

  static TransitionOrderToStateResultOrder _setOrder(
    TransitionOrderToStateResultOrder root,
    Order value,
  ) => root.copyWith(order: value);
}

/// Typed field descriptors over [TransitionOrderToStateResultOrderStateTransitionError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `TransitionOrderToStateResultOrderStateTransitionErrorFields.all`.
abstract final class TransitionOrderToStateResultOrderStateTransitionErrorFields {
  static const ZorphyField<
    TransitionOrderToStateResultOrderStateTransitionError,
    OrderStateTransitionError
  >
  orderStateTransitionError =
      ZorphyField<
        TransitionOrderToStateResultOrderStateTransitionError,
        OrderStateTransitionError
      >(
        name: 'orderStateTransitionError',
        jsonKey: 'orderStateTransitionError',
        pointer: TransitionOrderToStateResultOrderStateTransitionError
            .orderStateTransitionErrorPointer,
        get: _getOrderStateTransitionError,
        set: _setOrderStateTransitionError,
      );

  static final List<
    ZorphyField<TransitionOrderToStateResultOrderStateTransitionError, Object?>
  >
  all = List.unmodifiable([orderStateTransitionError.asObject]);

  static OrderStateTransitionError _getOrderStateTransitionError(
    TransitionOrderToStateResultOrderStateTransitionError root,
  ) => root.orderStateTransitionError;

  static TransitionOrderToStateResultOrderStateTransitionError
  _setOrderStateTransitionError(
    TransitionOrderToStateResultOrderStateTransitionError root,
    OrderStateTransitionError value,
  ) => root.copyWith(orderStateTransitionError: value);
}

/// The reflection-free value descriptor for [TransitionOrderToStateResultOrder] (arrrrny/zorphy#1167).
final class _TransitionOrderToStateResultOrderDescriptor
    implements ZorphyValueDescriptor<TransitionOrderToStateResultOrder> {
  const _TransitionOrderToStateResultOrderDescriptor._();

  static final List<
    ZorphyDescriptorField<TransitionOrderToStateResultOrder, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<TransitionOrderToStateResultOrder, Object?>(
      'order',
      (entity) => entity.order,
      (entity, value) => entity.copyWith(order: value as Order),
    )),
  ];

  static final List<String> _descriptorPointers = [
    TransitionOrderToStateResultOrder.orderPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    TransitionOrderToStateResultOrder.orderPointer,
  ];

  String get typeName {
    return 'TransitionOrderToStateResultOrder';
  }

  List<ZorphyDescriptorField<TransitionOrderToStateResultOrder, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<TransitionOrderToStateResultOrder, Object?>(
        'order',
        (entity) => entity.order,
        (entity, value) => entity.copyWith(order: value as Order),
      ),
    ];
  }

  Map<String, Object?> toWire(TransitionOrderToStateResultOrder entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<TransitionOrderToStateResultOrder> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return TransitionOrderToStateResultOrder.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<TransitionOrderToStateResultOrder, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<TransitionOrderToStateResultOrder, Object?>?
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

/// The reflection-free value descriptor for [TransitionOrderToStateResultOrderStateTransitionError] (arrrrny/zorphy#1167).
final class _TransitionOrderToStateResultOrderStateTransitionErrorDescriptor
    implements
        ZorphyValueDescriptor<
          TransitionOrderToStateResultOrderStateTransitionError
        > {
  const _TransitionOrderToStateResultOrderStateTransitionErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<
      TransitionOrderToStateResultOrderStateTransitionError,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      TransitionOrderToStateResultOrderStateTransitionError,
      Object?
    >(
      'orderStateTransitionError',
      (entity) => entity.orderStateTransitionError,
      (entity, value) => entity.copyWith(
        orderStateTransitionError: value as OrderStateTransitionError,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    TransitionOrderToStateResultOrderStateTransitionError
        .orderStateTransitionErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    TransitionOrderToStateResultOrderStateTransitionError
        .orderStateTransitionErrorPointer,
  ];

  String get typeName {
    return 'TransitionOrderToStateResultOrderStateTransitionError';
  }

  List<
    ZorphyDescriptorField<
      TransitionOrderToStateResultOrderStateTransitionError,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        TransitionOrderToStateResultOrderStateTransitionError,
        Object?
      >(
        'orderStateTransitionError',
        (entity) => entity.orderStateTransitionError,
        (entity, value) => entity.copyWith(
          orderStateTransitionError: value as OrderStateTransitionError,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    TransitionOrderToStateResultOrderStateTransitionError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<TransitionOrderToStateResultOrderStateTransitionError>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return TransitionOrderToStateResultOrderStateTransitionError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    TransitionOrderToStateResultOrderStateTransitionError,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    TransitionOrderToStateResultOrderStateTransitionError,
    Object?
  >?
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

/// The reflection-free value descriptor for [TransitionOrderToStateResult] (arrrrny/zorphy#1167).
final class _TransitionOrderToStateResultDescriptor
    implements ZorphyValueDescriptor<TransitionOrderToStateResult> {
  const _TransitionOrderToStateResultDescriptor._();

  static final List<
    ZorphyDescriptorField<TransitionOrderToStateResult, Object?>
  >
  _descriptorAllFields = [];

  static final List<String> _descriptorPointers = [];

  static final List<String> _descriptorWirePointers = [];

  String get typeName {
    return 'TransitionOrderToStateResult';
  }

  List<ZorphyDescriptorField<TransitionOrderToStateResult, Object?>>
  get fields {
    return [];
  }

  Map<String, Object?> toWire(TransitionOrderToStateResult entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<TransitionOrderToStateResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return TransitionOrderToStateResult.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<TransitionOrderToStateResult, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<TransitionOrderToStateResult, Object?>?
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

extension TransitionOrderToStateResultWhenE on TransitionOrderToStateResult {
  T when<T>({
    required T Function(TransitionOrderToStateResultOrder)
    transitionOrderToStateResultOrder,
    required T Function(TransitionOrderToStateResultOrderStateTransitionError)
    transitionOrderToStateResultOrderStateTransitionError,
  }) {
    return switch (this) {
      TransitionOrderToStateResultOrder value =>
        transitionOrderToStateResultOrder(value),
      TransitionOrderToStateResultOrderStateTransitionError value =>
        transitionOrderToStateResultOrderStateTransitionError(value),
    };
  }

  T maybeWhen<T>({
    T Function(TransitionOrderToStateResultOrder)?
    transitionOrderToStateResultOrder,
    T Function(TransitionOrderToStateResultOrderStateTransitionError)?
    transitionOrderToStateResultOrderStateTransitionError,
    required T Function() orElse,
  }) {
    final self = this;
    if (self is TransitionOrderToStateResultOrder) {
      final callback = transitionOrderToStateResultOrder;
      return callback == null ? orElse() : callback(self);
    }
    if (self is TransitionOrderToStateResultOrderStateTransitionError) {
      final callback = transitionOrderToStateResultOrderStateTransitionError;
      return callback == null ? orElse() : callback(self);
    }
    return orElse();
  }
}

extension TransitionOrderToStateResultOrderMorphing
    on TransitionOrderToStateResultOrder {
  TransitionOrderToStateResultOrderStateTransitionError
  changeToTransitionOrderToStateResultOrderStateTransitionError({
    required OrderStateTransitionError orderStateTransitionError,
  }) {
    return TransitionOrderToStateResultOrderStateTransitionError.fromTrusted(
      orderStateTransitionError: orderStateTransitionError,
    );
  }
}

extension TransitionOrderToStateResultOrderStateTransitionErrorMorphing
    on TransitionOrderToStateResultOrderStateTransitionError {
  TransitionOrderToStateResultOrder changeToTransitionOrderToStateResultOrder({
    required Order order,
  }) {
    return TransitionOrderToStateResultOrder.fromTrusted(order: order);
  }
}

final class TransitionOrderToStateResultWireCodecs {
  TransitionOrderToStateResultWireCodecs._();

  static final ZorphyWireCodecTable<TransitionOrderToStateResult>
  table = ZorphyWireCodecTable<TransitionOrderToStateResult>(<
    ZorphyWireCodecEntry<TransitionOrderToStateResult>
  >[
    ZorphyWireCodecEntry<TransitionOrderToStateResult>(
      typeName: 'transition_order_to_state_result_order',
      matches: (Object? value) => value is TransitionOrderToStateResultOrder,
      encode: (TransitionOrderToStateResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          TransitionOrderToStateResultOrder.fromWire(wire).valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              TransitionOrderToStateResultOrder.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<TransitionOrderToStateResult>(
      typeName: 'transition_order_to_state_result_order_state_transition_error',
      matches: (Object? value) =>
          value is TransitionOrderToStateResultOrderStateTransitionError,
      encode: (TransitionOrderToStateResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          TransitionOrderToStateResultOrderStateTransitionError.fromWire(wire)
              .valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              TransitionOrderToStateResultOrderStateTransitionError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
  ]);
}
