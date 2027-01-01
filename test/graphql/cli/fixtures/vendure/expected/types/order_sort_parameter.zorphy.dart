// dart format width=80
part of 'order_sort_parameter.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class OrderSortParameter
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const OrderSortParameter.fromTrusted({
    this.code,
    this.createdAt,
    this.id,
    this.orderPlacedAt,
    this.shipping,
    this.shippingWithTax,
    this.state,
    this.subTotal,
    this.subTotalWithTax,
    this.total,
    this.totalQuantity,
    this.totalWithTax,
    this.updatedAt,
  });

  final SortOrder? code;

  final SortOrder? createdAt;

  final SortOrder? id;

  final SortOrder? orderPlacedAt;

  final SortOrder? shipping;

  final SortOrder? shippingWithTax;

  final SortOrder? state;

  final SortOrder? subTotal;

  final SortOrder? subTotalWithTax;

  final SortOrder? total;

  final SortOrder? totalQuantity;

  final SortOrder? totalWithTax;

  final SortOrder? updatedAt;

  static const OrderSortParameterLenses lenses = OrderSortParameterLenses();

  static const ZorphyValueDescriptor<OrderSortParameter> descriptor =
      _OrderSortParameterDescriptor._();

  static const String codePointer = '/code';

  static const String createdAtPointer = '/createdAt';

  static const String idPointer = '/id';

  static const String orderPlacedAtPointer = '/orderPlacedAt';

  static const String shippingPointer = '/shipping';

  static const String shippingWithTaxPointer = '/shippingWithTax';

  static const String statePointer = '/state';

  static const String subTotalPointer = '/subTotal';

  static const String subTotalWithTaxPointer = '/subTotalWithTax';

  static const String totalPointer = '/total';

  static const String totalQuantityPointer = '/totalQuantity';

  static const String totalWithTaxPointer = '/totalWithTax';

  static const String updatedAtPointer = '/updatedAt';

  OrderSortParameterCopyWith get copyWith => _OrderSortParameterCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is OrderSortParameter &&
        this.code == other.code &&
        this.createdAt == other.createdAt &&
        this.id == other.id &&
        this.orderPlacedAt == other.orderPlacedAt &&
        this.shipping == other.shipping &&
        this.shippingWithTax == other.shippingWithTax &&
        this.state == other.state &&
        this.subTotal == other.subTotal &&
        this.subTotalWithTax == other.subTotalWithTax &&
        this.total == other.total &&
        this.totalQuantity == other.totalQuantity &&
        this.totalWithTax == other.totalWithTax &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([
    code,
    createdAt,
    id,
    orderPlacedAt,
    shipping,
    shippingWithTax,
    state,
    subTotal,
    subTotalWithTax,
    total,
    totalQuantity,
    totalWithTax,
    updatedAt,
  ]);

  @override
  String toString() =>
      'OrderSortParameter(code: ${code}, createdAt: ${createdAt}, id: ${id}, orderPlacedAt: ${orderPlacedAt}, shipping: ${shipping}, shippingWithTax: ${shippingWithTax}, state: ${state}, subTotal: ${subTotal}, subTotalWithTax: ${subTotalWithTax}, total: ${total}, totalQuantity: ${totalQuantity}, totalWithTax: ${totalWithTax}, updatedAt: ${updatedAt})';

  static ZorphyBoundaryResult<OrderSortParameter> fromWire(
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
      return BoundaryErr<OrderSortParameter>(
        targetType: 'OrderSortParameter',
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
          'code',
          'createdAt',
          'id',
          'orderPlacedAt',
          'shipping',
          'shippingWithTax',
          'state',
          'subTotal',
          'subTotalWithTax',
          'total',
          'totalQuantity',
          'totalWithTax',
          'updatedAt',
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
    final Object? raw_code = rawMap['code'];
    SortOrder? _code;
    if (raw_code != null) {
      _code = ZorphyPatchWire.enumByName<SortOrder>(
        SortOrder.values,
        raw_code,
        codePointer,
        violations,
      );
    }
    final Object? raw_createdAt = rawMap['createdAt'];
    SortOrder? _createdAt;
    if (raw_createdAt != null) {
      _createdAt = ZorphyPatchWire.enumByName<SortOrder>(
        SortOrder.values,
        raw_createdAt,
        createdAtPointer,
        violations,
      );
    }
    final Object? raw_id = rawMap['id'];
    SortOrder? _id;
    if (raw_id != null) {
      _id = ZorphyPatchWire.enumByName<SortOrder>(
        SortOrder.values,
        raw_id,
        idPointer,
        violations,
      );
    }
    final Object? raw_orderPlacedAt = rawMap['orderPlacedAt'];
    SortOrder? _orderPlacedAt;
    if (raw_orderPlacedAt != null) {
      _orderPlacedAt = ZorphyPatchWire.enumByName<SortOrder>(
        SortOrder.values,
        raw_orderPlacedAt,
        orderPlacedAtPointer,
        violations,
      );
    }
    final Object? raw_shipping = rawMap['shipping'];
    SortOrder? _shipping;
    if (raw_shipping != null) {
      _shipping = ZorphyPatchWire.enumByName<SortOrder>(
        SortOrder.values,
        raw_shipping,
        shippingPointer,
        violations,
      );
    }
    final Object? raw_shippingWithTax = rawMap['shippingWithTax'];
    SortOrder? _shippingWithTax;
    if (raw_shippingWithTax != null) {
      _shippingWithTax = ZorphyPatchWire.enumByName<SortOrder>(
        SortOrder.values,
        raw_shippingWithTax,
        shippingWithTaxPointer,
        violations,
      );
    }
    final Object? raw_state = rawMap['state'];
    SortOrder? _state;
    if (raw_state != null) {
      _state = ZorphyPatchWire.enumByName<SortOrder>(
        SortOrder.values,
        raw_state,
        statePointer,
        violations,
      );
    }
    final Object? raw_subTotal = rawMap['subTotal'];
    SortOrder? _subTotal;
    if (raw_subTotal != null) {
      _subTotal = ZorphyPatchWire.enumByName<SortOrder>(
        SortOrder.values,
        raw_subTotal,
        subTotalPointer,
        violations,
      );
    }
    final Object? raw_subTotalWithTax = rawMap['subTotalWithTax'];
    SortOrder? _subTotalWithTax;
    if (raw_subTotalWithTax != null) {
      _subTotalWithTax = ZorphyPatchWire.enumByName<SortOrder>(
        SortOrder.values,
        raw_subTotalWithTax,
        subTotalWithTaxPointer,
        violations,
      );
    }
    final Object? raw_total = rawMap['total'];
    SortOrder? _total;
    if (raw_total != null) {
      _total = ZorphyPatchWire.enumByName<SortOrder>(
        SortOrder.values,
        raw_total,
        totalPointer,
        violations,
      );
    }
    final Object? raw_totalQuantity = rawMap['totalQuantity'];
    SortOrder? _totalQuantity;
    if (raw_totalQuantity != null) {
      _totalQuantity = ZorphyPatchWire.enumByName<SortOrder>(
        SortOrder.values,
        raw_totalQuantity,
        totalQuantityPointer,
        violations,
      );
    }
    final Object? raw_totalWithTax = rawMap['totalWithTax'];
    SortOrder? _totalWithTax;
    if (raw_totalWithTax != null) {
      _totalWithTax = ZorphyPatchWire.enumByName<SortOrder>(
        SortOrder.values,
        raw_totalWithTax,
        totalWithTaxPointer,
        violations,
      );
    }
    final Object? raw_updatedAt = rawMap['updatedAt'];
    SortOrder? _updatedAt;
    if (raw_updatedAt != null) {
      _updatedAt = ZorphyPatchWire.enumByName<SortOrder>(
        SortOrder.values,
        raw_updatedAt,
        updatedAtPointer,
        violations,
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<OrderSortParameter>(
        targetType: 'OrderSortParameter',
        violations: violations,
      );
    }
    return BoundaryOk<OrderSortParameter>(
      OrderSortParameter.fromTrusted(
        code: _code,
        createdAt: _createdAt,
        id: _id,
        orderPlacedAt: _orderPlacedAt,
        shipping: _shipping,
        shippingWithTax: _shippingWithTax,
        state: _state,
        subTotal: _subTotal,
        subTotalWithTax: _subTotalWithTax,
        total: _total,
        totalQuantity: _totalQuantity,
        totalWithTax: _totalWithTax,
        updatedAt: _updatedAt,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding OrderSortParameter',
      );
    }
    final map = <String, Object?>{};
    final _code = this.code;
    if (_code != null) {
      map['code'] = _code.name;
    }
    final _createdAt = this.createdAt;
    if (_createdAt != null) {
      map['createdAt'] = _createdAt.name;
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id.name;
    }
    final _orderPlacedAt = this.orderPlacedAt;
    if (_orderPlacedAt != null) {
      map['orderPlacedAt'] = _orderPlacedAt.name;
    }
    final _shipping = this.shipping;
    if (_shipping != null) {
      map['shipping'] = _shipping.name;
    }
    final _shippingWithTax = this.shippingWithTax;
    if (_shippingWithTax != null) {
      map['shippingWithTax'] = _shippingWithTax.name;
    }
    final _state = this.state;
    if (_state != null) {
      map['state'] = _state.name;
    }
    final _subTotal = this.subTotal;
    if (_subTotal != null) {
      map['subTotal'] = _subTotal.name;
    }
    final _subTotalWithTax = this.subTotalWithTax;
    if (_subTotalWithTax != null) {
      map['subTotalWithTax'] = _subTotalWithTax.name;
    }
    final _total = this.total;
    if (_total != null) {
      map['total'] = _total.name;
    }
    final _totalQuantity = this.totalQuantity;
    if (_totalQuantity != null) {
      map['totalQuantity'] = _totalQuantity.name;
    }
    final _totalWithTax = this.totalWithTax;
    if (_totalWithTax != null) {
      map['totalWithTax'] = _totalWithTax.name;
    }
    final _updatedAt = this.updatedAt;
    if (_updatedAt != null) {
      map['updatedAt'] = _updatedAt.name;
    }
    return map;
  }

  static ZorphyBoundaryResult<OrderSortParameter> fromJson(
    Map<String, dynamic> json,
  ) {
    return OrderSortParameter.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [OrderSortParameter].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<OrderSortParameter, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      codePointer => ZorphyLens<OrderSortParameter, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as SortOrder?),
      ),
      createdAtPointer => ZorphyLens<OrderSortParameter, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as SortOrder?),
      ),
      idPointer => ZorphyLens<OrderSortParameter, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as SortOrder?),
      ),
      orderPlacedAtPointer => ZorphyLens<OrderSortParameter, Object?>(
        path: orderPlacedAtPointer,
        get: (root) => root.orderPlacedAt,
        set: (root, value) => root.copyWith(orderPlacedAt: value as SortOrder?),
      ),
      shippingPointer => ZorphyLens<OrderSortParameter, Object?>(
        path: shippingPointer,
        get: (root) => root.shipping,
        set: (root, value) => root.copyWith(shipping: value as SortOrder?),
      ),
      shippingWithTaxPointer => ZorphyLens<OrderSortParameter, Object?>(
        path: shippingWithTaxPointer,
        get: (root) => root.shippingWithTax,
        set: (root, value) =>
            root.copyWith(shippingWithTax: value as SortOrder?),
      ),
      statePointer => ZorphyLens<OrderSortParameter, Object?>(
        path: statePointer,
        get: (root) => root.state,
        set: (root, value) => root.copyWith(state: value as SortOrder?),
      ),
      subTotalPointer => ZorphyLens<OrderSortParameter, Object?>(
        path: subTotalPointer,
        get: (root) => root.subTotal,
        set: (root, value) => root.copyWith(subTotal: value as SortOrder?),
      ),
      subTotalWithTaxPointer => ZorphyLens<OrderSortParameter, Object?>(
        path: subTotalWithTaxPointer,
        get: (root) => root.subTotalWithTax,
        set: (root, value) =>
            root.copyWith(subTotalWithTax: value as SortOrder?),
      ),
      totalPointer => ZorphyLens<OrderSortParameter, Object?>(
        path: totalPointer,
        get: (root) => root.total,
        set: (root, value) => root.copyWith(total: value as SortOrder?),
      ),
      totalQuantityPointer => ZorphyLens<OrderSortParameter, Object?>(
        path: totalQuantityPointer,
        get: (root) => root.totalQuantity,
        set: (root, value) => root.copyWith(totalQuantity: value as SortOrder?),
      ),
      totalWithTaxPointer => ZorphyLens<OrderSortParameter, Object?>(
        path: totalWithTaxPointer,
        get: (root) => root.totalWithTax,
        set: (root, value) => root.copyWith(totalWithTax: value as SortOrder?),
      ),
      updatedAtPointer => ZorphyLens<OrderSortParameter, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as SortOrder?),
      ),
      _ => null,
    };
  }
}

