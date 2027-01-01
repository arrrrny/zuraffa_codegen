// dart format width=80
part of 'product_variant_sort_parameter.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class ProductVariantSortParameter
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const ProductVariantSortParameter.fromTrusted({
    this.createdAt,
    this.id,
    this.name,
    this.price,
    this.priceWithTax,
    this.productId,
    this.sku,
    this.stockLevel,
    this.updatedAt,
  });

  final SortOrder? createdAt;

  final SortOrder? id;

  final SortOrder? name;

  final SortOrder? price;

  final SortOrder? priceWithTax;

  final SortOrder? productId;

  final SortOrder? sku;

  final SortOrder? stockLevel;

  final SortOrder? updatedAt;

  static const ProductVariantSortParameterLenses lenses =
      ProductVariantSortParameterLenses();

  static const ZorphyValueDescriptor<ProductVariantSortParameter> descriptor =
      _ProductVariantSortParameterDescriptor._();

  static const String createdAtPointer = '/createdAt';

  static const String idPointer = '/id';

  static const String namePointer = '/name';

  static const String pricePointer = '/price';

  static const String priceWithTaxPointer = '/priceWithTax';

  static const String productIdPointer = '/productId';

  static const String skuPointer = '/sku';

  static const String stockLevelPointer = '/stockLevel';

  static const String updatedAtPointer = '/updatedAt';

  ProductVariantSortParameterCopyWith get copyWith =>
      _ProductVariantSortParameterCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProductVariantSortParameter &&
        this.createdAt == other.createdAt &&
        this.id == other.id &&
        this.name == other.name &&
        this.price == other.price &&
        this.priceWithTax == other.priceWithTax &&
        this.productId == other.productId &&
        this.sku == other.sku &&
        this.stockLevel == other.stockLevel &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([
    createdAt,
    id,
    name,
    price,
    priceWithTax,
    productId,
    sku,
    stockLevel,
    updatedAt,
  ]);

  @override
  String toString() =>
      'ProductVariantSortParameter(createdAt: ${createdAt}, id: ${id}, name: ${name}, price: ${price}, priceWithTax: ${priceWithTax}, productId: ${productId}, sku: ${sku}, stockLevel: ${stockLevel}, updatedAt: ${updatedAt})';

  static ZorphyBoundaryResult<ProductVariantSortParameter> fromWire(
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
      return BoundaryErr<ProductVariantSortParameter>(
        targetType: 'ProductVariantSortParameter',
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
          'createdAt',
          'id',
          'name',
          'price',
          'priceWithTax',
          'productId',
          'sku',
          'stockLevel',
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
    final Object? raw_createdAt = rawMap['createdAt'];
    SortOrder? _createdAt;
    if (raw_createdAt != null) {
      _createdAt = _boundaryEnumFromWire<SortOrder>(
        SortOrder.values,
        raw_createdAt,
        (v) => SortOrder.fromWire(v),
        createdAtPointer,
        violations,
        mode: mode,
      );
    }
    final Object? raw_id = rawMap['id'];
    SortOrder? _id;
    if (raw_id != null) {
      _id = _boundaryEnumFromWire<SortOrder>(
        SortOrder.values,
        raw_id,
        (v) => SortOrder.fromWire(v),
        idPointer,
        violations,
        mode: mode,
      );
    }
    final Object? raw_name = rawMap['name'];
    SortOrder? _name;
    if (raw_name != null) {
      _name = _boundaryEnumFromWire<SortOrder>(
        SortOrder.values,
        raw_name,
        (v) => SortOrder.fromWire(v),
        namePointer,
        violations,
        mode: mode,
      );
    }
    final Object? raw_price = rawMap['price'];
    SortOrder? _price;
    if (raw_price != null) {
      _price = _boundaryEnumFromWire<SortOrder>(
        SortOrder.values,
        raw_price,
        (v) => SortOrder.fromWire(v),
        pricePointer,
        violations,
        mode: mode,
      );
    }
    final Object? raw_priceWithTax = rawMap['priceWithTax'];
    SortOrder? _priceWithTax;
    if (raw_priceWithTax != null) {
      _priceWithTax = _boundaryEnumFromWire<SortOrder>(
        SortOrder.values,
        raw_priceWithTax,
        (v) => SortOrder.fromWire(v),
        priceWithTaxPointer,
        violations,
        mode: mode,
      );
    }
    final Object? raw_productId = rawMap['productId'];
    SortOrder? _productId;
    if (raw_productId != null) {
      _productId = _boundaryEnumFromWire<SortOrder>(
        SortOrder.values,
        raw_productId,
        (v) => SortOrder.fromWire(v),
        productIdPointer,
        violations,
        mode: mode,
      );
    }
    final Object? raw_sku = rawMap['sku'];
    SortOrder? _sku;
    if (raw_sku != null) {
      _sku = _boundaryEnumFromWire<SortOrder>(
        SortOrder.values,
        raw_sku,
        (v) => SortOrder.fromWire(v),
        skuPointer,
        violations,
        mode: mode,
      );
    }
    final Object? raw_stockLevel = rawMap['stockLevel'];
    SortOrder? _stockLevel;
    if (raw_stockLevel != null) {
      _stockLevel = _boundaryEnumFromWire<SortOrder>(
        SortOrder.values,
        raw_stockLevel,
        (v) => SortOrder.fromWire(v),
        stockLevelPointer,
        violations,
        mode: mode,
      );
    }
    final Object? raw_updatedAt = rawMap['updatedAt'];
    SortOrder? _updatedAt;
    if (raw_updatedAt != null) {
      _updatedAt = _boundaryEnumFromWire<SortOrder>(
        SortOrder.values,
        raw_updatedAt,
        (v) => SortOrder.fromWire(v),
        updatedAtPointer,
        violations,
        mode: mode,
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ProductVariantSortParameter>(
        targetType: 'ProductVariantSortParameter',
        violations: violations,
      );
    }
    return BoundaryOk<ProductVariantSortParameter>(
      ProductVariantSortParameter.fromTrusted(
        createdAt: _createdAt,
        id: _id,
        name: _name,
        price: _price,
        priceWithTax: _priceWithTax,
        productId: _productId,
        sku: _sku,
        stockLevel: _stockLevel,
        updatedAt: _updatedAt,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ProductVariantSortParameter',
      );
    }
    final map = <String, Object?>{};
    final _createdAt = this.createdAt;
    if (_createdAt != null) {
      map['createdAt'] = _createdAt.toWire();
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id.toWire();
    }
    final _name = this.name;
    if (_name != null) {
      map['name'] = _name.toWire();
    }
    final _price = this.price;
    if (_price != null) {
      map['price'] = _price.toWire();
    }
    final _priceWithTax = this.priceWithTax;
    if (_priceWithTax != null) {
      map['priceWithTax'] = _priceWithTax.toWire();
    }
    final _productId = this.productId;
    if (_productId != null) {
      map['productId'] = _productId.toWire();
    }
    final _sku = this.sku;
    if (_sku != null) {
      map['sku'] = _sku.toWire();
    }
    final _stockLevel = this.stockLevel;
    if (_stockLevel != null) {
      map['stockLevel'] = _stockLevel.toWire();
    }
    final _updatedAt = this.updatedAt;
    if (_updatedAt != null) {
      map['updatedAt'] = _updatedAt.toWire();
    }
    return map;
  }

  static ZorphyBoundaryResult<ProductVariantSortParameter> fromJson(
    Map<String, dynamic> json,
  ) {
    return ProductVariantSortParameter.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ProductVariantSortParameter].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ProductVariantSortParameter, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      createdAtPointer => ZorphyLens<ProductVariantSortParameter, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as SortOrder?),
      ),
      idPointer => ZorphyLens<ProductVariantSortParameter, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as SortOrder?),
      ),
      namePointer => ZorphyLens<ProductVariantSortParameter, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as SortOrder?),
      ),
      pricePointer => ZorphyLens<ProductVariantSortParameter, Object?>(
        path: pricePointer,
        get: (root) => root.price,
        set: (root, value) => root.copyWith(price: value as SortOrder?),
      ),
      priceWithTaxPointer => ZorphyLens<ProductVariantSortParameter, Object?>(
        path: priceWithTaxPointer,
        get: (root) => root.priceWithTax,
        set: (root, value) => root.copyWith(priceWithTax: value as SortOrder?),
      ),
      productIdPointer => ZorphyLens<ProductVariantSortParameter, Object?>(
        path: productIdPointer,
        get: (root) => root.productId,
        set: (root, value) => root.copyWith(productId: value as SortOrder?),
      ),
      skuPointer => ZorphyLens<ProductVariantSortParameter, Object?>(
        path: skuPointer,
        get: (root) => root.sku,
        set: (root, value) => root.copyWith(sku: value as SortOrder?),
      ),
      stockLevelPointer => ZorphyLens<ProductVariantSortParameter, Object?>(
        path: stockLevelPointer,
        get: (root) => root.stockLevel,
        set: (root, value) => root.copyWith(stockLevel: value as SortOrder?),
      ),
      updatedAtPointer => ZorphyLens<ProductVariantSortParameter, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as SortOrder?),
      ),
      _ => null,
    };
  }
}

