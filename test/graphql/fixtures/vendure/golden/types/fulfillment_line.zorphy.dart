// dart format width=80
part of 'fulfillment_line.dart';

// ignore_for_file: type=lint
final class FulfillmentLine
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const FulfillmentLine.fromTrusted({
    required this.fulfillment,
    required this.fulfillmentId,
    required this.orderLine,
    required this.orderLineId,
    required this.quantity,
  });

  final Fulfillment fulfillment;

  final String fulfillmentId;

  final OrderLine orderLine;

  final String orderLineId;

  final int quantity;

  static const FulfillmentLineLenses lenses = FulfillmentLineLenses();

  static const ZorphyValueDescriptor<FulfillmentLine> descriptor =
      _FulfillmentLineDescriptor._();

  static const String fulfillmentPointer = '/fulfillment';

  static const String fulfillmentIdPointer = '/fulfillmentId';

  static const String orderLinePointer = '/orderLine';

  static const String orderLineIdPointer = '/orderLineId';

  static const String quantityPointer = '/quantity';

  FulfillmentLineCopyWith get copyWith => _FulfillmentLineCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FulfillmentLine &&
        this.fulfillment == other.fulfillment &&
        this.fulfillmentId == other.fulfillmentId &&
        this.orderLine == other.orderLine &&
        this.orderLineId == other.orderLineId &&
        this.quantity == other.quantity;
  }

  @override
  int get hashCode => Object.hashAll([
    fulfillment,
    fulfillmentId,
    orderLine,
    orderLineId,
    quantity,
  ]);

  @override
  String toString() =>
      'FulfillmentLine(fulfillment: ${fulfillment}, fulfillmentId: ${fulfillmentId}, orderLine: ${orderLine}, orderLineId: ${orderLineId}, quantity: ${quantity})';

  static ZorphyBoundaryResult<FulfillmentLine> fromWire(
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
      return BoundaryErr<FulfillmentLine>(
        targetType: 'FulfillmentLine',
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
          'fulfillment',
          'fulfillmentId',
          'orderLine',
          'orderLineId',
          'quantity',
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
    final Object? raw_fulfillment = rawMap['fulfillment'];
    Fulfillment? _fulfillment;
    final map_fulfillment = _boundaryObject(
      raw_fulfillment,
      fulfillmentPointer,
      violations,
    );
    if (map_fulfillment != null) {
      Fulfillment.fromWire(
        map_fulfillment,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _fulfillment = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, fulfillmentPointer),
        ),
      );
    }
    final Object? raw_fulfillmentId = rawMap['fulfillmentId'];
    final String? _fulfillmentId = _boundaryAs<String>(
      raw_fulfillmentId,
      fulfillmentIdPointer,
      violations,
    );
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
    if (violations.isNotEmpty) {
      return BoundaryErr<FulfillmentLine>(
        targetType: 'FulfillmentLine',
        violations: violations,
      );
    }
    return BoundaryOk<FulfillmentLine>(
      FulfillmentLine.fromTrusted(
        fulfillment: _fulfillment!,
        fulfillmentId: _fulfillmentId!,
        orderLine: _orderLine!,
        orderLineId: _orderLineId!,
        quantity: _quantity!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding FulfillmentLine',
      );
    }
    final map = <String, Object?>{};
    map['fulfillment'] = this.fulfillment.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    map['fulfillmentId'] = this.fulfillmentId;
    map['orderLine'] = this.orderLine.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    map['orderLineId'] = this.orderLineId;
    map['quantity'] = this.quantity;
    return map;
  }

  static ZorphyBoundaryResult<FulfillmentLine> fromJson(
    Map<String, dynamic> json,
  ) {
    return FulfillmentLine.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [FulfillmentLine].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<FulfillmentLine, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      fulfillmentPointer => ZorphyLens<FulfillmentLine, Object?>(
        path: fulfillmentPointer,
        get: (root) => root.fulfillment,
        set: (root, value) => root.copyWith(fulfillment: value as Fulfillment),
      ),
      fulfillmentIdPointer => ZorphyLens<FulfillmentLine, Object?>(
        path: fulfillmentIdPointer,
        get: (root) => root.fulfillmentId,
        set: (root, value) => root.copyWith(fulfillmentId: value as String),
      ),
      orderLinePointer => ZorphyLens<FulfillmentLine, Object?>(
        path: orderLinePointer,
        get: (root) => root.orderLine,
        set: (root, value) => root.copyWith(orderLine: value as OrderLine),
      ),
      orderLineIdPointer => ZorphyLens<FulfillmentLine, Object?>(
        path: orderLineIdPointer,
        get: (root) => root.orderLineId,
        set: (root, value) => root.copyWith(orderLineId: value as String),
      ),
      quantityPointer => ZorphyLens<FulfillmentLine, Object?>(
        path: quantityPointer,
        get: (root) => root.quantity,
        set: (root, value) => root.copyWith(quantity: value as int),
      ),
      _ => null,
    };
  }
}