abstract interface class OrderSortParameterCopyWith {
  OrderSortParameter call({
    Object? code = _sentinel,
    Object? createdAt = _sentinel,
    Object? id = _sentinel,
    Object? orderPlacedAt = _sentinel,
    Object? shipping = _sentinel,
    Object? shippingWithTax = _sentinel,
    Object? state = _sentinel,
    Object? subTotal = _sentinel,
    Object? subTotalWithTax = _sentinel,
    Object? total = _sentinel,
    Object? totalQuantity = _sentinel,
    Object? totalWithTax = _sentinel,
    Object? updatedAt = _sentinel,
  });
}

final class _OrderSortParameterCopyWith implements OrderSortParameterCopyWith {
  const _OrderSortParameterCopyWith(this._value);

  final OrderSortParameter _value;

  @override
  OrderSortParameter call({
    Object? code = _sentinel,
    Object? createdAt = _sentinel,
    Object? id = _sentinel,
    Object? orderPlacedAt = _sentinel,
    Object? shipping = _sentinel,
    Object? shippingWithTax = _sentinel,
    Object? state = _sentinel,
    Object? subTotal = _sentinel,
    Object? subTotalWithTax = _sentinel,
    Object? total = _sentinel,
    Object? totalQuantity = _sentinel,
    Object? totalWithTax = _sentinel,
    Object? updatedAt = _sentinel,
  }) {
    _value;
    return OrderSortParameter.fromTrusted(
      code: _zorphyCopyWithIdentical(code, _sentinel)
          ? _value.code
          : code as SortOrder?,
      createdAt: _zorphyCopyWithIdentical(createdAt, _sentinel)
          ? _value.createdAt
          : createdAt as SortOrder?,
      id: _zorphyCopyWithIdentical(id, _sentinel)
          ? _value.id
          : id as SortOrder?,
      orderPlacedAt: _zorphyCopyWithIdentical(orderPlacedAt, _sentinel)
          ? _value.orderPlacedAt
          : orderPlacedAt as SortOrder?,
      shipping: _zorphyCopyWithIdentical(shipping, _sentinel)
          ? _value.shipping
          : shipping as SortOrder?,
      shippingWithTax: _zorphyCopyWithIdentical(shippingWithTax, _sentinel)
          ? _value.shippingWithTax
          : shippingWithTax as SortOrder?,
      state: _zorphyCopyWithIdentical(state, _sentinel)
          ? _value.state
          : state as SortOrder?,
      subTotal: _zorphyCopyWithIdentical(subTotal, _sentinel)
          ? _value.subTotal
          : subTotal as SortOrder?,
      subTotalWithTax: _zorphyCopyWithIdentical(subTotalWithTax, _sentinel)
          ? _value.subTotalWithTax
          : subTotalWithTax as SortOrder?,
      total: _zorphyCopyWithIdentical(total, _sentinel)
          ? _value.total
          : total as SortOrder?,
      totalQuantity: _zorphyCopyWithIdentical(totalQuantity, _sentinel)
          ? _value.totalQuantity
          : totalQuantity as SortOrder?,
      totalWithTax: _zorphyCopyWithIdentical(totalWithTax, _sentinel)
          ? _value.totalWithTax
          : totalWithTax as SortOrder?,
      updatedAt: _zorphyCopyWithIdentical(updatedAt, _sentinel)
          ? _value.updatedAt
          : updatedAt as SortOrder?,
    );
  }
}

