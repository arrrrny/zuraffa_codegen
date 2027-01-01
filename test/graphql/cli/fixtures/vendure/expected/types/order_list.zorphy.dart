// dart format width=80
part of 'order_list.dart';

// ignore_for_file: type=lint
final class OrderList implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  OrderList.fromTrusted({required List<Order> items, required this.totalItems})
    : items = List<Order>.unmodifiable(items);

  final List<Order> items;

  final int totalItems;

  static const OrderListLenses lenses = OrderListLenses();

  static const ZorphyValueDescriptor<OrderList> descriptor =
      _OrderListDescriptor._();

  static const String itemsPointer = '/items';

  static const String totalItemsPointer = '/totalItems';

  OrderListCopyWith get copyWith => _OrderListCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is OrderList &&
        ZorphyCollections.equals(this.items, other.items) &&
        this.totalItems == other.totalItems;
  }

  @override
  int get hashCode =>
      Object.hashAll([ZorphyCollections.hash(items), totalItems]);

  @override
  String toString() => 'OrderList(items: ${items}, totalItems: ${totalItems})';

  static ZorphyBoundaryResult<OrderList> fromWire(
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
      return BoundaryErr<OrderList>(
        targetType: 'OrderList',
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
        if (!<String>{'items', 'totalItems'}.contains(key)) {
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
    final Object? raw_items = rawMap['items'];
    List<Order>? _items;
    final list_items = _boundaryList(raw_items, itemsPointer, violations);
    if (list_items != null) {
      final decoded_items = <Order>[];
      for (var i = 0; i < list_items.length; i++) {
        final path_items = itemsPointer + '[$i]';
        final element_items = _boundaryObject(
          list_items[i],
          path_items,
          violations,
        );
        if (element_items != null) {
          Order.fromWire(
            element_items,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_items.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_items),
            ),
          );
        }
      }
      _items = decoded_items;
    }
    final Object? raw_totalItems = rawMap['totalItems'];
    final int? _totalItems = _boundaryAs<int>(
      raw_totalItems,
      totalItemsPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<OrderList>(
        targetType: 'OrderList',
        violations: violations,
      );
    }
    return BoundaryOk<OrderList>(
      OrderList.fromTrusted(items: _items!, totalItems: _totalItems!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding OrderList',
      );
    }
    final map = <String, Object?>{};
    map['items'] = this.items
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['totalItems'] = this.totalItems;
    return map;
  }

  static ZorphyBoundaryResult<OrderList> fromJson(Map<String, dynamic> json) {
    return OrderList.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [OrderList].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<OrderList, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      itemsPointer => ZorphyLens<OrderList, Object?>(
        path: itemsPointer,
        get: (root) => root.items,
        set: (root, value) => root.copyWith(items: value as List<Order>),
      ),
      totalItemsPointer => ZorphyLens<OrderList, Object?>(
        path: totalItemsPointer,
        get: (root) => root.totalItems,
        set: (root, value) => root.copyWith(totalItems: value as int),
      ),
      _ => null,
    };
  }
}

abstract interface class OrderListCopyWith {
  OrderList call({List<Order>? items, int? totalItems});
}

final class _OrderListCopyWith implements OrderListCopyWith {
  const _OrderListCopyWith(this._value);

  final OrderList _value;

  @override
  OrderList call({Object? items, Object? totalItems}) {
    _value;
    return OrderList.fromTrusted(
      items: items == null ? _value.items : items as List<Order>,
      totalItems: totalItems == null ? _value.totalItems : totalItems as int,
    );
  }
}

class OrderListMockData {
  OrderListMockData._();

  static OrderList single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'OrderListMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return OrderList.fromTrusted(
      items: [?OrderMockData.maybeSingle(seed: seed, depth: depth + 1)],
      totalItems: seed % 97 + 372,
    );
  }

  static OrderList? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<OrderList> list({int count = 10}) {
    return List<OrderList>.generate(count, (index) => single(seed: index));
  }
}