abstract interface class ProductVariantSortParameterCopyWith {
  ProductVariantSortParameter call({
    Object? createdAt = _sentinel,
    Object? id = _sentinel,
    Object? name = _sentinel,
    Object? price = _sentinel,
    Object? priceWithTax = _sentinel,
    Object? productId = _sentinel,
    Object? sku = _sentinel,
    Object? stockLevel = _sentinel,
    Object? updatedAt = _sentinel,
  });
}

final class _ProductVariantSortParameterCopyWith
    implements ProductVariantSortParameterCopyWith {
  const _ProductVariantSortParameterCopyWith(this._value);

  final ProductVariantSortParameter _value;

  @override
  ProductVariantSortParameter call({
    Object? createdAt = _sentinel,
    Object? id = _sentinel,
    Object? name = _sentinel,
    Object? price = _sentinel,
    Object? priceWithTax = _sentinel,
    Object? productId = _sentinel,
    Object? sku = _sentinel,
    Object? stockLevel = _sentinel,
    Object? updatedAt = _sentinel,
  }) {
    _value;
    return ProductVariantSortParameter.fromTrusted(
      createdAt: _zorphyCopyWithIdentical(createdAt, _sentinel)
          ? _value.createdAt
          : createdAt as SortOrder?,
      id: _zorphyCopyWithIdentical(id, _sentinel)
          ? _value.id
          : id as SortOrder?,
      name: _zorphyCopyWithIdentical(name, _sentinel)
          ? _value.name
          : name as SortOrder?,
      price: _zorphyCopyWithIdentical(price, _sentinel)
          ? _value.price
          : price as SortOrder?,
      priceWithTax: _zorphyCopyWithIdentical(priceWithTax, _sentinel)
          ? _value.priceWithTax
          : priceWithTax as SortOrder?,
      productId: _zorphyCopyWithIdentical(productId, _sentinel)
          ? _value.productId
          : productId as SortOrder?,
      sku: _zorphyCopyWithIdentical(sku, _sentinel)
          ? _value.sku
          : sku as SortOrder?,
      stockLevel: _zorphyCopyWithIdentical(stockLevel, _sentinel)
          ? _value.stockLevel
          : stockLevel as SortOrder?,
      updatedAt: _zorphyCopyWithIdentical(updatedAt, _sentinel)
          ? _value.updatedAt
          : updatedAt as SortOrder?,
    );
  }
}

