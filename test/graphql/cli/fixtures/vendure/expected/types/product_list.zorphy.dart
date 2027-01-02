// dart format width=80
part of 'product_list.dart';

// ignore_for_file: type=lint
final class ProductList implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  ProductList.fromTrusted({
    required List<Product> items,
    required this.totalItems,
  }) : items = List<Product>.unmodifiable(items);

  final List<Product> items;

  final int totalItems;

  static const ProductListLenses lenses = ProductListLenses();

  static const ZorphyValueDescriptor<ProductList> descriptor =
      _ProductListDescriptor._();

  static const String itemsPointer = '/items';

  static const String totalItemsPointer = '/totalItems';

  ProductListCopyWith get copyWith => _ProductListCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProductList &&
        ZorphyCollections.equals(this.items, other.items) &&
        this.totalItems == other.totalItems;
  }

  @override
  int get hashCode =>
      Object.hashAll([ZorphyCollections.hash(items), totalItems]);

  @override
  String toString() =>
      'ProductList(items: ${items}, totalItems: ${totalItems})';

  static ZorphyBoundaryResult<ProductList> fromWire(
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
      return BoundaryErr<ProductList>(
        targetType: 'ProductList',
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
    List<Product>? _items;
    final list_items = _boundaryList(raw_items, itemsPointer, violations);
    if (list_items != null) {
      final decoded_items = <Product>[];
      for (var i = 0; i < list_items.length; i++) {
        final path_items = itemsPointer + '[$i]';
        final element_items = _boundaryObject(
          list_items[i],
          path_items,
          violations,
        );
        if (element_items != null) {
          Product.fromWire(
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
      return BoundaryErr<ProductList>(
        targetType: 'ProductList',
        violations: violations,
      );
    }
    return BoundaryOk<ProductList>(
      ProductList.fromTrusted(items: _items!, totalItems: _totalItems!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ProductList',
      );
    }
    final map = <String, Object?>{};
    map['items'] = this.items
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['totalItems'] = this.totalItems;
    return map;
  }

  static ZorphyBoundaryResult<ProductList> fromJson(Map<String, dynamic> json) {
    return ProductList.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ProductList].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ProductList, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      itemsPointer => ZorphyLens<ProductList, Object?>(
        path: itemsPointer,
        get: (root) => root.items,
        set: (root, value) => root.copyWith(items: value as List<Product>),
      ),
      totalItemsPointer => ZorphyLens<ProductList, Object?>(
        path: totalItemsPointer,
        get: (root) => root.totalItems,
        set: (root, value) => root.copyWith(totalItems: value as int),
      ),
      _ => null,
    };
  }
}

abstract interface class ProductListCopyWith {
  ProductList call({List<Product>? items, int? totalItems});
}

final class _ProductListCopyWith implements ProductListCopyWith {
  const _ProductListCopyWith(this._value);

  final ProductList _value;

  @override
  ProductList call({Object? items, Object? totalItems}) {
    _value;
    return ProductList.fromTrusted(
      items: items == null ? _value.items : items as List<Product>,
      totalItems: totalItems == null ? _value.totalItems : totalItems as int,
    );
  }
}

class ProductListMockData {
  ProductListMockData._();

  static ProductList single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ProductListMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ProductList.fromTrusted(
      items: [?ProductMockData.maybeSingle(seed: seed, depth: depth + 1)],
      totalItems: seed % 97 + 372,
    );
  }

  static ProductList? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ProductList> list({int count = 10}) {
    return List<ProductList>.generate(count, (index) => single(seed: index));
  }
}

class ProductListWireFixtures {
  ProductListWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ProductListMockData.single(seed: seed).toWire();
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

/// Typed lenses over [ProductList] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ProductList.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ProductListLenses {
  const ProductListLenses();

  ZorphyLens<ProductList, List<Product>> get items =>
      const ZorphyLens<ProductList, List<Product>>(
        path: ProductList.itemsPointer,
        get: _getItems,
        set: _setItems,
      );

  static List<Product> _getItems(ProductList root) => root.items;

  static ProductList _setItems(ProductList root, List<Product> value) =>
      root.copyWith(items: value);

  ZorphyLens<ProductList, int> get totalItems =>
      const ZorphyLens<ProductList, int>(
        path: ProductList.totalItemsPointer,
        get: _getTotalItems,
        set: _setTotalItems,
      );

  static int _getTotalItems(ProductList root) => root.totalItems;

  static ProductList _setTotalItems(ProductList root, int value) =>
      root.copyWith(totalItems: value);
}

/// Typed field descriptors over [ProductList] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ProductListFields.all`.
abstract final class ProductListFields {
  static const ZorphyField<ProductList, List<Product>> items =
      ZorphyField<ProductList, List<Product>>(
        name: 'items',
        jsonKey: 'items',
        pointer: ProductList.itemsPointer,
        get: _getItems,
        set: _setItems,
      );

  static const ZorphyField<ProductList, int> totalItems =
      ZorphyField<ProductList, int>(
        name: 'totalItems',
        jsonKey: 'totalItems',
        pointer: ProductList.totalItemsPointer,
        get: _getTotalItems,
        set: _setTotalItems,
      );

  static final List<ZorphyField<ProductList, Object?>> all = List.unmodifiable([
    items.asObject,
    totalItems.asObject,
  ]);

  static List<Product> _getItems(ProductList root) => root.items;

  static ProductList _setItems(ProductList root, List<Product> value) =>
      root.copyWith(items: value);

  static int _getTotalItems(ProductList root) => root.totalItems;

  static ProductList _setTotalItems(ProductList root, int value) =>
      root.copyWith(totalItems: value);
}

/// The reflection-free value descriptor for [ProductList] (arrrrny/zorphy#1167).
final class _ProductListDescriptor
    implements ZorphyValueDescriptor<ProductList> {
  const _ProductListDescriptor._();

  static final List<ZorphyDescriptorField<ProductList, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ProductList, Object?>(
      'items',
      (entity) => entity.items,
      (entity, value) => entity.copyWith(items: value as List<Product>),
    )),
    (ZorphyDescriptorField<ProductList, Object?>(
      'totalItems',
      (entity) => entity.totalItems,
      (entity, value) => entity.copyWith(totalItems: value as int),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ProductList.itemsPointer,
    ProductList.totalItemsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ProductList.itemsPointer,
    ProductList.totalItemsPointer,
  ];

  String get typeName {
    return 'ProductList';
  }

  List<ZorphyDescriptorField<ProductList, Object?>> get fields {
    return [
      ZorphyDescriptorField<ProductList, Object?>(
        'items',
        (entity) => entity.items,
        (entity, value) => entity.copyWith(items: value as List<Product>),
      ),
      ZorphyDescriptorField<ProductList, Object?>(
        'totalItems',
        (entity) => entity.totalItems,
        (entity, value) => entity.copyWith(totalItems: value as int),
      ),
    ];
  }

  Map<String, Object?> toWire(ProductList entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ProductList> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ProductList.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ProductList, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<ProductList, Object?>? _descriptorByPointer(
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