class OrderListWireFixtures {
  OrderListWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return OrderListMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('items'));
    maps.add(Map<String, Object?>.of(base)..['items'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('totalItems'));
    maps.add(Map<String, Object?>.of(base)..['totalItems'] = 'not-an-int');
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

List<Object?>? _boundaryList(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is List<Object?>) {
    return value;
  }
  if (value is List) {
    return List<Object?>.of(value);
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'List<Object?>',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [OrderList] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `OrderList.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class OrderListLenses {
  const OrderListLenses();

  ZorphyLens<OrderList, List<Order>> get items =>
      const ZorphyLens<OrderList, List<Order>>(
        path: OrderList.itemsPointer,
        get: _getItems,
        set: _setItems,
      );

  static List<Order> _getItems(OrderList root) => root.items;

  static OrderList _setItems(OrderList root, List<Order> value) =>
      root.copyWith(items: value);

  ZorphyLens<OrderList, int> get totalItems => const ZorphyLens<OrderList, int>(
    path: OrderList.totalItemsPointer,
    get: _getTotalItems,
    set: _setTotalItems,
  );

  static int _getTotalItems(OrderList root) => root.totalItems;

  static OrderList _setTotalItems(OrderList root, int value) =>
      root.copyWith(totalItems: value);
}

/// Typed field descriptors over [OrderList] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `OrderListFields.all`.
abstract final class OrderListFields {
  static const ZorphyField<OrderList, List<Order>> items =
      ZorphyField<OrderList, List<Order>>(
        name: 'items',
        jsonKey: 'items',
        pointer: OrderList.itemsPointer,
        get: _getItems,
        set: _setItems,
      );

  static const ZorphyField<OrderList, int> totalItems =
      ZorphyField<OrderList, int>(
        name: 'totalItems',
        jsonKey: 'totalItems',
        pointer: OrderList.totalItemsPointer,
        get: _getTotalItems,
        set: _setTotalItems,
      );

  static final List<ZorphyField<OrderList, Object?>> all = List.unmodifiable([
    items.asObject,
    totalItems.asObject,
  ]);

  static List<Order> _getItems(OrderList root) => root.items;

  static OrderList _setItems(OrderList root, List<Order> value) =>
      root.copyWith(items: value);

  static int _getTotalItems(OrderList root) => root.totalItems;

  static OrderList _setTotalItems(OrderList root, int value) =>
      root.copyWith(totalItems: value);
}

/// The reflection-free value descriptor for [OrderList] (arrrrny/zorphy#1167).
final class _OrderListDescriptor implements ZorphyValueDescriptor<OrderList> {
  const _OrderListDescriptor._();

  static final List<ZorphyDescriptorField<OrderList, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<OrderList, Object?>(
      'items',
      (entity) => entity.items,
      (entity, value) => entity.copyWith(items: value as List<Order>),
    )),
    (ZorphyDescriptorField<OrderList, Object?>(
      'totalItems',
      (entity) => entity.totalItems,
      (entity, value) => entity.copyWith(totalItems: value as int),
    )),
  ];

  static final List<String> _descriptorPointers = [
    OrderList.itemsPointer,
    OrderList.totalItemsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    OrderList.itemsPointer,
    OrderList.totalItemsPointer,
  ];

  String get typeName {
    return 'OrderList';
  }

  List<ZorphyDescriptorField<OrderList, Object?>> get fields {
    return [
      ZorphyDescriptorField<OrderList, Object?>(
        'items',
        (entity) => entity.items,
        (entity, value) => entity.copyWith(items: value as List<Order>),
      ),
      ZorphyDescriptorField<OrderList, Object?>(
        'totalItems',
        (entity) => entity.totalItems,
        (entity, value) => entity.copyWith(totalItems: value as int),
      ),
    ];
  }

  Map<String, Object?> toWire(OrderList entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<OrderList> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return OrderList.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<OrderList, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<OrderList, Object?>? _descriptorByPointer(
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
