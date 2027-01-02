// dart format width=80
part of 'refund_line.dart';

// ignore_for_file: type=lint
final class RefundLine implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const RefundLine.fromTrusted({
    required this.orderLine,
    required this.orderLineId,
    required this.quantity,
    required this.refund,
    required this.refundId,
  });

  final OrderLine orderLine;

  final String orderLineId;

  final int quantity;

  final Refund refund;

  final String refundId;

  static const RefundLineLenses lenses = RefundLineLenses();

  static const ZorphyValueDescriptor<RefundLine> descriptor =
      _RefundLineDescriptor._();

  static const String orderLinePointer = '/orderLine';

  static const String orderLineIdPointer = '/orderLineId';

  static const String quantityPointer = '/quantity';

  static const String refundPointer = '/refund';

  static const String refundIdPointer = '/refundId';

  RefundLineCopyWith get copyWith => _RefundLineCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RefundLine &&
        this.orderLine == other.orderLine &&
        this.orderLineId == other.orderLineId &&
        this.quantity == other.quantity &&
        this.refund == other.refund &&
        this.refundId == other.refundId;
  }

  @override
  int get hashCode =>
      Object.hashAll([orderLine, orderLineId, quantity, refund, refundId]);

  @override
  String toString() =>
      'RefundLine(orderLine: ${orderLine}, orderLineId: ${orderLineId}, quantity: ${quantity}, refund: ${refund}, refundId: ${refundId})';

  static ZorphyBoundaryResult<RefundLine> fromWire(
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
      return BoundaryErr<RefundLine>(
        targetType: 'RefundLine',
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
          'orderLine',
          'orderLineId',
          'quantity',
          'refund',
          'refundId',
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
    final Object? raw_orderLine = rawMap['orderLine'];
    OrderLine? _orderLine;
    final map_orderLine = _boundaryObject(
      raw_orderLine,
      orderLinePointer,
      violations,
    );
    if (map_orderLine != null) {
      OrderLine.fromWire(
        map_orderLine,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _orderLine = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, orderLinePointer),
        ),
      );
    }
    final Object? raw_orderLineId = rawMap['orderLineId'];
    final String? _orderLineId = _boundaryAs<String>(
      raw_orderLineId,
      orderLineIdPointer,
      violations,
    );
    final Object? raw_quantity = rawMap['quantity'];
    final int? _quantity = _boundaryAs<int>(
      raw_quantity,
      quantityPointer,
      violations,
    );
    final Object? raw_refund = rawMap['refund'];
    Refund? _refund;
    final map_refund = _boundaryObject(raw_refund, refundPointer, violations);
    if (map_refund != null) {
      Refund.fromWire(
        map_refund,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _refund = value;
        },
        (error) =>
            violations.addAll(_boundaryPrefix(error.violations, refundPointer)),
      );
    }
    final Object? raw_refundId = rawMap['refundId'];
    final String? _refundId = _boundaryAs<String>(
      raw_refundId,
      refundIdPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<RefundLine>(
        targetType: 'RefundLine',
        violations: violations,
      );
    }
    return BoundaryOk<RefundLine>(
      RefundLine.fromTrusted(
        orderLine: _orderLine!,
        orderLineId: _orderLineId!,
        quantity: _quantity!,
        refund: _refund!,
        refundId: _refundId!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding RefundLine',
      );
    }
    final map = <String, Object?>{};
    map['orderLine'] = this.orderLine.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    map['orderLineId'] = this.orderLineId;
    map['quantity'] = this.quantity;
    map['refund'] = this.refund.toWire(depth: depth + 1, maxDepth: maxDepth);
    map['refundId'] = this.refundId;
    return map;
  }

  static ZorphyBoundaryResult<RefundLine> fromJson(Map<String, dynamic> json) {
    return RefundLine.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RefundLine].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<RefundLine, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      orderLinePointer => ZorphyLens<RefundLine, Object?>(
        path: orderLinePointer,
        get: (root) => root.orderLine,
        set: (root, value) => root.copyWith(orderLine: value as OrderLine),
      ),
      orderLineIdPointer => ZorphyLens<RefundLine, Object?>(
        path: orderLineIdPointer,
        get: (root) => root.orderLineId,
        set: (root, value) => root.copyWith(orderLineId: value as String),
      ),
      quantityPointer => ZorphyLens<RefundLine, Object?>(
        path: quantityPointer,
        get: (root) => root.quantity,
        set: (root, value) => root.copyWith(quantity: value as int),
      ),
      refundPointer => ZorphyLens<RefundLine, Object?>(
        path: refundPointer,
        get: (root) => root.refund,
        set: (root, value) => root.copyWith(refund: value as Refund),
      ),
      refundIdPointer => ZorphyLens<RefundLine, Object?>(
        path: refundIdPointer,
        get: (root) => root.refundId,
        set: (root, value) => root.copyWith(refundId: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class RefundLineCopyWith {
  RefundLine call({
    OrderLine? orderLine,
    String? orderLineId,
    int? quantity,
    Refund? refund,
    String? refundId,
  });
}

final class _RefundLineCopyWith implements RefundLineCopyWith {
  const _RefundLineCopyWith(this._value);

  final RefundLine _value;

  @override
  RefundLine call({
    Object? orderLine,
    Object? orderLineId,
    Object? quantity,
    Object? refund,
    Object? refundId,
  }) {
    _value;
    return RefundLine.fromTrusted(
      orderLine: orderLine == null ? _value.orderLine : orderLine as OrderLine,
      orderLineId: orderLineId == null
          ? _value.orderLineId
          : orderLineId as String,
      quantity: quantity == null ? _value.quantity : quantity as int,
      refund: refund == null ? _value.refund : refund as Refund,
      refundId: refundId == null ? _value.refundId : refundId as String,
    );
  }
}

class RefundLineMockData {
  RefundLineMockData._();

  static RefundLine single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'RefundLineMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return RefundLine.fromTrusted(
      orderLine: OrderLineMockData.single(seed: seed, depth: depth + 1),
      orderLineId: 'orderlineid-${seed}',
      quantity: seed % 97 + 555,
      refund: RefundMockData.single(seed: seed, depth: depth + 1),
      refundId: 'refundid-${seed}',
    );
  }

  static RefundLine? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RefundLine> list({int count = 10}) {
    return List<RefundLine>.generate(count, (index) => single(seed: index));
  }
}