abstract interface class FulfillmentLineCopyWith {
  FulfillmentLine call({
    Fulfillment? fulfillment,
    String? fulfillmentId,
    OrderLine? orderLine,
    String? orderLineId,
    int? quantity,
  });
}

final class _FulfillmentLineCopyWith implements FulfillmentLineCopyWith {
  const _FulfillmentLineCopyWith(this._value);

  final FulfillmentLine _value;

  @override
  FulfillmentLine call({
    Object? fulfillment,
    Object? fulfillmentId,
    Object? orderLine,
    Object? orderLineId,
    Object? quantity,
  }) {
    _value;
    return FulfillmentLine.fromTrusted(
      fulfillment: fulfillment == null
          ? _value.fulfillment
          : fulfillment as Fulfillment,
      fulfillmentId: fulfillmentId == null
          ? _value.fulfillmentId
          : fulfillmentId as String,
      orderLine: orderLine == null ? _value.orderLine : orderLine as OrderLine,
      orderLineId: orderLineId == null
          ? _value.orderLineId
          : orderLineId as String,
      quantity: quantity == null ? _value.quantity : quantity as int,
    );
  }
}

class FulfillmentLineMockData {
  FulfillmentLineMockData._();

  static FulfillmentLine single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'FulfillmentLineMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return FulfillmentLine.fromTrusted(
      fulfillment: FulfillmentMockData.single(seed: seed, depth: depth + 1),
      fulfillmentId: 'fulfillmentid-${seed}',
      orderLine: OrderLineMockData.single(seed: seed, depth: depth + 1),
      orderLineId: 'orderlineid-${seed}',
      quantity: seed % 97 + 555,
    );
  }

  static FulfillmentLine? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<FulfillmentLine> list({int count = 10}) {
    return List<FulfillmentLine>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class FulfillmentLineWireFixtures {
  FulfillmentLineWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return FulfillmentLineMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('fulfillment'));
    maps.add(Map<String, Object?>.of(base)..remove('fulfillmentId'));
    maps.add(Map<String, Object?>.of(base)..['fulfillmentId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('orderLine'));
    maps.add(Map<String, Object?>.of(base)..remove('orderLineId'));
    maps.add(Map<String, Object?>.of(base)..['orderLineId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('quantity'));
    maps.add(Map<String, Object?>.of(base)..['quantity'] = 'not-an-int');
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

/// Typed lenses over [FulfillmentLine] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `FulfillmentLine.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class FulfillmentLineLenses {
  const FulfillmentLineLenses();

  ZorphyLens<FulfillmentLine, Fulfillment> get fulfillment =>
      const ZorphyLens<FulfillmentLine, Fulfillment>(
        path: FulfillmentLine.fulfillmentPointer,
        get: _getFulfillment,
        set: _setFulfillment,
      );

  static Fulfillment _getFulfillment(FulfillmentLine root) => root.fulfillment;

  static FulfillmentLine _setFulfillment(
    FulfillmentLine root,
    Fulfillment value,
  ) => root.copyWith(fulfillment: value);

  ZorphyLens<FulfillmentLine, String> get fulfillmentId =>
      const ZorphyLens<FulfillmentLine, String>(
        path: FulfillmentLine.fulfillmentIdPointer,
        get: _getFulfillmentId,
        set: _setFulfillmentId,
      );

  static String _getFulfillmentId(FulfillmentLine root) => root.fulfillmentId;

  static FulfillmentLine _setFulfillmentId(
    FulfillmentLine root,
    String value,
  ) => root.copyWith(fulfillmentId: value);

  ZorphyLens<FulfillmentLine, OrderLine> get orderLine =>
      const ZorphyLens<FulfillmentLine, OrderLine>(
        path: FulfillmentLine.orderLinePointer,
        get: _getOrderLine,
        set: _setOrderLine,
      );

  static OrderLine _getOrderLine(FulfillmentLine root) => root.orderLine;

  static FulfillmentLine _setOrderLine(FulfillmentLine root, OrderLine value) =>
      root.copyWith(orderLine: value);

  ZorphyLens<FulfillmentLine, String> get orderLineId =>
      const ZorphyLens<FulfillmentLine, String>(
        path: FulfillmentLine.orderLineIdPointer,
        get: _getOrderLineId,
        set: _setOrderLineId,
      );

  static String _getOrderLineId(FulfillmentLine root) => root.orderLineId;

  static FulfillmentLine _setOrderLineId(FulfillmentLine root, String value) =>
      root.copyWith(orderLineId: value);

  ZorphyLens<FulfillmentLine, int> get quantity =>
      const ZorphyLens<FulfillmentLine, int>(
        path: FulfillmentLine.quantityPointer,
        get: _getQuantity,
        set: _setQuantity,
      );

  static int _getQuantity(FulfillmentLine root) => root.quantity;

  static FulfillmentLine _setQuantity(FulfillmentLine root, int value) =>
      root.copyWith(quantity: value);
}

/// Typed field descriptors over [FulfillmentLine] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `FulfillmentLineFields.all`.
abstract final class FulfillmentLineFields {
  static const ZorphyField<FulfillmentLine, Fulfillment> fulfillment =
      ZorphyField<FulfillmentLine, Fulfillment>(
        name: 'fulfillment',
        jsonKey: 'fulfillment',
        pointer: FulfillmentLine.fulfillmentPointer,
        get: _getFulfillment,
        set: _setFulfillment,
      );

  static const ZorphyField<FulfillmentLine, String> fulfillmentId =
      ZorphyField<FulfillmentLine, String>(
        name: 'fulfillmentId',
        jsonKey: 'fulfillmentId',
        pointer: FulfillmentLine.fulfillmentIdPointer,
        get: _getFulfillmentId,
        set: _setFulfillmentId,
      );

  static const ZorphyField<FulfillmentLine, OrderLine> orderLine =
      ZorphyField<FulfillmentLine, OrderLine>(
        name: 'orderLine',
        jsonKey: 'orderLine',
        pointer: FulfillmentLine.orderLinePointer,
        get: _getOrderLine,
        set: _setOrderLine,
      );

  static const ZorphyField<FulfillmentLine, String> orderLineId =
      ZorphyField<FulfillmentLine, String>(
        name: 'orderLineId',
        jsonKey: 'orderLineId',
        pointer: FulfillmentLine.orderLineIdPointer,
        get: _getOrderLineId,
        set: _setOrderLineId,
      );

  static const ZorphyField<FulfillmentLine, int> quantity =
      ZorphyField<FulfillmentLine, int>(
        name: 'quantity',
        jsonKey: 'quantity',
        pointer: FulfillmentLine.quantityPointer,
        get: _getQuantity,
        set: _setQuantity,
      );

  static final List<ZorphyField<FulfillmentLine, Object?>> all =
      List.unmodifiable([
        fulfillment.asObject,
        fulfillmentId.asObject,
        orderLine.asObject,
        orderLineId.asObject,
        quantity.asObject,
      ]);

  static Fulfillment _getFulfillment(FulfillmentLine root) => root.fulfillment;

  static FulfillmentLine _setFulfillment(
    FulfillmentLine root,
    Fulfillment value,
  ) => root.copyWith(fulfillment: value);

  static String _getFulfillmentId(FulfillmentLine root) => root.fulfillmentId;

  static FulfillmentLine _setFulfillmentId(
    FulfillmentLine root,
    String value,
  ) => root.copyWith(fulfillmentId: value);

  static OrderLine _getOrderLine(FulfillmentLine root) => root.orderLine;

  static FulfillmentLine _setOrderLine(FulfillmentLine root, OrderLine value) =>
      root.copyWith(orderLine: value);

  static String _getOrderLineId(FulfillmentLine root) => root.orderLineId;

  static FulfillmentLine _setOrderLineId(FulfillmentLine root, String value) =>
      root.copyWith(orderLineId: value);

  static int _getQuantity(FulfillmentLine root) => root.quantity;

  static FulfillmentLine _setQuantity(FulfillmentLine root, int value) =>
      root.copyWith(quantity: value);
}

/// The reflection-free value descriptor for [FulfillmentLine] (arrrrny/zorphy#1167).
final class _FulfillmentLineDescriptor
    implements ZorphyValueDescriptor<FulfillmentLine> {
  const _FulfillmentLineDescriptor._();

  static final List<ZorphyDescriptorField<FulfillmentLine, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<FulfillmentLine, Object?>(
      'fulfillment',
      (entity) => entity.fulfillment,
      (entity, value) => entity.copyWith(fulfillment: value as Fulfillment),
    )),
    (ZorphyDescriptorField<FulfillmentLine, Object?>(
      'fulfillmentId',
      (entity) => entity.fulfillmentId,
      (entity, value) => entity.copyWith(fulfillmentId: value as String),
    )),
    (ZorphyDescriptorField<FulfillmentLine, Object?>(
      'orderLine',
      (entity) => entity.orderLine,
      (entity, value) => entity.copyWith(orderLine: value as OrderLine),
    )),
    (ZorphyDescriptorField<FulfillmentLine, Object?>(
      'orderLineId',
      (entity) => entity.orderLineId,
      (entity, value) => entity.copyWith(orderLineId: value as String),
    )),
    (ZorphyDescriptorField<FulfillmentLine, Object?>(
      'quantity',
      (entity) => entity.quantity,
      (entity, value) => entity.copyWith(quantity: value as int),
    )),
  ];

  static final List<String> _descriptorPointers = [
    FulfillmentLine.fulfillmentPointer,
    FulfillmentLine.fulfillmentIdPointer,
    FulfillmentLine.orderLinePointer,
    FulfillmentLine.orderLineIdPointer,
    FulfillmentLine.quantityPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    FulfillmentLine.fulfillmentPointer,
    FulfillmentLine.fulfillmentIdPointer,
    FulfillmentLine.orderLinePointer,
    FulfillmentLine.orderLineIdPointer,
    FulfillmentLine.quantityPointer,
  ];

  String get typeName {
    return 'FulfillmentLine';
  }

  List<ZorphyDescriptorField<FulfillmentLine, Object?>> get fields {
    return [
      ZorphyDescriptorField<FulfillmentLine, Object?>(
        'fulfillment',
        (entity) => entity.fulfillment,
        (entity, value) => entity.copyWith(fulfillment: value as Fulfillment),
      ),
      ZorphyDescriptorField<FulfillmentLine, Object?>(
        'fulfillmentId',
        (entity) => entity.fulfillmentId,
        (entity, value) => entity.copyWith(fulfillmentId: value as String),
      ),
      ZorphyDescriptorField<FulfillmentLine, Object?>(
        'orderLine',
        (entity) => entity.orderLine,
        (entity, value) => entity.copyWith(orderLine: value as OrderLine),
      ),
      ZorphyDescriptorField<FulfillmentLine, Object?>(
        'orderLineId',
        (entity) => entity.orderLineId,
        (entity, value) => entity.copyWith(orderLineId: value as String),
      ),
      ZorphyDescriptorField<FulfillmentLine, Object?>(
        'quantity',
        (entity) => entity.quantity,
        (entity, value) => entity.copyWith(quantity: value as int),
      ),
    ];
  }

  Map<String, Object?> toWire(FulfillmentLine entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<FulfillmentLine> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return FulfillmentLine.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<FulfillmentLine, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<FulfillmentLine, Object?>? _descriptorByPointer(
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