class ProductVariantSortParameterMockData {
  ProductVariantSortParameterMockData._();

  static ProductVariantSortParameter single({int seed = 0, int depth = 0}) {
    return ProductVariantSortParameter.fromTrusted(
      createdAt: SortOrder.values[seed % SortOrder.values.length],
      id: SortOrder.values[seed % SortOrder.values.length],
      name: SortOrder.values[seed % SortOrder.values.length],
      price: SortOrder.values[seed % SortOrder.values.length],
      priceWithTax: SortOrder.values[seed % SortOrder.values.length],
      productId: SortOrder.values[seed % SortOrder.values.length],
      sku: SortOrder.values[seed % SortOrder.values.length],
      stockLevel: SortOrder.values[seed % SortOrder.values.length],
      updatedAt: SortOrder.values[seed % SortOrder.values.length],
    );
  }

  static ProductVariantSortParameter? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ProductVariantSortParameter> list({int count = 10}) {
    return List<ProductVariantSortParameter>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ProductVariantSortParameterWireFixtures {
  ProductVariantSortParameterWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ProductVariantSortParameterMockData.single(seed: seed).toWire();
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

/// Typed lenses over [ProductVariantSortParameter] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ProductVariantSortParameter.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ProductVariantSortParameterLenses {
  const ProductVariantSortParameterLenses();

  ZorphyLens<ProductVariantSortParameter, SortOrder?> get createdAt =>
      const ZorphyLens<ProductVariantSortParameter, SortOrder?>(
        path: ProductVariantSortParameter.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static SortOrder? _getCreatedAt(ProductVariantSortParameter root) =>
      root.createdAt;

  static ProductVariantSortParameter _setCreatedAt(
    ProductVariantSortParameter root,
    SortOrder? value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<ProductVariantSortParameter, SortOrder?> get id =>
      const ZorphyLens<ProductVariantSortParameter, SortOrder?>(
        path: ProductVariantSortParameter.idPointer,
        get: _getId,
        set: _setId,
      );

  static SortOrder? _getId(ProductVariantSortParameter root) => root.id;

  static ProductVariantSortParameter _setId(
    ProductVariantSortParameter root,
    SortOrder? value,
  ) => root.copyWith(id: value);

  ZorphyLens<ProductVariantSortParameter, SortOrder?> get name =>
      const ZorphyLens<ProductVariantSortParameter, SortOrder?>(
        path: ProductVariantSortParameter.namePointer,
        get: _getName,
        set: _setName,
      );

  static SortOrder? _getName(ProductVariantSortParameter root) => root.name;

  static ProductVariantSortParameter _setName(
    ProductVariantSortParameter root,
    SortOrder? value,
  ) => root.copyWith(name: value);

  ZorphyLens<ProductVariantSortParameter, SortOrder?> get price =>
      const ZorphyLens<ProductVariantSortParameter, SortOrder?>(
        path: ProductVariantSortParameter.pricePointer,
        get: _getPrice,
        set: _setPrice,
      );

  static SortOrder? _getPrice(ProductVariantSortParameter root) => root.price;

  static ProductVariantSortParameter _setPrice(
    ProductVariantSortParameter root,
    SortOrder? value,
  ) => root.copyWith(price: value);

  ZorphyLens<ProductVariantSortParameter, SortOrder?> get priceWithTax =>
      const ZorphyLens<ProductVariantSortParameter, SortOrder?>(
        path: ProductVariantSortParameter.priceWithTaxPointer,
        get: _getPriceWithTax,
        set: _setPriceWithTax,
      );

  static SortOrder? _getPriceWithTax(ProductVariantSortParameter root) =>
      root.priceWithTax;

  static ProductVariantSortParameter _setPriceWithTax(
    ProductVariantSortParameter root,
    SortOrder? value,
  ) => root.copyWith(priceWithTax: value);

  ZorphyLens<ProductVariantSortParameter, SortOrder?> get productId =>
      const ZorphyLens<ProductVariantSortParameter, SortOrder?>(
        path: ProductVariantSortParameter.productIdPointer,
        get: _getProductId,
        set: _setProductId,
      );

  static SortOrder? _getProductId(ProductVariantSortParameter root) =>
      root.productId;

  static ProductVariantSortParameter _setProductId(
    ProductVariantSortParameter root,
    SortOrder? value,
  ) => root.copyWith(productId: value);

  ZorphyLens<ProductVariantSortParameter, SortOrder?> get sku =>
      const ZorphyLens<ProductVariantSortParameter, SortOrder?>(
        path: ProductVariantSortParameter.skuPointer,
        get: _getSku,
        set: _setSku,
      );

  static SortOrder? _getSku(ProductVariantSortParameter root) => root.sku;

  static ProductVariantSortParameter _setSku(
    ProductVariantSortParameter root,
    SortOrder? value,
  ) => root.copyWith(sku: value);

  ZorphyLens<ProductVariantSortParameter, SortOrder?> get stockLevel =>
      const ZorphyLens<ProductVariantSortParameter, SortOrder?>(
        path: ProductVariantSortParameter.stockLevelPointer,
        get: _getStockLevel,
        set: _setStockLevel,
      );

  static SortOrder? _getStockLevel(ProductVariantSortParameter root) =>
      root.stockLevel;

  static ProductVariantSortParameter _setStockLevel(
    ProductVariantSortParameter root,
    SortOrder? value,
  ) => root.copyWith(stockLevel: value);

  ZorphyLens<ProductVariantSortParameter, SortOrder?> get updatedAt =>
      const ZorphyLens<ProductVariantSortParameter, SortOrder?>(
        path: ProductVariantSortParameter.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static SortOrder? _getUpdatedAt(ProductVariantSortParameter root) =>
      root.updatedAt;

  static ProductVariantSortParameter _setUpdatedAt(
    ProductVariantSortParameter root,
    SortOrder? value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [ProductVariantSortParameter] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ProductVariantSortParameterFields.all`.
abstract final class ProductVariantSortParameterFields {
  static const ZorphyField<ProductVariantSortParameter, SortOrder?> createdAt =
      ZorphyField<ProductVariantSortParameter, SortOrder?>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: ProductVariantSortParameter.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<ProductVariantSortParameter, SortOrder?> id =
      ZorphyField<ProductVariantSortParameter, SortOrder?>(
        name: 'id',
        jsonKey: 'id',
        pointer: ProductVariantSortParameter.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<ProductVariantSortParameter, SortOrder?> name =
      ZorphyField<ProductVariantSortParameter, SortOrder?>(
        name: 'name',
        jsonKey: 'name',
        pointer: ProductVariantSortParameter.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<ProductVariantSortParameter, SortOrder?> price =
      ZorphyField<ProductVariantSortParameter, SortOrder?>(
        name: 'price',
        jsonKey: 'price',
        pointer: ProductVariantSortParameter.pricePointer,
        get: _getPrice,
        set: _setPrice,
      );

  static const ZorphyField<ProductVariantSortParameter, SortOrder?>
  priceWithTax = ZorphyField<ProductVariantSortParameter, SortOrder?>(
    name: 'priceWithTax',
    jsonKey: 'priceWithTax',
    pointer: ProductVariantSortParameter.priceWithTaxPointer,
    get: _getPriceWithTax,
    set: _setPriceWithTax,
  );

  static const ZorphyField<ProductVariantSortParameter, SortOrder?> productId =
      ZorphyField<ProductVariantSortParameter, SortOrder?>(
        name: 'productId',
        jsonKey: 'productId',
        pointer: ProductVariantSortParameter.productIdPointer,
        get: _getProductId,
        set: _setProductId,
      );

  static const ZorphyField<ProductVariantSortParameter, SortOrder?> sku =
      ZorphyField<ProductVariantSortParameter, SortOrder?>(
        name: 'sku',
        jsonKey: 'sku',
        pointer: ProductVariantSortParameter.skuPointer,
        get: _getSku,
        set: _setSku,
      );

  static const ZorphyField<ProductVariantSortParameter, SortOrder?> stockLevel =
      ZorphyField<ProductVariantSortParameter, SortOrder?>(
        name: 'stockLevel',
        jsonKey: 'stockLevel',
        pointer: ProductVariantSortParameter.stockLevelPointer,
        get: _getStockLevel,
        set: _setStockLevel,
      );

  static const ZorphyField<ProductVariantSortParameter, SortOrder?> updatedAt =
      ZorphyField<ProductVariantSortParameter, SortOrder?>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: ProductVariantSortParameter.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<ProductVariantSortParameter, Object?>> all =
      List.unmodifiable([
        createdAt.asObject,
        id.asObject,
        name.asObject,
        price.asObject,
        priceWithTax.asObject,
        productId.asObject,
        sku.asObject,
        stockLevel.asObject,
        updatedAt.asObject,
      ]);

  static SortOrder? _getCreatedAt(ProductVariantSortParameter root) =>
      root.createdAt;

  static ProductVariantSortParameter _setCreatedAt(
    ProductVariantSortParameter root,
    SortOrder? value,
  ) => root.copyWith(createdAt: value);

  static SortOrder? _getId(ProductVariantSortParameter root) => root.id;

  static ProductVariantSortParameter _setId(
    ProductVariantSortParameter root,
    SortOrder? value,
  ) => root.copyWith(id: value);

  static SortOrder? _getName(ProductVariantSortParameter root) => root.name;

  static ProductVariantSortParameter _setName(
    ProductVariantSortParameter root,
    SortOrder? value,
  ) => root.copyWith(name: value);

  static SortOrder? _getPrice(ProductVariantSortParameter root) => root.price;

  static ProductVariantSortParameter _setPrice(
    ProductVariantSortParameter root,
    SortOrder? value,
  ) => root.copyWith(price: value);

  static SortOrder? _getPriceWithTax(ProductVariantSortParameter root) =>
      root.priceWithTax;

  static ProductVariantSortParameter _setPriceWithTax(
    ProductVariantSortParameter root,
    SortOrder? value,
  ) => root.copyWith(priceWithTax: value);

  static SortOrder? _getProductId(ProductVariantSortParameter root) =>
      root.productId;

  static ProductVariantSortParameter _setProductId(
    ProductVariantSortParameter root,
    SortOrder? value,
  ) => root.copyWith(productId: value);

  static SortOrder? _getSku(ProductVariantSortParameter root) => root.sku;

  static ProductVariantSortParameter _setSku(
    ProductVariantSortParameter root,
    SortOrder? value,
  ) => root.copyWith(sku: value);

  static SortOrder? _getStockLevel(ProductVariantSortParameter root) =>
      root.stockLevel;

  static ProductVariantSortParameter _setStockLevel(
    ProductVariantSortParameter root,
    SortOrder? value,
  ) => root.copyWith(stockLevel: value);

  static SortOrder? _getUpdatedAt(ProductVariantSortParameter root) =>
      root.updatedAt;

  static ProductVariantSortParameter _setUpdatedAt(
    ProductVariantSortParameter root,
    SortOrder? value,
  ) => root.copyWith(updatedAt: value);
}

/// The reflection-free value descriptor for [ProductVariantSortParameter] (arrrrny/zorphy#1167).
final class _ProductVariantSortParameterDescriptor
    implements ZorphyValueDescriptor<ProductVariantSortParameter> {
  const _ProductVariantSortParameterDescriptor._();

  static final List<ZorphyDescriptorField<ProductVariantSortParameter, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ProductVariantSortParameter, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as SortOrder?),
    )),
    (ZorphyDescriptorField<ProductVariantSortParameter, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as SortOrder?),
    )),
    (ZorphyDescriptorField<ProductVariantSortParameter, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as SortOrder?),
    )),
    (ZorphyDescriptorField<ProductVariantSortParameter, Object?>(
      'price',
      (entity) => entity.price,
      (entity, value) => entity.copyWith(price: value as SortOrder?),
    )),
    (ZorphyDescriptorField<ProductVariantSortParameter, Object?>(
      'priceWithTax',
      (entity) => entity.priceWithTax,
      (entity, value) => entity.copyWith(priceWithTax: value as SortOrder?),
    )),
    (ZorphyDescriptorField<ProductVariantSortParameter, Object?>(
      'productId',
      (entity) => entity.productId,
      (entity, value) => entity.copyWith(productId: value as SortOrder?),
    )),
    (ZorphyDescriptorField<ProductVariantSortParameter, Object?>(
      'sku',
      (entity) => entity.sku,
      (entity, value) => entity.copyWith(sku: value as SortOrder?),
    )),
    (ZorphyDescriptorField<ProductVariantSortParameter, Object?>(
      'stockLevel',
      (entity) => entity.stockLevel,
      (entity, value) => entity.copyWith(stockLevel: value as SortOrder?),
    )),
    (ZorphyDescriptorField<ProductVariantSortParameter, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as SortOrder?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ProductVariantSortParameter.createdAtPointer,
    ProductVariantSortParameter.idPointer,
    ProductVariantSortParameter.namePointer,
    ProductVariantSortParameter.pricePointer,
    ProductVariantSortParameter.priceWithTaxPointer,
    ProductVariantSortParameter.productIdPointer,
    ProductVariantSortParameter.skuPointer,
    ProductVariantSortParameter.stockLevelPointer,
    ProductVariantSortParameter.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ProductVariantSortParameter.createdAtPointer,
    ProductVariantSortParameter.idPointer,
    ProductVariantSortParameter.namePointer,
    ProductVariantSortParameter.pricePointer,
    ProductVariantSortParameter.priceWithTaxPointer,
    ProductVariantSortParameter.productIdPointer,
    ProductVariantSortParameter.skuPointer,
    ProductVariantSortParameter.stockLevelPointer,
    ProductVariantSortParameter.updatedAtPointer,
  ];

  String get typeName {
    return 'ProductVariantSortParameter';
  }

  List<ZorphyDescriptorField<ProductVariantSortParameter, Object?>> get fields {
    return [
      ZorphyDescriptorField<ProductVariantSortParameter, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as SortOrder?),
      ),
      ZorphyDescriptorField<ProductVariantSortParameter, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as SortOrder?),
      ),
      ZorphyDescriptorField<ProductVariantSortParameter, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as SortOrder?),
      ),
      ZorphyDescriptorField<ProductVariantSortParameter, Object?>(
        'price',
        (entity) => entity.price,
        (entity, value) => entity.copyWith(price: value as SortOrder?),
      ),
      ZorphyDescriptorField<ProductVariantSortParameter, Object?>(
        'priceWithTax',
        (entity) => entity.priceWithTax,
        (entity, value) => entity.copyWith(priceWithTax: value as SortOrder?),
      ),
      ZorphyDescriptorField<ProductVariantSortParameter, Object?>(
        'productId',
        (entity) => entity.productId,
        (entity, value) => entity.copyWith(productId: value as SortOrder?),
      ),
      ZorphyDescriptorField<ProductVariantSortParameter, Object?>(
        'sku',
        (entity) => entity.sku,
        (entity, value) => entity.copyWith(sku: value as SortOrder?),
      ),
      ZorphyDescriptorField<ProductVariantSortParameter, Object?>(
        'stockLevel',
        (entity) => entity.stockLevel,
        (entity, value) => entity.copyWith(stockLevel: value as SortOrder?),
      ),
      ZorphyDescriptorField<ProductVariantSortParameter, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as SortOrder?),
      ),
    ];
  }

  Map<String, Object?> toWire(ProductVariantSortParameter entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ProductVariantSortParameter> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ProductVariantSortParameter.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ProductVariantSortParameter, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<ProductVariantSortParameter, Object?>?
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