class RefundLineWireFixtures {
  RefundLineWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return RefundLineMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('orderLine'));
    maps.add(Map<String, Object?>.of(base)..remove('orderLineId'));
    maps.add(Map<String, Object?>.of(base)..['orderLineId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('quantity'));
    maps.add(Map<String, Object?>.of(base)..['quantity'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('refund'));
    maps.add(Map<String, Object?>.of(base)..remove('refundId'));
    maps.add(Map<String, Object?>.of(base)..['refundId'] = 12345);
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

/// Typed lenses over [RefundLine] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `RefundLine.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RefundLineLenses {
  const RefundLineLenses();

  ZorphyLens<RefundLine, OrderLine> get orderLine =>
      const ZorphyLens<RefundLine, OrderLine>(
        path: RefundLine.orderLinePointer,
        get: _getOrderLine,
        set: _setOrderLine,
      );

  static OrderLine _getOrderLine(RefundLine root) => root.orderLine;

  static RefundLine _setOrderLine(RefundLine root, OrderLine value) =>
      root.copyWith(orderLine: value);

  ZorphyLens<RefundLine, String> get orderLineId =>
      const ZorphyLens<RefundLine, String>(
        path: RefundLine.orderLineIdPointer,
        get: _getOrderLineId,
        set: _setOrderLineId,
      );

  static String _getOrderLineId(RefundLine root) => root.orderLineId;

  static RefundLine _setOrderLineId(RefundLine root, String value) =>
      root.copyWith(orderLineId: value);

  ZorphyLens<RefundLine, int> get quantity => const ZorphyLens<RefundLine, int>(
    path: RefundLine.quantityPointer,
    get: _getQuantity,
    set: _setQuantity,
  );

  static int _getQuantity(RefundLine root) => root.quantity;

  static RefundLine _setQuantity(RefundLine root, int value) =>
      root.copyWith(quantity: value);

  ZorphyLens<RefundLine, Refund> get refund =>
      const ZorphyLens<RefundLine, Refund>(
        path: RefundLine.refundPointer,
        get: _getRefund,
        set: _setRefund,
      );

  static Refund _getRefund(RefundLine root) => root.refund;

  static RefundLine _setRefund(RefundLine root, Refund value) =>
      root.copyWith(refund: value);

  ZorphyLens<RefundLine, String> get refundId =>
      const ZorphyLens<RefundLine, String>(
        path: RefundLine.refundIdPointer,
        get: _getRefundId,
        set: _setRefundId,
      );

  static String _getRefundId(RefundLine root) => root.refundId;

  static RefundLine _setRefundId(RefundLine root, String value) =>
      root.copyWith(refundId: value);
}

/// Typed field descriptors over [RefundLine] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RefundLineFields.all`.
abstract final class RefundLineFields {
  static const ZorphyField<RefundLine, OrderLine> orderLine =
      ZorphyField<RefundLine, OrderLine>(
        name: 'orderLine',
        jsonKey: 'orderLine',
        pointer: RefundLine.orderLinePointer,
        get: _getOrderLine,
        set: _setOrderLine,
      );

  static const ZorphyField<RefundLine, String> orderLineId =
      ZorphyField<RefundLine, String>(
        name: 'orderLineId',
        jsonKey: 'orderLineId',
        pointer: RefundLine.orderLineIdPointer,
        get: _getOrderLineId,
        set: _setOrderLineId,
      );

  static const ZorphyField<RefundLine, int> quantity =
      ZorphyField<RefundLine, int>(
        name: 'quantity',
        jsonKey: 'quantity',
        pointer: RefundLine.quantityPointer,
        get: _getQuantity,
        set: _setQuantity,
      );

  static const ZorphyField<RefundLine, Refund> refund =
      ZorphyField<RefundLine, Refund>(
        name: 'refund',
        jsonKey: 'refund',
        pointer: RefundLine.refundPointer,
        get: _getRefund,
        set: _setRefund,
      );

  static const ZorphyField<RefundLine, String> refundId =
      ZorphyField<RefundLine, String>(
        name: 'refundId',
        jsonKey: 'refundId',
        pointer: RefundLine.refundIdPointer,
        get: _getRefundId,
        set: _setRefundId,
      );

  static final List<ZorphyField<RefundLine, Object?>> all = List.unmodifiable([
    orderLine.asObject,
    orderLineId.asObject,
    quantity.asObject,
    refund.asObject,
    refundId.asObject,
  ]);

  static OrderLine _getOrderLine(RefundLine root) => root.orderLine;

  static RefundLine _setOrderLine(RefundLine root, OrderLine value) =>
      root.copyWith(orderLine: value);

  static String _getOrderLineId(RefundLine root) => root.orderLineId;

  static RefundLine _setOrderLineId(RefundLine root, String value) =>
      root.copyWith(orderLineId: value);

  static int _getQuantity(RefundLine root) => root.quantity;

  static RefundLine _setQuantity(RefundLine root, int value) =>
      root.copyWith(quantity: value);

  static Refund _getRefund(RefundLine root) => root.refund;

  static RefundLine _setRefund(RefundLine root, Refund value) =>
      root.copyWith(refund: value);

  static String _getRefundId(RefundLine root) => root.refundId;

  static RefundLine _setRefundId(RefundLine root, String value) =>
      root.copyWith(refundId: value);
}

/// The reflection-free value descriptor for [RefundLine] (arrrrny/zorphy#1167).
final class _RefundLineDescriptor implements ZorphyValueDescriptor<RefundLine> {
  const _RefundLineDescriptor._();

  static final List<ZorphyDescriptorField<RefundLine, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<RefundLine, Object?>(
      'orderLine',
      (entity) => entity.orderLine,
      (entity, value) => entity.copyWith(orderLine: value as OrderLine),
    )),
    (ZorphyDescriptorField<RefundLine, Object?>(
      'orderLineId',
      (entity) => entity.orderLineId,
      (entity, value) => entity.copyWith(orderLineId: value as String),
    )),
    (ZorphyDescriptorField<RefundLine, Object?>(
      'quantity',
      (entity) => entity.quantity,
      (entity, value) => entity.copyWith(quantity: value as int),
    )),
    (ZorphyDescriptorField<RefundLine, Object?>(
      'refund',
      (entity) => entity.refund,
      (entity, value) => entity.copyWith(refund: value as Refund),
    )),
    (ZorphyDescriptorField<RefundLine, Object?>(
      'refundId',
      (entity) => entity.refundId,
      (entity, value) => entity.copyWith(refundId: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    RefundLine.orderLinePointer,
    RefundLine.orderLineIdPointer,
    RefundLine.quantityPointer,
    RefundLine.refundPointer,
    RefundLine.refundIdPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    RefundLine.orderLinePointer,
    RefundLine.orderLineIdPointer,
    RefundLine.quantityPointer,
    RefundLine.refundPointer,
    RefundLine.refundIdPointer,
  ];

  String get typeName {
    return 'RefundLine';
  }

  List<ZorphyDescriptorField<RefundLine, Object?>> get fields {
    return [
      ZorphyDescriptorField<RefundLine, Object?>(
        'orderLine',
        (entity) => entity.orderLine,
        (entity, value) => entity.copyWith(orderLine: value as OrderLine),
      ),
      ZorphyDescriptorField<RefundLine, Object?>(
        'orderLineId',
        (entity) => entity.orderLineId,
        (entity, value) => entity.copyWith(orderLineId: value as String),
      ),
      ZorphyDescriptorField<RefundLine, Object?>(
        'quantity',
        (entity) => entity.quantity,
        (entity, value) => entity.copyWith(quantity: value as int),
      ),
      ZorphyDescriptorField<RefundLine, Object?>(
        'refund',
        (entity) => entity.refund,
        (entity, value) => entity.copyWith(refund: value as Refund),
      ),
      ZorphyDescriptorField<RefundLine, Object?>(
        'refundId',
        (entity) => entity.refundId,
        (entity, value) => entity.copyWith(refundId: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(RefundLine entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<RefundLine> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return RefundLine.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<RefundLine, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<RefundLine, Object?>? _descriptorByPointer(
    String pointer,
  ) {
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