class OrderSortParameterMockData {
  OrderSortParameterMockData._();

  static OrderSortParameter single({int seed = 0, int depth = 0}) {
    return OrderSortParameter.fromTrusted(
      code: SortOrder.values[seed % SortOrder.values.length],
      createdAt: SortOrder.values[seed % SortOrder.values.length],
      id: SortOrder.values[seed % SortOrder.values.length],
      orderPlacedAt: SortOrder.values[seed % SortOrder.values.length],
      shipping: SortOrder.values[seed % SortOrder.values.length],
      shippingWithTax: SortOrder.values[seed % SortOrder.values.length],
      state: SortOrder.values[seed % SortOrder.values.length],
      subTotal: SortOrder.values[seed % SortOrder.values.length],
      subTotalWithTax: SortOrder.values[seed % SortOrder.values.length],
      total: SortOrder.values[seed % SortOrder.values.length],
      totalQuantity: SortOrder.values[seed % SortOrder.values.length],
      totalWithTax: SortOrder.values[seed % SortOrder.values.length],
      updatedAt: SortOrder.values[seed % SortOrder.values.length],
    );
  }

  static OrderSortParameter? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<OrderSortParameter> list({int count = 10}) {
    return List<OrderSortParameter>.generate(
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

/// Typed lenses over [OrderSortParameter] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `OrderSortParameter.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class OrderSortParameterLenses {
  const OrderSortParameterLenses();

  ZorphyLens<OrderSortParameter, SortOrder?> get code =>
      const ZorphyLens<OrderSortParameter, SortOrder?>(
        path: OrderSortParameter.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static SortOrder? _getCode(OrderSortParameter root) => root.code;

  static OrderSortParameter _setCode(
    OrderSortParameter root,
    SortOrder? value,
  ) => root.copyWith(code: value);

  ZorphyLens<OrderSortParameter, SortOrder?> get createdAt =>
      const ZorphyLens<OrderSortParameter, SortOrder?>(
        path: OrderSortParameter.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static SortOrder? _getCreatedAt(OrderSortParameter root) => root.createdAt;

  static OrderSortParameter _setCreatedAt(
    OrderSortParameter root,
    SortOrder? value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<OrderSortParameter, SortOrder?> get id =>
      const ZorphyLens<OrderSortParameter, SortOrder?>(
        path: OrderSortParameter.idPointer,
        get: _getId,
        set: _setId,
      );

  static SortOrder? _getId(OrderSortParameter root) => root.id;

  static OrderSortParameter _setId(OrderSortParameter root, SortOrder? value) =>
      root.copyWith(id: value);

  ZorphyLens<OrderSortParameter, SortOrder?> get orderPlacedAt =>
      const ZorphyLens<OrderSortParameter, SortOrder?>(
        path: OrderSortParameter.orderPlacedAtPointer,
        get: _getOrderPlacedAt,
        set: _setOrderPlacedAt,
      );

  static SortOrder? _getOrderPlacedAt(OrderSortParameter root) =>
      root.orderPlacedAt;

  static OrderSortParameter _setOrderPlacedAt(
    OrderSortParameter root,
    SortOrder? value,
  ) => root.copyWith(orderPlacedAt: value);

  ZorphyLens<OrderSortParameter, SortOrder?> get shipping =>
      const ZorphyLens<OrderSortParameter, SortOrder?>(
        path: OrderSortParameter.shippingPointer,
        get: _getShipping,
        set: _setShipping,
      );

  static SortOrder? _getShipping(OrderSortParameter root) => root.shipping;

  static OrderSortParameter _setShipping(
    OrderSortParameter root,
    SortOrder? value,
  ) => root.copyWith(shipping: value);

  ZorphyLens<OrderSortParameter, SortOrder?> get shippingWithTax =>
      const ZorphyLens<OrderSortParameter, SortOrder?>(
        path: OrderSortParameter.shippingWithTaxPointer,
        get: _getShippingWithTax,
        set: _setShippingWithTax,
      );

  static SortOrder? _getShippingWithTax(OrderSortParameter root) =>
      root.shippingWithTax;

  static OrderSortParameter _setShippingWithTax(
    OrderSortParameter root,
    SortOrder? value,
  ) => root.copyWith(shippingWithTax: value);

  ZorphyLens<OrderSortParameter, SortOrder?> get state =>
      const ZorphyLens<OrderSortParameter, SortOrder?>(
        path: OrderSortParameter.statePointer,
        get: _getState,
        set: _setState,
      );

  static SortOrder? _getState(OrderSortParameter root) => root.state;

  static OrderSortParameter _setState(
    OrderSortParameter root,
    SortOrder? value,
  ) => root.copyWith(state: value);

  ZorphyLens<OrderSortParameter, SortOrder?> get subTotal =>
      const ZorphyLens<OrderSortParameter, SortOrder?>(
        path: OrderSortParameter.subTotalPointer,
        get: _getSubTotal,
        set: _setSubTotal,
      );

  static SortOrder? _getSubTotal(OrderSortParameter root) => root.subTotal;

  static OrderSortParameter _setSubTotal(
    OrderSortParameter root,
    SortOrder? value,
  ) => root.copyWith(subTotal: value);

  ZorphyLens<OrderSortParameter, SortOrder?> get subTotalWithTax =>
      const ZorphyLens<OrderSortParameter, SortOrder?>(
        path: OrderSortParameter.subTotalWithTaxPointer,
        get: _getSubTotalWithTax,
        set: _setSubTotalWithTax,
      );

  static SortOrder? _getSubTotalWithTax(OrderSortParameter root) =>
      root.subTotalWithTax;

  static OrderSortParameter _setSubTotalWithTax(
    OrderSortParameter root,
    SortOrder? value,
  ) => root.copyWith(subTotalWithTax: value);

  ZorphyLens<OrderSortParameter, SortOrder?> get total =>
      const ZorphyLens<OrderSortParameter, SortOrder?>(
        path: OrderSortParameter.totalPointer,
        get: _getTotal,
        set: _setTotal,
      );

  static SortOrder? _getTotal(OrderSortParameter root) => root.total;

  static OrderSortParameter _setTotal(
    OrderSortParameter root,
    SortOrder? value,
  ) => root.copyWith(total: value);

  ZorphyLens<OrderSortParameter, SortOrder?> get totalQuantity =>
      const ZorphyLens<OrderSortParameter, SortOrder?>(
        path: OrderSortParameter.totalQuantityPointer,
        get: _getTotalQuantity,
        set: _setTotalQuantity,
      );

  static SortOrder? _getTotalQuantity(OrderSortParameter root) =>
      root.totalQuantity;

  static OrderSortParameter _setTotalQuantity(
    OrderSortParameter root,
    SortOrder? value,
  ) => root.copyWith(totalQuantity: value);

  ZorphyLens<OrderSortParameter, SortOrder?> get totalWithTax =>
      const ZorphyLens<OrderSortParameter, SortOrder?>(
        path: OrderSortParameter.totalWithTaxPointer,
        get: _getTotalWithTax,
        set: _setTotalWithTax,
      );

  static SortOrder? _getTotalWithTax(OrderSortParameter root) =>
      root.totalWithTax;

  static OrderSortParameter _setTotalWithTax(
    OrderSortParameter root,
    SortOrder? value,
  ) => root.copyWith(totalWithTax: value);

  ZorphyLens<OrderSortParameter, SortOrder?> get updatedAt =>
      const ZorphyLens<OrderSortParameter, SortOrder?>(
        path: OrderSortParameter.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static SortOrder? _getUpdatedAt(OrderSortParameter root) => root.updatedAt;

  static OrderSortParameter _setUpdatedAt(
    OrderSortParameter root,
    SortOrder? value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [OrderSortParameter] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `OrderSortParameterFields.all`.
abstract final class OrderSortParameterFields {
  static const ZorphyField<OrderSortParameter, SortOrder?> code =
      ZorphyField<OrderSortParameter, SortOrder?>(
        name: 'code',
        jsonKey: 'code',
        pointer: OrderSortParameter.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static const ZorphyField<OrderSortParameter, SortOrder?> createdAt =
      ZorphyField<OrderSortParameter, SortOrder?>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: OrderSortParameter.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<OrderSortParameter, SortOrder?> id =
      ZorphyField<OrderSortParameter, SortOrder?>(
        name: 'id',
        jsonKey: 'id',
        pointer: OrderSortParameter.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<OrderSortParameter, SortOrder?> orderPlacedAt =
      ZorphyField<OrderSortParameter, SortOrder?>(
        name: 'orderPlacedAt',
        jsonKey: 'orderPlacedAt',
        pointer: OrderSortParameter.orderPlacedAtPointer,
        get: _getOrderPlacedAt,
        set: _setOrderPlacedAt,
      );

  static const ZorphyField<OrderSortParameter, SortOrder?> shipping =
      ZorphyField<OrderSortParameter, SortOrder?>(
        name: 'shipping',
        jsonKey: 'shipping',
        pointer: OrderSortParameter.shippingPointer,
        get: _getShipping,
        set: _setShipping,
      );

  static const ZorphyField<OrderSortParameter, SortOrder?> shippingWithTax =
      ZorphyField<OrderSortParameter, SortOrder?>(
        name: 'shippingWithTax',
        jsonKey: 'shippingWithTax',
        pointer: OrderSortParameter.shippingWithTaxPointer,
        get: _getShippingWithTax,
        set: _setShippingWithTax,
      );

  static const ZorphyField<OrderSortParameter, SortOrder?> state =
      ZorphyField<OrderSortParameter, SortOrder?>(
        name: 'state',
        jsonKey: 'state',
        pointer: OrderSortParameter.statePointer,
        get: _getState,
        set: _setState,
      );

  static const ZorphyField<OrderSortParameter, SortOrder?> subTotal =
      ZorphyField<OrderSortParameter, SortOrder?>(
        name: 'subTotal',
        jsonKey: 'subTotal',
        pointer: OrderSortParameter.subTotalPointer,
        get: _getSubTotal,
        set: _setSubTotal,
      );

  static const ZorphyField<OrderSortParameter, SortOrder?> subTotalWithTax =
      ZorphyField<OrderSortParameter, SortOrder?>(
        name: 'subTotalWithTax',
        jsonKey: 'subTotalWithTax',
        pointer: OrderSortParameter.subTotalWithTaxPointer,
        get: _getSubTotalWithTax,
        set: _setSubTotalWithTax,
      );

  static const ZorphyField<OrderSortParameter, SortOrder?> total =
      ZorphyField<OrderSortParameter, SortOrder?>(
        name: 'total',
        jsonKey: 'total',
        pointer: OrderSortParameter.totalPointer,
        get: _getTotal,
        set: _setTotal,
      );

  static const ZorphyField<OrderSortParameter, SortOrder?> totalQuantity =
      ZorphyField<OrderSortParameter, SortOrder?>(
        name: 'totalQuantity',
        jsonKey: 'totalQuantity',
        pointer: OrderSortParameter.totalQuantityPointer,
        get: _getTotalQuantity,
        set: _setTotalQuantity,
      );

  static const ZorphyField<OrderSortParameter, SortOrder?> totalWithTax =
      ZorphyField<OrderSortParameter, SortOrder?>(
        name: 'totalWithTax',
        jsonKey: 'totalWithTax',
        pointer: OrderSortParameter.totalWithTaxPointer,
        get: _getTotalWithTax,
        set: _setTotalWithTax,
      );

  static const ZorphyField<OrderSortParameter, SortOrder?> updatedAt =
      ZorphyField<OrderSortParameter, SortOrder?>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: OrderSortParameter.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<OrderSortParameter, Object?>> all =
      List.unmodifiable([
        code.asObject,
        createdAt.asObject,
        id.asObject,
        orderPlacedAt.asObject,
        shipping.asObject,
        shippingWithTax.asObject,
        state.asObject,
        subTotal.asObject,
        subTotalWithTax.asObject,
        total.asObject,
        totalQuantity.asObject,
        totalWithTax.asObject,
        updatedAt.asObject,
      ]);

  static SortOrder? _getCode(OrderSortParameter root) => root.code;

  static OrderSortParameter _setCode(
    OrderSortParameter root,
    SortOrder? value,
  ) => root.copyWith(code: value);

  static SortOrder? _getCreatedAt(OrderSortParameter root) => root.createdAt;

  static OrderSortParameter _setCreatedAt(
    OrderSortParameter root,
    SortOrder? value,
  ) => root.copyWith(createdAt: value);

  static SortOrder? _getId(OrderSortParameter root) => root.id;

  static OrderSortParameter _setId(OrderSortParameter root, SortOrder? value) =>
      root.copyWith(id: value);

  static SortOrder? _getOrderPlacedAt(OrderSortParameter root) =>
      root.orderPlacedAt;

  static OrderSortParameter _setOrderPlacedAt(
    OrderSortParameter root,
    SortOrder? value,
  ) => root.copyWith(orderPlacedAt: value);

  static SortOrder? _getShipping(OrderSortParameter root) => root.shipping;

  static OrderSortParameter _setShipping(
    OrderSortParameter root,
    SortOrder? value,
  ) => root.copyWith(shipping: value);

  static SortOrder? _getShippingWithTax(OrderSortParameter root) =>
      root.shippingWithTax;

  static OrderSortParameter _setShippingWithTax(
    OrderSortParameter root,
    SortOrder? value,
  ) => root.copyWith(shippingWithTax: value);

  static SortOrder? _getState(OrderSortParameter root) => root.state;

  static OrderSortParameter _setState(
    OrderSortParameter root,
    SortOrder? value,
  ) => root.copyWith(state: value);

  static SortOrder? _getSubTotal(OrderSortParameter root) => root.subTotal;

  static OrderSortParameter _setSubTotal(
    OrderSortParameter root,
    SortOrder? value,
  ) => root.copyWith(subTotal: value);

  static SortOrder? _getSubTotalWithTax(OrderSortParameter root) =>
      root.subTotalWithTax;

  static OrderSortParameter _setSubTotalWithTax(
    OrderSortParameter root,
    SortOrder? value,
  ) => root.copyWith(subTotalWithTax: value);

  static SortOrder? _getTotal(OrderSortParameter root) => root.total;

  static OrderSortParameter _setTotal(
    OrderSortParameter root,
    SortOrder? value,
  ) => root.copyWith(total: value);

  static SortOrder? _getTotalQuantity(OrderSortParameter root) =>
      root.totalQuantity;

  static OrderSortParameter _setTotalQuantity(
    OrderSortParameter root,
    SortOrder? value,
  ) => root.copyWith(totalQuantity: value);

  static SortOrder? _getTotalWithTax(OrderSortParameter root) =>
      root.totalWithTax;

  static OrderSortParameter _setTotalWithTax(
    OrderSortParameter root,
    SortOrder? value,
  ) => root.copyWith(totalWithTax: value);

  static SortOrder? _getUpdatedAt(OrderSortParameter root) => root.updatedAt;

  static OrderSortParameter _setUpdatedAt(
    OrderSortParameter root,
    SortOrder? value,
  ) => root.copyWith(updatedAt: value);
}

/// The reflection-free value descriptor for [OrderSortParameter] (arrrrny/zorphy#1167).
final class _OrderSortParameterDescriptor
    implements ZorphyValueDescriptor<OrderSortParameter> {
  const _OrderSortParameterDescriptor._();

  String get typeName {
    return 'OrderSortParameter';
  }

  List<Field<OrderSortParameter, Object?>> get fields {
    return [
      Field<OrderSortParameter, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as SortOrder?),
      ),
      Field<OrderSortParameter, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as SortOrder?),
      ),
      Field<OrderSortParameter, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as SortOrder?),
      ),
      Field<OrderSortParameter, Object?>(
        'orderPlacedAt',
        (entity) => entity.orderPlacedAt,
        (entity, value) => entity.copyWith(orderPlacedAt: value as SortOrder?),
      ),
      Field<OrderSortParameter, Object?>(
        'shipping',
        (entity) => entity.shipping,
        (entity, value) => entity.copyWith(shipping: value as SortOrder?),
      ),
      Field<OrderSortParameter, Object?>(
        'shippingWithTax',
        (entity) => entity.shippingWithTax,
        (entity, value) =>
            entity.copyWith(shippingWithTax: value as SortOrder?),
      ),
      Field<OrderSortParameter, Object?>(
        'state',
        (entity) => entity.state,
        (entity, value) => entity.copyWith(state: value as SortOrder?),
      ),
      Field<OrderSortParameter, Object?>(
        'subTotal',
        (entity) => entity.subTotal,
        (entity, value) => entity.copyWith(subTotal: value as SortOrder?),
      ),
      Field<OrderSortParameter, Object?>(
        'subTotalWithTax',
        (entity) => entity.subTotalWithTax,
        (entity, value) =>
            entity.copyWith(subTotalWithTax: value as SortOrder?),
      ),
      Field<OrderSortParameter, Object?>(
        'total',
        (entity) => entity.total,
        (entity, value) => entity.copyWith(total: value as SortOrder?),
      ),
      Field<OrderSortParameter, Object?>(
        'totalQuantity',
        (entity) => entity.totalQuantity,
        (entity, value) => entity.copyWith(totalQuantity: value as SortOrder?),
      ),
      Field<OrderSortParameter, Object?>(
        'totalWithTax',
        (entity) => entity.totalWithTax,
        (entity, value) => entity.copyWith(totalWithTax: value as SortOrder?),
      ),
      Field<OrderSortParameter, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as SortOrder?),
      ),
    ];
  }

  Map<String, Object?> toWire(OrderSortParameter entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<OrderSortParameter> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return OrderSortParameter.fromWire(raw, mode: mode);
  }

  Field<OrderSortParameter, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}
