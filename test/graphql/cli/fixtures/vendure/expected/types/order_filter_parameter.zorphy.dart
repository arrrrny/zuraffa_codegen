// dart format width=80
part of 'order_filter_parameter.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class OrderFilterParameter
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const OrderFilterParameter.fromTrusted({
    this.active,
    this.code,
    this.createdAt,
    this.currencyCode,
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
    this.type,
    this.updatedAt,
  });

  final BooleanOperators? active;

  final StringOperators? code;

  final DateOperators? createdAt;

  final StringOperators? currencyCode;

  final IDOperators? id;

  final DateOperators? orderPlacedAt;

  final NumberOperators? shipping;

  final NumberOperators? shippingWithTax;

  final StringOperators? state;

  final NumberOperators? subTotal;

  final NumberOperators? subTotalWithTax;

  final NumberOperators? total;

  final NumberOperators? totalQuantity;

  final NumberOperators? totalWithTax;

  final StringOperators? type;

  final DateOperators? updatedAt;

  static const OrderFilterParameterLenses lenses = OrderFilterParameterLenses();

  static const ZorphyValueDescriptor<OrderFilterParameter> descriptor =
      _OrderFilterParameterDescriptor._();

  static const String activePointer = '/active';

  static const String codePointer = '/code';

  static const String createdAtPointer = '/createdAt';

  static const String currencyCodePointer = '/currencyCode';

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

  static const String typePointer = '/type';

  static const String updatedAtPointer = '/updatedAt';

  OrderFilterParameterCopyWith get copyWith =>
      _OrderFilterParameterCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is OrderFilterParameter &&
        this.active == other.active &&
        this.code == other.code &&
        this.createdAt == other.createdAt &&
        this.currencyCode == other.currencyCode &&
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
        this.type == other.type &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([
    active,
    code,
    createdAt,
    currencyCode,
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
    type,
    updatedAt,
  ]);

  @override
  String toString() =>
      'OrderFilterParameter(active: ${active}, code: ${code}, createdAt: ${createdAt}, currencyCode: ${currencyCode}, id: ${id}, orderPlacedAt: ${orderPlacedAt}, shipping: ${shipping}, shippingWithTax: ${shippingWithTax}, state: ${state}, subTotal: ${subTotal}, subTotalWithTax: ${subTotalWithTax}, total: ${total}, totalQuantity: ${totalQuantity}, totalWithTax: ${totalWithTax}, type: ${type}, updatedAt: ${updatedAt})';

  static ZorphyBoundaryResult<OrderFilterParameter> fromWire(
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
      return BoundaryErr<OrderFilterParameter>(
        targetType: 'OrderFilterParameter',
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
          'active',
          'code',
          'createdAt',
          'currencyCode',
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
          'type',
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
    final Object? raw_active = rawMap['active'];
    BooleanOperators? _active;
    if (raw_active != null) {
      final map_active = _boundaryObject(raw_active, activePointer, violations);
      if (map_active != null) {
        BooleanOperators.fromWire(
          map_active,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _active = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, activePointer),
          ),
        );
      }
    }
    final Object? raw_code = rawMap['code'];
    StringOperators? _code;
    if (raw_code != null) {
      final map_code = _boundaryObject(raw_code, codePointer, violations);
      if (map_code != null) {
        StringOperators.fromWire(
          map_code,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _code = value;
          },
          (error) =>
              violations.addAll(_boundaryPrefix(error.violations, codePointer)),
        );
      }
    }
    final Object? raw_createdAt = rawMap['createdAt'];
    DateOperators? _createdAt;
    if (raw_createdAt != null) {
      final map_createdAt = _boundaryObject(
        raw_createdAt,
        createdAtPointer,
        violations,
      );
      if (map_createdAt != null) {
        DateOperators.fromWire(
          map_createdAt,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _createdAt = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, createdAtPointer),
          ),
        );
      }
    }
    final Object? raw_currencyCode = rawMap['currencyCode'];
    StringOperators? _currencyCode;
    if (raw_currencyCode != null) {
      final map_currencyCode = _boundaryObject(
        raw_currencyCode,
        currencyCodePointer,
        violations,
      );
      if (map_currencyCode != null) {
        StringOperators.fromWire(
          map_currencyCode,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _currencyCode = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, currencyCodePointer),
          ),
        );
      }
    }
    final Object? raw_id = rawMap['id'];
    IDOperators? _id;
    if (raw_id != null) {
      final map_id = _boundaryObject(raw_id, idPointer, violations);
      if (map_id != null) {
        IDOperators.fromWire(
          map_id,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _id = value;
          },
          (error) =>
              violations.addAll(_boundaryPrefix(error.violations, idPointer)),
        );
      }
    }
    final Object? raw_orderPlacedAt = rawMap['orderPlacedAt'];
    DateOperators? _orderPlacedAt;
    if (raw_orderPlacedAt != null) {
      final map_orderPlacedAt = _boundaryObject(
        raw_orderPlacedAt,
        orderPlacedAtPointer,
        violations,
      );
      if (map_orderPlacedAt != null) {
        DateOperators.fromWire(
          map_orderPlacedAt,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _orderPlacedAt = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, orderPlacedAtPointer),
          ),
        );
      }
    }
    final Object? raw_shipping = rawMap['shipping'];
    NumberOperators? _shipping;
    if (raw_shipping != null) {
      final map_shipping = _boundaryObject(
        raw_shipping,
        shippingPointer,
        violations,
      );
      if (map_shipping != null) {
        NumberOperators.fromWire(
          map_shipping,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _shipping = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, shippingPointer),
          ),
        );
      }
    }
    final Object? raw_shippingWithTax = rawMap['shippingWithTax'];
    NumberOperators? _shippingWithTax;
    if (raw_shippingWithTax != null) {
      final map_shippingWithTax = _boundaryObject(
        raw_shippingWithTax,
        shippingWithTaxPointer,
        violations,
      );
      if (map_shippingWithTax != null) {
        NumberOperators.fromWire(
          map_shippingWithTax,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _shippingWithTax = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, shippingWithTaxPointer),
          ),
        );
      }
    }
    final Object? raw_state = rawMap['state'];
    StringOperators? _state;
    if (raw_state != null) {
      final map_state = _boundaryObject(raw_state, statePointer, violations);
      if (map_state != null) {
        StringOperators.fromWire(
          map_state,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _state = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, statePointer),
          ),
        );
      }
    }
    final Object? raw_subTotal = rawMap['subTotal'];
    NumberOperators? _subTotal;
    if (raw_subTotal != null) {
      final map_subTotal = _boundaryObject(
        raw_subTotal,
        subTotalPointer,
        violations,
      );
      if (map_subTotal != null) {
        NumberOperators.fromWire(
          map_subTotal,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _subTotal = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, subTotalPointer),
          ),
        );
      }
    }
    final Object? raw_subTotalWithTax = rawMap['subTotalWithTax'];
    NumberOperators? _subTotalWithTax;
    if (raw_subTotalWithTax != null) {
      final map_subTotalWithTax = _boundaryObject(
        raw_subTotalWithTax,
        subTotalWithTaxPointer,
        violations,
      );
      if (map_subTotalWithTax != null) {
        NumberOperators.fromWire(
          map_subTotalWithTax,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _subTotalWithTax = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, subTotalWithTaxPointer),
          ),
        );
      }
    }
    final Object? raw_total = rawMap['total'];
    NumberOperators? _total;
    if (raw_total != null) {
      final map_total = _boundaryObject(raw_total, totalPointer, violations);
      if (map_total != null) {
        NumberOperators.fromWire(
          map_total,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _total = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, totalPointer),
          ),
        );
      }
    }
    final Object? raw_totalQuantity = rawMap['totalQuantity'];
    NumberOperators? _totalQuantity;
    if (raw_totalQuantity != null) {
      final map_totalQuantity = _boundaryObject(
        raw_totalQuantity,
        totalQuantityPointer,
        violations,
      );
      if (map_totalQuantity != null) {
        NumberOperators.fromWire(
          map_totalQuantity,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _totalQuantity = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, totalQuantityPointer),
          ),
        );
      }
    }
    final Object? raw_totalWithTax = rawMap['totalWithTax'];
    NumberOperators? _totalWithTax;
    if (raw_totalWithTax != null) {
      final map_totalWithTax = _boundaryObject(
        raw_totalWithTax,
        totalWithTaxPointer,
        violations,
      );
      if (map_totalWithTax != null) {
        NumberOperators.fromWire(
          map_totalWithTax,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _totalWithTax = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, totalWithTaxPointer),
          ),
        );
      }
    }
    final Object? raw_type = rawMap['type'];
    StringOperators? _type;
    if (raw_type != null) {
      final map_type = _boundaryObject(raw_type, typePointer, violations);
      if (map_type != null) {
        StringOperators.fromWire(
          map_type,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _type = value;
          },
          (error) =>
              violations.addAll(_boundaryPrefix(error.violations, typePointer)),
        );
      }
    }
    final Object? raw_updatedAt = rawMap['updatedAt'];
    DateOperators? _updatedAt;
    if (raw_updatedAt != null) {
      final map_updatedAt = _boundaryObject(
        raw_updatedAt,
        updatedAtPointer,
        violations,
      );
      if (map_updatedAt != null) {
        DateOperators.fromWire(
          map_updatedAt,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _updatedAt = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, updatedAtPointer),
          ),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<OrderFilterParameter>(
        targetType: 'OrderFilterParameter',
        violations: violations,
      );
    }
    return BoundaryOk<OrderFilterParameter>(
      OrderFilterParameter.fromTrusted(
        active: _active,
        code: _code,
        createdAt: _createdAt,
        currencyCode: _currencyCode,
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
        type: _type,
        updatedAt: _updatedAt,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding OrderFilterParameter',
      );
    }
    final map = <String, Object?>{};
    final _active = this.active;
    if (_active != null) {
      map['active'] = _active.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _code = this.code;
    if (_code != null) {
      map['code'] = _code.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _createdAt = this.createdAt;
    if (_createdAt != null) {
      map['createdAt'] = _createdAt.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    final _currencyCode = this.currencyCode;
    if (_currencyCode != null) {
      map['currencyCode'] = _currencyCode.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _orderPlacedAt = this.orderPlacedAt;
    if (_orderPlacedAt != null) {
      map['orderPlacedAt'] = _orderPlacedAt.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    final _shipping = this.shipping;
    if (_shipping != null) {
      map['shipping'] = _shipping.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _shippingWithTax = this.shippingWithTax;
    if (_shippingWithTax != null) {
      map['shippingWithTax'] = _shippingWithTax.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    final _state = this.state;
    if (_state != null) {
      map['state'] = _state.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _subTotal = this.subTotal;
    if (_subTotal != null) {
      map['subTotal'] = _subTotal.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _subTotalWithTax = this.subTotalWithTax;
    if (_subTotalWithTax != null) {
      map['subTotalWithTax'] = _subTotalWithTax.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    final _total = this.total;
    if (_total != null) {
      map['total'] = _total.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _totalQuantity = this.totalQuantity;
    if (_totalQuantity != null) {
      map['totalQuantity'] = _totalQuantity.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    final _totalWithTax = this.totalWithTax;
    if (_totalWithTax != null) {
      map['totalWithTax'] = _totalWithTax.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    final _type = this.type;
    if (_type != null) {
      map['type'] = _type.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _updatedAt = this.updatedAt;
    if (_updatedAt != null) {
      map['updatedAt'] = _updatedAt.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    return map;
  }

  static ZorphyBoundaryResult<OrderFilterParameter> fromJson(
    Map<String, dynamic> json,
  ) {
    return OrderFilterParameter.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [OrderFilterParameter].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<OrderFilterParameter, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      activePointer => ZorphyLens<OrderFilterParameter, Object?>(
        path: activePointer,
        get: (root) => root.active,
        set: (root, value) => root.copyWith(active: value as BooleanOperators?),
      ),
      codePointer => ZorphyLens<OrderFilterParameter, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as StringOperators?),
      ),
      createdAtPointer => ZorphyLens<OrderFilterParameter, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateOperators?),
      ),
      currencyCodePointer => ZorphyLens<OrderFilterParameter, Object?>(
        path: currencyCodePointer,
        get: (root) => root.currencyCode,
        set: (root, value) =>
            root.copyWith(currencyCode: value as StringOperators?),
      ),
      idPointer => ZorphyLens<OrderFilterParameter, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as IDOperators?),
      ),
      orderPlacedAtPointer => ZorphyLens<OrderFilterParameter, Object?>(
        path: orderPlacedAtPointer,
        get: (root) => root.orderPlacedAt,
        set: (root, value) =>
            root.copyWith(orderPlacedAt: value as DateOperators?),
      ),
      shippingPointer => ZorphyLens<OrderFilterParameter, Object?>(
        path: shippingPointer,
        get: (root) => root.shipping,
        set: (root, value) =>
            root.copyWith(shipping: value as NumberOperators?),
      ),
      shippingWithTaxPointer => ZorphyLens<OrderFilterParameter, Object?>(
        path: shippingWithTaxPointer,
        get: (root) => root.shippingWithTax,
        set: (root, value) =>
            root.copyWith(shippingWithTax: value as NumberOperators?),
      ),
      statePointer => ZorphyLens<OrderFilterParameter, Object?>(
        path: statePointer,
        get: (root) => root.state,
        set: (root, value) => root.copyWith(state: value as StringOperators?),
      ),
      subTotalPointer => ZorphyLens<OrderFilterParameter, Object?>(
        path: subTotalPointer,
        get: (root) => root.subTotal,
        set: (root, value) =>
            root.copyWith(subTotal: value as NumberOperators?),
      ),
      subTotalWithTaxPointer => ZorphyLens<OrderFilterParameter, Object?>(
        path: subTotalWithTaxPointer,
        get: (root) => root.subTotalWithTax,
        set: (root, value) =>
            root.copyWith(subTotalWithTax: value as NumberOperators?),
      ),
      totalPointer => ZorphyLens<OrderFilterParameter, Object?>(
        path: totalPointer,
        get: (root) => root.total,
        set: (root, value) => root.copyWith(total: value as NumberOperators?),
      ),
      totalQuantityPointer => ZorphyLens<OrderFilterParameter, Object?>(
        path: totalQuantityPointer,
        get: (root) => root.totalQuantity,
        set: (root, value) =>
            root.copyWith(totalQuantity: value as NumberOperators?),
      ),
      totalWithTaxPointer => ZorphyLens<OrderFilterParameter, Object?>(
        path: totalWithTaxPointer,
        get: (root) => root.totalWithTax,
        set: (root, value) =>
            root.copyWith(totalWithTax: value as NumberOperators?),
      ),
      typePointer => ZorphyLens<OrderFilterParameter, Object?>(
        path: typePointer,
        get: (root) => root.type,
        set: (root, value) => root.copyWith(type: value as StringOperators?),
      ),
      updatedAtPointer => ZorphyLens<OrderFilterParameter, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateOperators?),
      ),
      _ => null,
    };
  }
}

abstract interface class OrderFilterParameterCopyWith {
  OrderFilterParameter call({
    Object? active = _sentinel,
    Object? code = _sentinel,
    Object? createdAt = _sentinel,
    Object? currencyCode = _sentinel,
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
    Object? type = _sentinel,
    Object? updatedAt = _sentinel,
  });
}

final class _OrderFilterParameterCopyWith
    implements OrderFilterParameterCopyWith {
  const _OrderFilterParameterCopyWith(this._value);

  final OrderFilterParameter _value;

  @override
  OrderFilterParameter call({
    Object? active = _sentinel,
    Object? code = _sentinel,
    Object? createdAt = _sentinel,
    Object? currencyCode = _sentinel,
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
    Object? type = _sentinel,
    Object? updatedAt = _sentinel,
  }) {
    _value;
    return OrderFilterParameter.fromTrusted(
      active: _zorphyCopyWithIdentical(active, _sentinel)
          ? _value.active
          : active as BooleanOperators?,
      code: _zorphyCopyWithIdentical(code, _sentinel)
          ? _value.code
          : code as StringOperators?,
      createdAt: _zorphyCopyWithIdentical(createdAt, _sentinel)
          ? _value.createdAt
          : createdAt as DateOperators?,
      currencyCode: _zorphyCopyWithIdentical(currencyCode, _sentinel)
          ? _value.currencyCode
          : currencyCode as StringOperators?,
      id: _zorphyCopyWithIdentical(id, _sentinel)
          ? _value.id
          : id as IDOperators?,
      orderPlacedAt: _zorphyCopyWithIdentical(orderPlacedAt, _sentinel)
          ? _value.orderPlacedAt
          : orderPlacedAt as DateOperators?,
      shipping: _zorphyCopyWithIdentical(shipping, _sentinel)
          ? _value.shipping
          : shipping as NumberOperators?,
      shippingWithTax: _zorphyCopyWithIdentical(shippingWithTax, _sentinel)
          ? _value.shippingWithTax
          : shippingWithTax as NumberOperators?,
      state: _zorphyCopyWithIdentical(state, _sentinel)
          ? _value.state
          : state as StringOperators?,
      subTotal: _zorphyCopyWithIdentical(subTotal, _sentinel)
          ? _value.subTotal
          : subTotal as NumberOperators?,
      subTotalWithTax: _zorphyCopyWithIdentical(subTotalWithTax, _sentinel)
          ? _value.subTotalWithTax
          : subTotalWithTax as NumberOperators?,
      total: _zorphyCopyWithIdentical(total, _sentinel)
          ? _value.total
          : total as NumberOperators?,
      totalQuantity: _zorphyCopyWithIdentical(totalQuantity, _sentinel)
          ? _value.totalQuantity
          : totalQuantity as NumberOperators?,
      totalWithTax: _zorphyCopyWithIdentical(totalWithTax, _sentinel)
          ? _value.totalWithTax
          : totalWithTax as NumberOperators?,
      type: _zorphyCopyWithIdentical(type, _sentinel)
          ? _value.type
          : type as StringOperators?,
      updatedAt: _zorphyCopyWithIdentical(updatedAt, _sentinel)
          ? _value.updatedAt
          : updatedAt as DateOperators?,
    );
  }
}

class OrderFilterParameterMockData {
  OrderFilterParameterMockData._();

  static OrderFilterParameter single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'OrderFilterParameterMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return OrderFilterParameter.fromTrusted(
      active: BooleanOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      code: StringOperatorsMockData.maybeSingle(seed: seed, depth: depth + 1),
      createdAt: DateOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      currencyCode: StringOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      id: IDOperatorsMockData.maybeSingle(seed: seed, depth: depth + 1),
      orderPlacedAt: DateOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      shipping: NumberOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      shippingWithTax: NumberOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      state: StringOperatorsMockData.maybeSingle(seed: seed, depth: depth + 1),
      subTotal: NumberOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      subTotalWithTax: NumberOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      total: NumberOperatorsMockData.maybeSingle(seed: seed, depth: depth + 1),
      totalQuantity: NumberOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      totalWithTax: NumberOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      type: StringOperatorsMockData.maybeSingle(seed: seed, depth: depth + 1),
      updatedAt: DateOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static OrderFilterParameter? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<OrderFilterParameter> list({int count = 10}) {
    return List<OrderFilterParameter>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class OrderFilterParameterWireFixtures {
  OrderFilterParameterWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return OrderFilterParameterMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final maps = <Map<String, Object?>>[];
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

/// Typed lenses over [OrderFilterParameter] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `OrderFilterParameter.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class OrderFilterParameterLenses {
  const OrderFilterParameterLenses();

  ZorphyLens<OrderFilterParameter, BooleanOperators?> get active =>
      const ZorphyLens<OrderFilterParameter, BooleanOperators?>(
        path: OrderFilterParameter.activePointer,
        get: _getActive,
        set: _setActive,
      );

  static BooleanOperators? _getActive(OrderFilterParameter root) => root.active;

  static OrderFilterParameter _setActive(
    OrderFilterParameter root,
    BooleanOperators? value,
  ) => root.copyWith(active: value);

  ZorphyLens<OrderFilterParameter, StringOperators?> get code =>
      const ZorphyLens<OrderFilterParameter, StringOperators?>(
        path: OrderFilterParameter.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static StringOperators? _getCode(OrderFilterParameter root) => root.code;

  static OrderFilterParameter _setCode(
    OrderFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(code: value);

  ZorphyLens<OrderFilterParameter, DateOperators?> get createdAt =>
      const ZorphyLens<OrderFilterParameter, DateOperators?>(
        path: OrderFilterParameter.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateOperators? _getCreatedAt(OrderFilterParameter root) =>
      root.createdAt;

  static OrderFilterParameter _setCreatedAt(
    OrderFilterParameter root,
    DateOperators? value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<OrderFilterParameter, StringOperators?> get currencyCode =>
      const ZorphyLens<OrderFilterParameter, StringOperators?>(
        path: OrderFilterParameter.currencyCodePointer,
        get: _getCurrencyCode,
        set: _setCurrencyCode,
      );

  static StringOperators? _getCurrencyCode(OrderFilterParameter root) =>
      root.currencyCode;

  static OrderFilterParameter _setCurrencyCode(
    OrderFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(currencyCode: value);

  ZorphyLens<OrderFilterParameter, IDOperators?> get id =>
      const ZorphyLens<OrderFilterParameter, IDOperators?>(
        path: OrderFilterParameter.idPointer,
        get: _getId,
        set: _setId,
      );

  static IDOperators? _getId(OrderFilterParameter root) => root.id;

  static OrderFilterParameter _setId(
    OrderFilterParameter root,
    IDOperators? value,
  ) => root.copyWith(id: value);

  ZorphyLens<OrderFilterParameter, DateOperators?> get orderPlacedAt =>
      const ZorphyLens<OrderFilterParameter, DateOperators?>(
        path: OrderFilterParameter.orderPlacedAtPointer,
        get: _getOrderPlacedAt,
        set: _setOrderPlacedAt,
      );

  static DateOperators? _getOrderPlacedAt(OrderFilterParameter root) =>
      root.orderPlacedAt;

  static OrderFilterParameter _setOrderPlacedAt(
    OrderFilterParameter root,
    DateOperators? value,
  ) => root.copyWith(orderPlacedAt: value);

  ZorphyLens<OrderFilterParameter, NumberOperators?> get shipping =>
      const ZorphyLens<OrderFilterParameter, NumberOperators?>(
        path: OrderFilterParameter.shippingPointer,
        get: _getShipping,
        set: _setShipping,
      );

  static NumberOperators? _getShipping(OrderFilterParameter root) =>
      root.shipping;

  static OrderFilterParameter _setShipping(
    OrderFilterParameter root,
    NumberOperators? value,
  ) => root.copyWith(shipping: value);

  ZorphyLens<OrderFilterParameter, NumberOperators?> get shippingWithTax =>
      const ZorphyLens<OrderFilterParameter, NumberOperators?>(
        path: OrderFilterParameter.shippingWithTaxPointer,
        get: _getShippingWithTax,
        set: _setShippingWithTax,
      );

  static NumberOperators? _getShippingWithTax(OrderFilterParameter root) =>
      root.shippingWithTax;

  static OrderFilterParameter _setShippingWithTax(
    OrderFilterParameter root,
    NumberOperators? value,
  ) => root.copyWith(shippingWithTax: value);

  ZorphyLens<OrderFilterParameter, StringOperators?> get state =>
      const ZorphyLens<OrderFilterParameter, StringOperators?>(
        path: OrderFilterParameter.statePointer,
        get: _getState,
        set: _setState,
      );

  static StringOperators? _getState(OrderFilterParameter root) => root.state;

  static OrderFilterParameter _setState(
    OrderFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(state: value);

  ZorphyLens<OrderFilterParameter, NumberOperators?> get subTotal =>
      const ZorphyLens<OrderFilterParameter, NumberOperators?>(
        path: OrderFilterParameter.subTotalPointer,
        get: _getSubTotal,
        set: _setSubTotal,
      );

  static NumberOperators? _getSubTotal(OrderFilterParameter root) =>
      root.subTotal;

  static OrderFilterParameter _setSubTotal(
    OrderFilterParameter root,
    NumberOperators? value,
  ) => root.copyWith(subTotal: value);

  ZorphyLens<OrderFilterParameter, NumberOperators?> get subTotalWithTax =>
      const ZorphyLens<OrderFilterParameter, NumberOperators?>(
        path: OrderFilterParameter.subTotalWithTaxPointer,
        get: _getSubTotalWithTax,
        set: _setSubTotalWithTax,
      );

  static NumberOperators? _getSubTotalWithTax(OrderFilterParameter root) =>
      root.subTotalWithTax;

  static OrderFilterParameter _setSubTotalWithTax(
    OrderFilterParameter root,
    NumberOperators? value,
  ) => root.copyWith(subTotalWithTax: value);

  ZorphyLens<OrderFilterParameter, NumberOperators?> get total =>
      const ZorphyLens<OrderFilterParameter, NumberOperators?>(
        path: OrderFilterParameter.totalPointer,
        get: _getTotal,
        set: _setTotal,
      );

  static NumberOperators? _getTotal(OrderFilterParameter root) => root.total;

  static OrderFilterParameter _setTotal(
    OrderFilterParameter root,
    NumberOperators? value,
  ) => root.copyWith(total: value);

  ZorphyLens<OrderFilterParameter, NumberOperators?> get totalQuantity =>
      const ZorphyLens<OrderFilterParameter, NumberOperators?>(
        path: OrderFilterParameter.totalQuantityPointer,
        get: _getTotalQuantity,
        set: _setTotalQuantity,
      );

  static NumberOperators? _getTotalQuantity(OrderFilterParameter root) =>
      root.totalQuantity;

  static OrderFilterParameter _setTotalQuantity(
    OrderFilterParameter root,
    NumberOperators? value,
  ) => root.copyWith(totalQuantity: value);

  ZorphyLens<OrderFilterParameter, NumberOperators?> get totalWithTax =>
      const ZorphyLens<OrderFilterParameter, NumberOperators?>(
        path: OrderFilterParameter.totalWithTaxPointer,
        get: _getTotalWithTax,
        set: _setTotalWithTax,
      );

  static NumberOperators? _getTotalWithTax(OrderFilterParameter root) =>
      root.totalWithTax;

  static OrderFilterParameter _setTotalWithTax(
    OrderFilterParameter root,
    NumberOperators? value,
  ) => root.copyWith(totalWithTax: value);

  ZorphyLens<OrderFilterParameter, StringOperators?> get type =>
      const ZorphyLens<OrderFilterParameter, StringOperators?>(
        path: OrderFilterParameter.typePointer,
        get: _getType,
        set: _setType,
      );

  static StringOperators? _getType(OrderFilterParameter root) => root.type;

  static OrderFilterParameter _setType(
    OrderFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(type: value);

  ZorphyLens<OrderFilterParameter, DateOperators?> get updatedAt =>
      const ZorphyLens<OrderFilterParameter, DateOperators?>(
        path: OrderFilterParameter.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateOperators? _getUpdatedAt(OrderFilterParameter root) =>
      root.updatedAt;

  static OrderFilterParameter _setUpdatedAt(
    OrderFilterParameter root,
    DateOperators? value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [OrderFilterParameter] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `OrderFilterParameterFields.all`.
abstract final class OrderFilterParameterFields {
  static const ZorphyField<OrderFilterParameter, BooleanOperators?> active =
      ZorphyField<OrderFilterParameter, BooleanOperators?>(
        name: 'active',
        jsonKey: 'active',
        pointer: OrderFilterParameter.activePointer,
        get: _getActive,
        set: _setActive,
      );

  static const ZorphyField<OrderFilterParameter, StringOperators?> code =
      ZorphyField<OrderFilterParameter, StringOperators?>(
        name: 'code',
        jsonKey: 'code',
        pointer: OrderFilterParameter.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static const ZorphyField<OrderFilterParameter, DateOperators?> createdAt =
      ZorphyField<OrderFilterParameter, DateOperators?>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: OrderFilterParameter.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<OrderFilterParameter, StringOperators?>
  currencyCode = ZorphyField<OrderFilterParameter, StringOperators?>(
    name: 'currencyCode',
    jsonKey: 'currencyCode',
    pointer: OrderFilterParameter.currencyCodePointer,
    get: _getCurrencyCode,
    set: _setCurrencyCode,
  );

  static const ZorphyField<OrderFilterParameter, IDOperators?> id =
      ZorphyField<OrderFilterParameter, IDOperators?>(
        name: 'id',
        jsonKey: 'id',
        pointer: OrderFilterParameter.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<OrderFilterParameter, DateOperators?> orderPlacedAt =
      ZorphyField<OrderFilterParameter, DateOperators?>(
        name: 'orderPlacedAt',
        jsonKey: 'orderPlacedAt',
        pointer: OrderFilterParameter.orderPlacedAtPointer,
        get: _getOrderPlacedAt,
        set: _setOrderPlacedAt,
      );

  static const ZorphyField<OrderFilterParameter, NumberOperators?> shipping =
      ZorphyField<OrderFilterParameter, NumberOperators?>(
        name: 'shipping',
        jsonKey: 'shipping',
        pointer: OrderFilterParameter.shippingPointer,
        get: _getShipping,
        set: _setShipping,
      );

  static const ZorphyField<OrderFilterParameter, NumberOperators?>
  shippingWithTax = ZorphyField<OrderFilterParameter, NumberOperators?>(
    name: 'shippingWithTax',
    jsonKey: 'shippingWithTax',
    pointer: OrderFilterParameter.shippingWithTaxPointer,
    get: _getShippingWithTax,
    set: _setShippingWithTax,
  );

  static const ZorphyField<OrderFilterParameter, StringOperators?> state =
      ZorphyField<OrderFilterParameter, StringOperators?>(
        name: 'state',
        jsonKey: 'state',
        pointer: OrderFilterParameter.statePointer,
        get: _getState,
        set: _setState,
      );

  static const ZorphyField<OrderFilterParameter, NumberOperators?> subTotal =
      ZorphyField<OrderFilterParameter, NumberOperators?>(
        name: 'subTotal',
        jsonKey: 'subTotal',
        pointer: OrderFilterParameter.subTotalPointer,
        get: _getSubTotal,
        set: _setSubTotal,
      );

  static const ZorphyField<OrderFilterParameter, NumberOperators?>
  subTotalWithTax = ZorphyField<OrderFilterParameter, NumberOperators?>(
    name: 'subTotalWithTax',
    jsonKey: 'subTotalWithTax',
    pointer: OrderFilterParameter.subTotalWithTaxPointer,
    get: _getSubTotalWithTax,
    set: _setSubTotalWithTax,
  );

  static const ZorphyField<OrderFilterParameter, NumberOperators?> total =
      ZorphyField<OrderFilterParameter, NumberOperators?>(
        name: 'total',
        jsonKey: 'total',
        pointer: OrderFilterParameter.totalPointer,
        get: _getTotal,
        set: _setTotal,
      );

  static const ZorphyField<OrderFilterParameter, NumberOperators?>
  totalQuantity = ZorphyField<OrderFilterParameter, NumberOperators?>(
    name: 'totalQuantity',
    jsonKey: 'totalQuantity',
    pointer: OrderFilterParameter.totalQuantityPointer,
    get: _getTotalQuantity,
    set: _setTotalQuantity,
  );

  static const ZorphyField<OrderFilterParameter, NumberOperators?>
  totalWithTax = ZorphyField<OrderFilterParameter, NumberOperators?>(
    name: 'totalWithTax',
    jsonKey: 'totalWithTax',
    pointer: OrderFilterParameter.totalWithTaxPointer,
    get: _getTotalWithTax,
    set: _setTotalWithTax,
  );

  static const ZorphyField<OrderFilterParameter, StringOperators?> type =
      ZorphyField<OrderFilterParameter, StringOperators?>(
        name: 'type',
        jsonKey: 'type',
        pointer: OrderFilterParameter.typePointer,
        get: _getType,
        set: _setType,
      );

  static const ZorphyField<OrderFilterParameter, DateOperators?> updatedAt =
      ZorphyField<OrderFilterParameter, DateOperators?>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: OrderFilterParameter.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<OrderFilterParameter, Object?>> all =
      List.unmodifiable([
        active.asObject,
        code.asObject,
        createdAt.asObject,
        currencyCode.asObject,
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
        type.asObject,
        updatedAt.asObject,
      ]);

  static BooleanOperators? _getActive(OrderFilterParameter root) => root.active;

  static OrderFilterParameter _setActive(
    OrderFilterParameter root,
    BooleanOperators? value,
  ) => root.copyWith(active: value);

  static StringOperators? _getCode(OrderFilterParameter root) => root.code;

  static OrderFilterParameter _setCode(
    OrderFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(code: value);

  static DateOperators? _getCreatedAt(OrderFilterParameter root) =>
      root.createdAt;

  static OrderFilterParameter _setCreatedAt(
    OrderFilterParameter root,
    DateOperators? value,
  ) => root.copyWith(createdAt: value);

  static StringOperators? _getCurrencyCode(OrderFilterParameter root) =>
      root.currencyCode;

  static OrderFilterParameter _setCurrencyCode(
    OrderFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(currencyCode: value);

  static IDOperators? _getId(OrderFilterParameter root) => root.id;

  static OrderFilterParameter _setId(
    OrderFilterParameter root,
    IDOperators? value,
  ) => root.copyWith(id: value);

  static DateOperators? _getOrderPlacedAt(OrderFilterParameter root) =>
      root.orderPlacedAt;

  static OrderFilterParameter _setOrderPlacedAt(
    OrderFilterParameter root,
    DateOperators? value,
  ) => root.copyWith(orderPlacedAt: value);

  static NumberOperators? _getShipping(OrderFilterParameter root) =>
      root.shipping;

  static OrderFilterParameter _setShipping(
    OrderFilterParameter root,
    NumberOperators? value,
  ) => root.copyWith(shipping: value);

  static NumberOperators? _getShippingWithTax(OrderFilterParameter root) =>
      root.shippingWithTax;

  static OrderFilterParameter _setShippingWithTax(
    OrderFilterParameter root,
    NumberOperators? value,
  ) => root.copyWith(shippingWithTax: value);

  static StringOperators? _getState(OrderFilterParameter root) => root.state;

  static OrderFilterParameter _setState(
    OrderFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(state: value);

  static NumberOperators? _getSubTotal(OrderFilterParameter root) =>
      root.subTotal;

  static OrderFilterParameter _setSubTotal(
    OrderFilterParameter root,
    NumberOperators? value,
  ) => root.copyWith(subTotal: value);

  static NumberOperators? _getSubTotalWithTax(OrderFilterParameter root) =>
      root.subTotalWithTax;

  static OrderFilterParameter _setSubTotalWithTax(
    OrderFilterParameter root,
    NumberOperators? value,
  ) => root.copyWith(subTotalWithTax: value);

  static NumberOperators? _getTotal(OrderFilterParameter root) => root.total;

  static OrderFilterParameter _setTotal(
    OrderFilterParameter root,
    NumberOperators? value,
  ) => root.copyWith(total: value);

  static NumberOperators? _getTotalQuantity(OrderFilterParameter root) =>
      root.totalQuantity;

  static OrderFilterParameter _setTotalQuantity(
    OrderFilterParameter root,
    NumberOperators? value,
  ) => root.copyWith(totalQuantity: value);

  static NumberOperators? _getTotalWithTax(OrderFilterParameter root) =>
      root.totalWithTax;

  static OrderFilterParameter _setTotalWithTax(
    OrderFilterParameter root,
    NumberOperators? value,
  ) => root.copyWith(totalWithTax: value);

  static StringOperators? _getType(OrderFilterParameter root) => root.type;

  static OrderFilterParameter _setType(
    OrderFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(type: value);

  static DateOperators? _getUpdatedAt(OrderFilterParameter root) =>
      root.updatedAt;

  static OrderFilterParameter _setUpdatedAt(
    OrderFilterParameter root,
    DateOperators? value,
  ) => root.copyWith(updatedAt: value);
}

/// The reflection-free value descriptor for [OrderFilterParameter] (arrrrny/zorphy#1167).
final class _OrderFilterParameterDescriptor
    implements ZorphyValueDescriptor<OrderFilterParameter> {
  const _OrderFilterParameterDescriptor._();

  static final List<ZorphyDescriptorField<OrderFilterParameter, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<OrderFilterParameter, Object?>(
      'active',
      (entity) => entity.active,
      (entity, value) => entity.copyWith(active: value as BooleanOperators?),
    )),
    (ZorphyDescriptorField<OrderFilterParameter, Object?>(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as StringOperators?),
    )),
    (ZorphyDescriptorField<OrderFilterParameter, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateOperators?),
    )),
    (ZorphyDescriptorField<OrderFilterParameter, Object?>(
      'currencyCode',
      (entity) => entity.currencyCode,
      (entity, value) =>
          entity.copyWith(currencyCode: value as StringOperators?),
    )),
    (ZorphyDescriptorField<OrderFilterParameter, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as IDOperators?),
    )),
    (ZorphyDescriptorField<OrderFilterParameter, Object?>(
      'orderPlacedAt',
      (entity) => entity.orderPlacedAt,
      (entity, value) =>
          entity.copyWith(orderPlacedAt: value as DateOperators?),
    )),
    (ZorphyDescriptorField<OrderFilterParameter, Object?>(
      'shipping',
      (entity) => entity.shipping,
      (entity, value) => entity.copyWith(shipping: value as NumberOperators?),
    )),
    (ZorphyDescriptorField<OrderFilterParameter, Object?>(
      'shippingWithTax',
      (entity) => entity.shippingWithTax,
      (entity, value) =>
          entity.copyWith(shippingWithTax: value as NumberOperators?),
    )),
    (ZorphyDescriptorField<OrderFilterParameter, Object?>(
      'state',
      (entity) => entity.state,
      (entity, value) => entity.copyWith(state: value as StringOperators?),
    )),
    (ZorphyDescriptorField<OrderFilterParameter, Object?>(
      'subTotal',
      (entity) => entity.subTotal,
      (entity, value) => entity.copyWith(subTotal: value as NumberOperators?),
    )),
    (ZorphyDescriptorField<OrderFilterParameter, Object?>(
      'subTotalWithTax',
      (entity) => entity.subTotalWithTax,
      (entity, value) =>
          entity.copyWith(subTotalWithTax: value as NumberOperators?),
    )),
    (ZorphyDescriptorField<OrderFilterParameter, Object?>(
      'total',
      (entity) => entity.total,
      (entity, value) => entity.copyWith(total: value as NumberOperators?),
    )),
    (ZorphyDescriptorField<OrderFilterParameter, Object?>(
      'totalQuantity',
      (entity) => entity.totalQuantity,
      (entity, value) =>
          entity.copyWith(totalQuantity: value as NumberOperators?),
    )),
    (ZorphyDescriptorField<OrderFilterParameter, Object?>(
      'totalWithTax',
      (entity) => entity.totalWithTax,
      (entity, value) =>
          entity.copyWith(totalWithTax: value as NumberOperators?),
    )),
    (ZorphyDescriptorField<OrderFilterParameter, Object?>(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as StringOperators?),
    )),
    (ZorphyDescriptorField<OrderFilterParameter, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateOperators?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    OrderFilterParameter.activePointer,
    OrderFilterParameter.codePointer,
    OrderFilterParameter.createdAtPointer,
    OrderFilterParameter.currencyCodePointer,
    OrderFilterParameter.idPointer,
    OrderFilterParameter.orderPlacedAtPointer,
    OrderFilterParameter.shippingPointer,
    OrderFilterParameter.shippingWithTaxPointer,
    OrderFilterParameter.statePointer,
    OrderFilterParameter.subTotalPointer,
    OrderFilterParameter.subTotalWithTaxPointer,
    OrderFilterParameter.totalPointer,
    OrderFilterParameter.totalQuantityPointer,
    OrderFilterParameter.totalWithTaxPointer,
    OrderFilterParameter.typePointer,
    OrderFilterParameter.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    OrderFilterParameter.activePointer,
    OrderFilterParameter.codePointer,
    OrderFilterParameter.createdAtPointer,
    OrderFilterParameter.currencyCodePointer,
    OrderFilterParameter.idPointer,
    OrderFilterParameter.orderPlacedAtPointer,
    OrderFilterParameter.shippingPointer,
    OrderFilterParameter.shippingWithTaxPointer,
    OrderFilterParameter.statePointer,
    OrderFilterParameter.subTotalPointer,
    OrderFilterParameter.subTotalWithTaxPointer,
    OrderFilterParameter.totalPointer,
    OrderFilterParameter.totalQuantityPointer,
    OrderFilterParameter.totalWithTaxPointer,
    OrderFilterParameter.typePointer,
    OrderFilterParameter.updatedAtPointer,
  ];

  String get typeName {
    return 'OrderFilterParameter';
  }

  List<ZorphyDescriptorField<OrderFilterParameter, Object?>> get fields {
    return [
      ZorphyDescriptorField<OrderFilterParameter, Object?>(
        'active',
        (entity) => entity.active,
        (entity, value) => entity.copyWith(active: value as BooleanOperators?),
      ),
      ZorphyDescriptorField<OrderFilterParameter, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as StringOperators?),
      ),
      ZorphyDescriptorField<OrderFilterParameter, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateOperators?),
      ),
      ZorphyDescriptorField<OrderFilterParameter, Object?>(
        'currencyCode',
        (entity) => entity.currencyCode,
        (entity, value) =>
            entity.copyWith(currencyCode: value as StringOperators?),
      ),
      ZorphyDescriptorField<OrderFilterParameter, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as IDOperators?),
      ),
      ZorphyDescriptorField<OrderFilterParameter, Object?>(
        'orderPlacedAt',
        (entity) => entity.orderPlacedAt,
        (entity, value) =>
            entity.copyWith(orderPlacedAt: value as DateOperators?),
      ),
      ZorphyDescriptorField<OrderFilterParameter, Object?>(
        'shipping',
        (entity) => entity.shipping,
        (entity, value) => entity.copyWith(shipping: value as NumberOperators?),
      ),
      ZorphyDescriptorField<OrderFilterParameter, Object?>(
        'shippingWithTax',
        (entity) => entity.shippingWithTax,
        (entity, value) =>
            entity.copyWith(shippingWithTax: value as NumberOperators?),
      ),
      ZorphyDescriptorField<OrderFilterParameter, Object?>(
        'state',
        (entity) => entity.state,
        (entity, value) => entity.copyWith(state: value as StringOperators?),
      ),
      ZorphyDescriptorField<OrderFilterParameter, Object?>(
        'subTotal',
        (entity) => entity.subTotal,
        (entity, value) => entity.copyWith(subTotal: value as NumberOperators?),
      ),
      ZorphyDescriptorField<OrderFilterParameter, Object?>(
        'subTotalWithTax',
        (entity) => entity.subTotalWithTax,
        (entity, value) =>
            entity.copyWith(subTotalWithTax: value as NumberOperators?),
      ),
      ZorphyDescriptorField<OrderFilterParameter, Object?>(
        'total',
        (entity) => entity.total,
        (entity, value) => entity.copyWith(total: value as NumberOperators?),
      ),
      ZorphyDescriptorField<OrderFilterParameter, Object?>(
        'totalQuantity',
        (entity) => entity.totalQuantity,
        (entity, value) =>
            entity.copyWith(totalQuantity: value as NumberOperators?),
      ),
      ZorphyDescriptorField<OrderFilterParameter, Object?>(
        'totalWithTax',
        (entity) => entity.totalWithTax,
        (entity, value) =>
            entity.copyWith(totalWithTax: value as NumberOperators?),
      ),
      ZorphyDescriptorField<OrderFilterParameter, Object?>(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as StringOperators?),
      ),
      ZorphyDescriptorField<OrderFilterParameter, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateOperators?),
      ),
    ];
  }

  Map<String, Object?> toWire(OrderFilterParameter entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<OrderFilterParameter> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return OrderFilterParameter.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<OrderFilterParameter, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<OrderFilterParameter, Object?>?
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
