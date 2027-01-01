// dart format width=80
part of 'remove_order_items_result.dart';

// ignore_for_file: type=lint
sealed class RemoveOrderItemsResult
    implements
        ZorphyUnionBase,
        ZorphyBoundedWireEncodable,
        RemoveOrderItemsResultGraphqlWire {
  const RemoveOrderItemsResult();

  static const ZorphyValueDescriptor<RemoveOrderItemsResult> descriptor =
      _RemoveOrderItemsResultDescriptor._();

  static const String orderPointer = '/order';

  static const String orderModificationErrorPointer = '/orderModificationError';

  static ZorphyBoundaryResult<RemoveOrderItemsResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final Object? tag = raw['kind'];
    if (tag is String) {
      switch (tag) {
        case 'remove_order_items_result_order':
          return RemoveOrderItemsResultOrder.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<RemoveOrderItemsResult>>(
            (value) => BoundaryOk<RemoveOrderItemsResult>(value),
            (error) => BoundaryErr<RemoveOrderItemsResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'remove_order_items_result_order_modification_error':
          return RemoveOrderItemsResultOrderModificationError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<RemoveOrderItemsResult>>(
            (value) => BoundaryOk<RemoveOrderItemsResult>(value),
            (error) => BoundaryErr<RemoveOrderItemsResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
      }
    }
    return BoundaryErr<RemoveOrderItemsResult>(
      targetType: 'RemoveOrderItemsResult',
      violations: <FieldViolation>[
        FieldViolation(
          path: '/kind',
          expected: 'String (one of: remove_order_items_result_order, remove_order_items_result_order_modification_error)',
          actual: _boundaryDescribe(tag),
        ),
      ],
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64});
  static ZorphyBoundaryResult<RemoveOrderItemsResult> fromJson(
    Map<String, dynamic> json,
  ) {
    return RemoveOrderItemsResult.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RemoveOrderItemsResult].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<RemoveOrderItemsResult, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      orderPointer => ZorphyLens<RemoveOrderItemsResult, Object?>(
        path: orderPointer,
        get: (root) => switch (root) {
          RemoveOrderItemsResultOrder _node => _node.order,
          _ => null,
        },
        set: (root, value) => switch (root) {
          RemoveOrderItemsResultOrder _node => _node.copyWith(
            order: value as Order,
          ),
          _ => root,
        },
      ),
      orderModificationErrorPointer =>
        ZorphyLens<RemoveOrderItemsResult, Object?>(
          path: orderModificationErrorPointer,
          get: (root) => switch (root) {
            RemoveOrderItemsResultOrderModificationError _node =>
              _node.orderModificationError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            RemoveOrderItemsResultOrderModificationError _node =>
              _node.copyWith(
                orderModificationError: value as OrderModificationError,
              ),
            _ => root,
          },
        ),
      _ => null,
    };
  }
}

final class RemoveOrderItemsResultOrder extends RemoveOrderItemsResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const RemoveOrderItemsResultOrder.fromTrusted({required this.order});

  final Order order;

  static const RemoveOrderItemsResultOrderLenses lenses =
      RemoveOrderItemsResultOrderLenses();

  static const ZorphyValueDescriptor<RemoveOrderItemsResultOrder> descriptor =
      _RemoveOrderItemsResultOrderDescriptor._();

  static const String orderPointer = '/order';

  RemoveOrderItemsResultOrderCopyWith get copyWith =>
      _RemoveOrderItemsResultOrderCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RemoveOrderItemsResultOrder && this.order == other.order;
  }

  @override
  int get hashCode => Object.hashAll([order]);

  @override
  String toString() => 'RemoveOrderItemsResultOrder(order: ${order})';

  static ZorphyBoundaryResult<RemoveOrderItemsResultOrder> fromWire(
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
      return BoundaryErr<RemoveOrderItemsResultOrder>(
        targetType: 'RemoveOrderItemsResultOrder',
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
      return BoundaryErr<RemoveOrderItemsResultOrder>(
        targetType: 'RemoveOrderItemsResultOrder',
        violations: violations,
      );
    }
    return BoundaryOk<RemoveOrderItemsResultOrder>(
      RemoveOrderItemsResultOrder.fromTrusted(order: _order!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding RemoveOrderItemsResultOrder',
      );
    }
    final map = <String, Object?>{'kind': 'remove_order_items_result_order'};
    map['order'] = this.order.toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<RemoveOrderItemsResultOrder> fromJson(
    Map<String, dynamic> json,
  ) {
    return RemoveOrderItemsResultOrder.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RemoveOrderItemsResultOrder].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<RemoveOrderItemsResultOrder, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      orderPointer => ZorphyLens<RemoveOrderItemsResultOrder, Object?>(
        path: orderPointer,
        get: (root) => root.order,
        set: (root, value) => root.copyWith(order: value as Order),
      ),
      _ => null,
    };
  }
}

abstract interface class RemoveOrderItemsResultOrderCopyWith {
  RemoveOrderItemsResultOrder call({Order? order});
}

final class _RemoveOrderItemsResultOrderCopyWith
    implements RemoveOrderItemsResultOrderCopyWith {
  const _RemoveOrderItemsResultOrderCopyWith(this._value);

  final RemoveOrderItemsResultOrder _value;

  @override
  RemoveOrderItemsResultOrder call({Object? order}) {
    _value;
    return RemoveOrderItemsResultOrder.fromTrusted(
      order: order == null ? _value.order : order as Order,
    );
  }
}

final class RemoveOrderItemsResultOrderModificationError
    extends RemoveOrderItemsResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const RemoveOrderItemsResultOrderModificationError.fromTrusted({
    required this.orderModificationError,
  });

  final OrderModificationError orderModificationError;

  static const RemoveOrderItemsResultOrderModificationErrorLenses lenses =
      RemoveOrderItemsResultOrderModificationErrorLenses();

  static const ZorphyValueDescriptor<
    RemoveOrderItemsResultOrderModificationError
  >
  descriptor = _RemoveOrderItemsResultOrderModificationErrorDescriptor._();

  static const String orderModificationErrorPointer = '/orderModificationError';

  RemoveOrderItemsResultOrderModificationErrorCopyWith get copyWith =>
      _RemoveOrderItemsResultOrderModificationErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RemoveOrderItemsResultOrderModificationError &&
        this.orderModificationError == other.orderModificationError;
  }

  @override
  int get hashCode => Object.hashAll([orderModificationError]);

  @override
  String toString() =>
      'RemoveOrderItemsResultOrderModificationError(orderModificationError: ${orderModificationError})';

  static ZorphyBoundaryResult<RemoveOrderItemsResultOrderModificationError>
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
      return BoundaryErr<RemoveOrderItemsResultOrderModificationError>(
        targetType: 'RemoveOrderItemsResultOrderModificationError',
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
        if (!<String>{'orderModificationError', 'kind'}.contains(key)) {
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
    final Object? raw_orderModificationError = rawMap['orderModificationError'];
    OrderModificationError? _orderModificationError;
    final map_orderModificationError = _boundaryObject(
      raw_orderModificationError,
      orderModificationErrorPointer,
      violations,
    );
    if (map_orderModificationError != null) {
      OrderModificationError.fromWire(
        map_orderModificationError,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _orderModificationError = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, orderModificationErrorPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<RemoveOrderItemsResultOrderModificationError>(
        targetType: 'RemoveOrderItemsResultOrderModificationError',
        violations: violations,
      );
    }
    return BoundaryOk<RemoveOrderItemsResultOrderModificationError>(
      RemoveOrderItemsResultOrderModificationError.fromTrusted(
        orderModificationError: _orderModificationError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding RemoveOrderItemsResultOrderModificationError',
      );
    }
    final map = <String, Object?>{
      'kind': 'remove_order_items_result_order_modification_error',
    };
    map['orderModificationError'] = this.orderModificationError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<RemoveOrderItemsResultOrderModificationError>
  fromJson(Map<String, dynamic> json) {
    return RemoveOrderItemsResultOrderModificationError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RemoveOrderItemsResultOrderModificationError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<RemoveOrderItemsResultOrderModificationError, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      orderModificationErrorPointer =>
        ZorphyLens<RemoveOrderItemsResultOrderModificationError, Object?>(
          path: orderModificationErrorPointer,
          get: (root) => root.orderModificationError,
          set: (root, value) => root.copyWith(
            orderModificationError: value as OrderModificationError,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class RemoveOrderItemsResultOrderModificationErrorCopyWith {
  RemoveOrderItemsResultOrderModificationError call({
    OrderModificationError? orderModificationError,
  });
}

final class _RemoveOrderItemsResultOrderModificationErrorCopyWith
    implements RemoveOrderItemsResultOrderModificationErrorCopyWith {
  const _RemoveOrderItemsResultOrderModificationErrorCopyWith(this._value);

  final RemoveOrderItemsResultOrderModificationError _value;

  @override
  RemoveOrderItemsResultOrderModificationError call({
    Object? orderModificationError,
  }) {
    _value;
    return RemoveOrderItemsResultOrderModificationError.fromTrusted(
      orderModificationError: orderModificationError == null
          ? _value.orderModificationError
          : orderModificationError as OrderModificationError,
    );
  }
}

class RemoveOrderItemsResultMockData {
  RemoveOrderItemsResultMockData._();

  static RemoveOrderItemsResult single({int seed = 0, int depth = 0}) {
    return switch (seed % 2) {
      0 => RemoveOrderItemsResultOrderMockData.single(seed: seed, depth: depth),
      1 => RemoveOrderItemsResultOrderModificationErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      _ => throw StateError('seed outside the rotation'),
    };
  }

  static RemoveOrderItemsResult? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RemoveOrderItemsResult> list({int count = 10}) {
    return List<RemoveOrderItemsResult>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class RemoveOrderItemsResultWireFixtures {
  RemoveOrderItemsResultWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return RemoveOrderItemsResultMockData.single(seed: seed).toWire();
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
    maps.add(Map<String, Object?>.of(base1)..remove('orderModificationError'));
    return maps;
  }
}

class RemoveOrderItemsResultOrderMockData {
  RemoveOrderItemsResultOrderMockData._();

  static RemoveOrderItemsResultOrder single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'RemoveOrderItemsResultOrderMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return RemoveOrderItemsResultOrder.fromTrusted(
      order: OrderMockData.single(seed: seed, depth: depth + 1),
    );
  }

  static RemoveOrderItemsResultOrder? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RemoveOrderItemsResultOrder> list({int count = 10}) {
    return List<RemoveOrderItemsResultOrder>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class RemoveOrderItemsResultOrderWireFixtures {
  RemoveOrderItemsResultOrderWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return RemoveOrderItemsResultOrderMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('order'));
    return maps;
  }
}

class RemoveOrderItemsResultOrderModificationErrorMockData {
  RemoveOrderItemsResultOrderModificationErrorMockData._();

  static RemoveOrderItemsResultOrderModificationError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'RemoveOrderItemsResultOrderModificationErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return RemoveOrderItemsResultOrderModificationError.fromTrusted(
      orderModificationError: OrderModificationErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static RemoveOrderItemsResultOrderModificationError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RemoveOrderItemsResultOrderModificationError> list({
    int count = 10,
  }) {
    return List<RemoveOrderItemsResultOrderModificationError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class RemoveOrderItemsResultOrderModificationErrorWireFixtures {
  RemoveOrderItemsResultOrderModificationErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return RemoveOrderItemsResultOrderModificationErrorMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('orderModificationError'));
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

/// Typed lenses over [RemoveOrderItemsResultOrder] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `RemoveOrderItemsResultOrder.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RemoveOrderItemsResultOrderLenses {
  const RemoveOrderItemsResultOrderLenses();

  ZorphyLens<RemoveOrderItemsResultOrder, Order> get order =>
      const ZorphyLens<RemoveOrderItemsResultOrder, Order>(
        path: RemoveOrderItemsResultOrder.orderPointer,
        get: _getOrder,
        set: _setOrder,
      );

  static Order _getOrder(RemoveOrderItemsResultOrder root) => root.order;

  static RemoveOrderItemsResultOrder _setOrder(
    RemoveOrderItemsResultOrder root,
    Order value,
  ) => root.copyWith(order: value);
}

/// Typed lenses over [RemoveOrderItemsResultOrderModificationError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `RemoveOrderItemsResultOrderModificationError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RemoveOrderItemsResultOrderModificationErrorLenses {
  const RemoveOrderItemsResultOrderModificationErrorLenses();

  ZorphyLens<
    RemoveOrderItemsResultOrderModificationError,
    OrderModificationError
  >
  get orderModificationError =>
      const ZorphyLens<
        RemoveOrderItemsResultOrderModificationError,
        OrderModificationError
      >(
        path: RemoveOrderItemsResultOrderModificationError
            .orderModificationErrorPointer,
        get: _getOrderModificationError,
        set: _setOrderModificationError,
      );

  static OrderModificationError _getOrderModificationError(
    RemoveOrderItemsResultOrderModificationError root,
  ) => root.orderModificationError;

  static RemoveOrderItemsResultOrderModificationError
  _setOrderModificationError(
    RemoveOrderItemsResultOrderModificationError root,
    OrderModificationError value,
  ) => root.copyWith(orderModificationError: value);
}

/// Typed field descriptors over [RemoveOrderItemsResultOrder] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RemoveOrderItemsResultOrderFields.all`.
abstract final class RemoveOrderItemsResultOrderFields {
  static const ZorphyField<RemoveOrderItemsResultOrder, Order> order =
      ZorphyField<RemoveOrderItemsResultOrder, Order>(
        name: 'order',
        jsonKey: 'order',
        pointer: RemoveOrderItemsResultOrder.orderPointer,
        get: _getOrder,
        set: _setOrder,
      );

  static final List<ZorphyField<RemoveOrderItemsResultOrder, Object?>> all =
      List.unmodifiable([order.asObject]);

  static Order _getOrder(RemoveOrderItemsResultOrder root) => root.order;

  static RemoveOrderItemsResultOrder _setOrder(
    RemoveOrderItemsResultOrder root,
    Order value,
  ) => root.copyWith(order: value);
}

/// Typed field descriptors over [RemoveOrderItemsResultOrderModificationError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RemoveOrderItemsResultOrderModificationErrorFields.all`.
abstract final class RemoveOrderItemsResultOrderModificationErrorFields {
  static const ZorphyField<
    RemoveOrderItemsResultOrderModificationError,
    OrderModificationError
  >
  orderModificationError =
      ZorphyField<
        RemoveOrderItemsResultOrderModificationError,
        OrderModificationError
      >(
        name: 'orderModificationError',
        jsonKey: 'orderModificationError',
        pointer: RemoveOrderItemsResultOrderModificationError
            .orderModificationErrorPointer,
        get: _getOrderModificationError,
        set: _setOrderModificationError,
      );

  static final List<
    ZorphyField<RemoveOrderItemsResultOrderModificationError, Object?>
  >
  all = List.unmodifiable([orderModificationError.asObject]);

  static OrderModificationError _getOrderModificationError(
    RemoveOrderItemsResultOrderModificationError root,
  ) => root.orderModificationError;

  static RemoveOrderItemsResultOrderModificationError
  _setOrderModificationError(
    RemoveOrderItemsResultOrderModificationError root,
    OrderModificationError value,
  ) => root.copyWith(orderModificationError: value);
}

/// The reflection-free value descriptor for [RemoveOrderItemsResultOrder] (arrrrny/zorphy#1167).
final class _RemoveOrderItemsResultOrderDescriptor
    implements ZorphyValueDescriptor<RemoveOrderItemsResultOrder> {
  const _RemoveOrderItemsResultOrderDescriptor._();

  static final List<ZorphyDescriptorField<RemoveOrderItemsResultOrder, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<RemoveOrderItemsResultOrder, Object?>(
      'order',
      (entity) => entity.order,
      (entity, value) => entity.copyWith(order: value as Order),
    )),
  ];

  static final List<String> _descriptorPointers = [
    RemoveOrderItemsResultOrder.orderPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    RemoveOrderItemsResultOrder.orderPointer,
  ];

  String get typeName {
    return 'RemoveOrderItemsResultOrder';
  }

  List<ZorphyDescriptorField<RemoveOrderItemsResultOrder, Object?>> get fields {
    return [
      ZorphyDescriptorField<RemoveOrderItemsResultOrder, Object?>(
        'order',
        (entity) => entity.order,
        (entity, value) => entity.copyWith(order: value as Order),
      ),
    ];
  }

  Map<String, Object?> toWire(RemoveOrderItemsResultOrder entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<RemoveOrderItemsResultOrder> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return RemoveOrderItemsResultOrder.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<RemoveOrderItemsResultOrder, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<RemoveOrderItemsResultOrder, Object?>?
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

/// The reflection-free value descriptor for [RemoveOrderItemsResultOrderModificationError] (arrrrny/zorphy#1167).
final class _RemoveOrderItemsResultOrderModificationErrorDescriptor
    implements
        ZorphyValueDescriptor<RemoveOrderItemsResultOrderModificationError> {
  const _RemoveOrderItemsResultOrderModificationErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<RemoveOrderItemsResultOrderModificationError, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      RemoveOrderItemsResultOrderModificationError,
      Object?
    >(
      'orderModificationError',
      (entity) => entity.orderModificationError,
      (entity, value) => entity.copyWith(
        orderModificationError: value as OrderModificationError,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    RemoveOrderItemsResultOrderModificationError.orderModificationErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    RemoveOrderItemsResultOrderModificationError.orderModificationErrorPointer,
  ];

  String get typeName {
    return 'RemoveOrderItemsResultOrderModificationError';
  }

  List<
    ZorphyDescriptorField<RemoveOrderItemsResultOrderModificationError, Object?>
  >
  get fields {
    return [
      ZorphyDescriptorField<
        RemoveOrderItemsResultOrderModificationError,
        Object?
      >(
        'orderModificationError',
        (entity) => entity.orderModificationError,
        (entity, value) => entity.copyWith(
          orderModificationError: value as OrderModificationError,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    RemoveOrderItemsResultOrderModificationError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<RemoveOrderItemsResultOrderModificationError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return RemoveOrderItemsResultOrderModificationError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<RemoveOrderItemsResultOrderModificationError, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    RemoveOrderItemsResultOrderModificationError,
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

/// The reflection-free value descriptor for [RemoveOrderItemsResult] (arrrrny/zorphy#1167).
final class _RemoveOrderItemsResultDescriptor
    implements ZorphyValueDescriptor<RemoveOrderItemsResult> {
  const _RemoveOrderItemsResultDescriptor._();

  static final List<ZorphyDescriptorField<RemoveOrderItemsResult, Object?>>
  _descriptorAllFields = [];

  static final List<String> _descriptorPointers = [];

  static final List<String> _descriptorWirePointers = [];

  String get typeName {
    return 'RemoveOrderItemsResult';
  }

  List<ZorphyDescriptorField<RemoveOrderItemsResult, Object?>> get fields {
    return [];
  }

  Map<String, Object?> toWire(RemoveOrderItemsResult entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<RemoveOrderItemsResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return RemoveOrderItemsResult.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<RemoveOrderItemsResult, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<RemoveOrderItemsResult, Object?>?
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

extension RemoveOrderItemsResultWhenE on RemoveOrderItemsResult {
  T when<T>({
    required T Function(RemoveOrderItemsResultOrder)
    removeOrderItemsResultOrder,
    required T Function(RemoveOrderItemsResultOrderModificationError)
    removeOrderItemsResultOrderModificationError,
  }) {
    return switch (this) {
      RemoveOrderItemsResultOrder value => removeOrderItemsResultOrder(value),
      RemoveOrderItemsResultOrderModificationError value =>
        removeOrderItemsResultOrderModificationError(value),
    };
  }

  T maybeWhen<T>({
    T Function(RemoveOrderItemsResultOrder)? removeOrderItemsResultOrder,
    T Function(RemoveOrderItemsResultOrderModificationError)?
    removeOrderItemsResultOrderModificationError,
    required T Function() orElse,
  }) {
    final self = this;
    if (self is RemoveOrderItemsResultOrder) {
      final callback = removeOrderItemsResultOrder;
      return callback == null ? orElse() : callback(self);
    }
    if (self is RemoveOrderItemsResultOrderModificationError) {
      final callback = removeOrderItemsResultOrderModificationError;
      return callback == null ? orElse() : callback(self);
    }
    return orElse();
  }
}

extension RemoveOrderItemsResultOrderMorphing on RemoveOrderItemsResultOrder {
  RemoveOrderItemsResultOrderModificationError
  changeToRemoveOrderItemsResultOrderModificationError({
    required OrderModificationError orderModificationError,
  }) {
    return RemoveOrderItemsResultOrderModificationError.fromTrusted(
      orderModificationError: orderModificationError,
    );
  }
}

extension RemoveOrderItemsResultOrderModificationErrorMorphing
    on RemoveOrderItemsResultOrderModificationError {
  RemoveOrderItemsResultOrder changeToRemoveOrderItemsResultOrder({
    required Order order,
  }) {
    return RemoveOrderItemsResultOrder.fromTrusted(order: order);
  }
}

final class RemoveOrderItemsResultWireCodecs {
  RemoveOrderItemsResultWireCodecs._();

  static final ZorphyWireCodecTable<RemoveOrderItemsResult> table =
      ZorphyWireCodecTable<RemoveOrderItemsResult>(
        <ZorphyWireCodecEntry<RemoveOrderItemsResult>>[
          ZorphyWireCodecEntry<RemoveOrderItemsResult>(
            typeName: 'remove_order_items_result_order',
            matches: (Object? value) => value is RemoveOrderItemsResultOrder,
            encode: (RemoveOrderItemsResult value) => value.toWire(),
            decode: (Map<String, Object?> wire) =>
                RemoveOrderItemsResultOrder.fromWire(wire).valueOrNull,
            decodeResult:
                (
                  Map<String, Object?> wire, {
                  ZorphyWireMode? mode,
                  int? maxDepth,
                }) => RemoveOrderItemsResultOrder.fromWire(
                  wire,
                  mode: mode ?? ZorphyWireMode.tolerant,
                  maxDepth: maxDepth ?? 64,
                ),
          ),
          ZorphyWireCodecEntry<RemoveOrderItemsResult>(
            typeName: 'remove_order_items_result_order_modification_error',
            matches: (Object? value) =>
                value is RemoveOrderItemsResultOrderModificationError,
            encode: (RemoveOrderItemsResult value) => value.toWire(),
            decode: (Map<String, Object?> wire) =>
                RemoveOrderItemsResultOrderModificationError.fromWire(wire)
                    .valueOrNull,
            decodeResult:
                (
                  Map<String, Object?> wire, {
                  ZorphyWireMode? mode,
                  int? maxDepth,
                }) => RemoveOrderItemsResultOrderModificationError.fromWire(
                  wire,
                  mode: mode ?? ZorphyWireMode.tolerant,
                  maxDepth: maxDepth ?? 64,
                ),
          ),
        ],
      );
}
