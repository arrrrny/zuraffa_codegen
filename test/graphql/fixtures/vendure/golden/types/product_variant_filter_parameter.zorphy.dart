// dart format width=80
part of 'product_variant_filter_parameter.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class ProductVariantFilterParameter
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const ProductVariantFilterParameter.fromTrusted({
    this.createdAt,
    this.currencyCode,
    this.id,
    this.languageCode,
    this.name,
    this.price,
    this.priceWithTax,
    this.productId,
    this.sku,
    this.stockLevel,
    this.updatedAt,
  });

  final DateOperators? createdAt;

  final StringOperators? currencyCode;

  final IDOperators? id;

  final StringOperators? languageCode;

  final StringOperators? name;

  final NumberOperators? price;

  final NumberOperators? priceWithTax;

  final IDOperators? productId;

  final StringOperators? sku;

  final StringOperators? stockLevel;

  final DateOperators? updatedAt;

  static const ProductVariantFilterParameterLenses lenses =
      ProductVariantFilterParameterLenses();

  static const ZorphyValueDescriptor<ProductVariantFilterParameter> descriptor =
      _ProductVariantFilterParameterDescriptor._();

  static const String createdAtPointer = '/createdAt';

  static const String currencyCodePointer = '/currencyCode';

  static const String idPointer = '/id';

  static const String languageCodePointer = '/languageCode';

  static const String namePointer = '/name';

  static const String pricePointer = '/price';

  static const String priceWithTaxPointer = '/priceWithTax';

  static const String productIdPointer = '/productId';

  static const String skuPointer = '/sku';

  static const String stockLevelPointer = '/stockLevel';

  static const String updatedAtPointer = '/updatedAt';

  ProductVariantFilterParameterCopyWith get copyWith =>
      _ProductVariantFilterParameterCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProductVariantFilterParameter &&
        this.createdAt == other.createdAt &&
        this.currencyCode == other.currencyCode &&
        this.id == other.id &&
        this.languageCode == other.languageCode &&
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
    currencyCode,
    id,
    languageCode,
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
      'ProductVariantFilterParameter(createdAt: ${createdAt}, currencyCode: ${currencyCode}, id: ${id}, languageCode: ${languageCode}, name: ${name}, price: ${price}, priceWithTax: ${priceWithTax}, productId: ${productId}, sku: ${sku}, stockLevel: ${stockLevel}, updatedAt: ${updatedAt})';

  static ZorphyBoundaryResult<ProductVariantFilterParameter> fromWire(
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
      return BoundaryErr<ProductVariantFilterParameter>(
        targetType: 'ProductVariantFilterParameter',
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
          'currencyCode',
          'id',
          'languageCode',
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
    final Object? raw_languageCode = rawMap['languageCode'];
    StringOperators? _languageCode;
    if (raw_languageCode != null) {
      final map_languageCode = _boundaryObject(
        raw_languageCode,
        languageCodePointer,
        violations,
      );
      if (map_languageCode != null) {
        StringOperators.fromWire(
          map_languageCode,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _languageCode = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, languageCodePointer),
          ),
        );
      }
    }
    final Object? raw_name = rawMap['name'];
    StringOperators? _name;
    if (raw_name != null) {
      final map_name = _boundaryObject(raw_name, namePointer, violations);
      if (map_name != null) {
        StringOperators.fromWire(
          map_name,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _name = value;
          },
          (error) =>
              violations.addAll(_boundaryPrefix(error.violations, namePointer)),
        );
      }
    }
    final Object? raw_price = rawMap['price'];
    NumberOperators? _price;
    if (raw_price != null) {
      final map_price = _boundaryObject(raw_price, pricePointer, violations);
      if (map_price != null) {
        NumberOperators.fromWire(
          map_price,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _price = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, pricePointer),
          ),
        );
      }
    }
    final Object? raw_priceWithTax = rawMap['priceWithTax'];
    NumberOperators? _priceWithTax;
    if (raw_priceWithTax != null) {
      final map_priceWithTax = _boundaryObject(
        raw_priceWithTax,
        priceWithTaxPointer,
        violations,
      );
      if (map_priceWithTax != null) {
        NumberOperators.fromWire(
          map_priceWithTax,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _priceWithTax = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, priceWithTaxPointer),
          ),
        );
      }
    }
    final Object? raw_productId = rawMap['productId'];
    IDOperators? _productId;
    if (raw_productId != null) {
      final map_productId = _boundaryObject(
        raw_productId,
        productIdPointer,
        violations,
      );
      if (map_productId != null) {
        IDOperators.fromWire(
          map_productId,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _productId = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, productIdPointer),
          ),
        );
      }
    }
    final Object? raw_sku = rawMap['sku'];
    StringOperators? _sku;
    if (raw_sku != null) {
      final map_sku = _boundaryObject(raw_sku, skuPointer, violations);
      if (map_sku != null) {
        StringOperators.fromWire(
          map_sku,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _sku = value;
          },
          (error) =>
              violations.addAll(_boundaryPrefix(error.violations, skuPointer)),
        );
      }
    }
    final Object? raw_stockLevel = rawMap['stockLevel'];
    StringOperators? _stockLevel;
    if (raw_stockLevel != null) {
      final map_stockLevel = _boundaryObject(
        raw_stockLevel,
        stockLevelPointer,
        violations,
      );
      if (map_stockLevel != null) {
        StringOperators.fromWire(
          map_stockLevel,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _stockLevel = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, stockLevelPointer),
          ),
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
      return BoundaryErr<ProductVariantFilterParameter>(
        targetType: 'ProductVariantFilterParameter',
        violations: violations,
      );
    }
    return BoundaryOk<ProductVariantFilterParameter>(
      ProductVariantFilterParameter.fromTrusted(
        createdAt: _createdAt,
        currencyCode: _currencyCode,
        id: _id,
        languageCode: _languageCode,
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ProductVariantFilterParameter',
      );
    }
    final map = <String, Object?>{};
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
    final _languageCode = this.languageCode;
    if (_languageCode != null) {
      map['languageCode'] = _languageCode.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    final _name = this.name;
    if (_name != null) {
      map['name'] = _name.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _price = this.price;
    if (_price != null) {
      map['price'] = _price.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _priceWithTax = this.priceWithTax;
    if (_priceWithTax != null) {
      map['priceWithTax'] = _priceWithTax.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    final _productId = this.productId;
    if (_productId != null) {
      map['productId'] = _productId.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    final _sku = this.sku;
    if (_sku != null) {
      map['sku'] = _sku.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _stockLevel = this.stockLevel;
    if (_stockLevel != null) {
      map['stockLevel'] = _stockLevel.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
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

  static ZorphyBoundaryResult<ProductVariantFilterParameter> fromJson(
    Map<String, dynamic> json,
  ) {
    return ProductVariantFilterParameter.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ProductVariantFilterParameter].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ProductVariantFilterParameter, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      createdAtPointer => ZorphyLens<ProductVariantFilterParameter, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateOperators?),
      ),
      currencyCodePointer => ZorphyLens<ProductVariantFilterParameter, Object?>(
        path: currencyCodePointer,
        get: (root) => root.currencyCode,
        set: (root, value) =>
            root.copyWith(currencyCode: value as StringOperators?),
      ),
      idPointer => ZorphyLens<ProductVariantFilterParameter, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as IDOperators?),
      ),
      languageCodePointer => ZorphyLens<ProductVariantFilterParameter, Object?>(
        path: languageCodePointer,
        get: (root) => root.languageCode,
        set: (root, value) =>
            root.copyWith(languageCode: value as StringOperators?),
      ),
      namePointer => ZorphyLens<ProductVariantFilterParameter, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as StringOperators?),
      ),
      pricePointer => ZorphyLens<ProductVariantFilterParameter, Object?>(
        path: pricePointer,
        get: (root) => root.price,
        set: (root, value) => root.copyWith(price: value as NumberOperators?),
      ),
      priceWithTaxPointer => ZorphyLens<ProductVariantFilterParameter, Object?>(
        path: priceWithTaxPointer,
        get: (root) => root.priceWithTax,
        set: (root, value) =>
            root.copyWith(priceWithTax: value as NumberOperators?),
      ),
      productIdPointer => ZorphyLens<ProductVariantFilterParameter, Object?>(
        path: productIdPointer,
        get: (root) => root.productId,
        set: (root, value) => root.copyWith(productId: value as IDOperators?),
      ),
      skuPointer => ZorphyLens<ProductVariantFilterParameter, Object?>(
        path: skuPointer,
        get: (root) => root.sku,
        set: (root, value) => root.copyWith(sku: value as StringOperators?),
      ),
      stockLevelPointer => ZorphyLens<ProductVariantFilterParameter, Object?>(
        path: stockLevelPointer,
        get: (root) => root.stockLevel,
        set: (root, value) =>
            root.copyWith(stockLevel: value as StringOperators?),
      ),
      updatedAtPointer => ZorphyLens<ProductVariantFilterParameter, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateOperators?),
      ),
      _ => null,
    };
  }
}

abstract interface class ProductVariantFilterParameterCopyWith {
  ProductVariantFilterParameter call({
    Object? createdAt = _sentinel,
    Object? currencyCode = _sentinel,
    Object? id = _sentinel,
    Object? languageCode = _sentinel,
    Object? name = _sentinel,
    Object? price = _sentinel,
    Object? priceWithTax = _sentinel,
    Object? productId = _sentinel,
    Object? sku = _sentinel,
    Object? stockLevel = _sentinel,
    Object? updatedAt = _sentinel,
  });
}

final class _ProductVariantFilterParameterCopyWith
    implements ProductVariantFilterParameterCopyWith {
  const _ProductVariantFilterParameterCopyWith(this._value);

  final ProductVariantFilterParameter _value;

  @override
  ProductVariantFilterParameter call({
    Object? createdAt = _sentinel,
    Object? currencyCode = _sentinel,
    Object? id = _sentinel,
    Object? languageCode = _sentinel,
    Object? name = _sentinel,
    Object? price = _sentinel,
    Object? priceWithTax = _sentinel,
    Object? productId = _sentinel,
    Object? sku = _sentinel,
    Object? stockLevel = _sentinel,
    Object? updatedAt = _sentinel,
  }) {
    _value;
    return ProductVariantFilterParameter.fromTrusted(
      createdAt: _zorphyCopyWithIdentical(createdAt, _sentinel)
          ? _value.createdAt
          : createdAt as DateOperators?,
      currencyCode: _zorphyCopyWithIdentical(currencyCode, _sentinel)
          ? _value.currencyCode
          : currencyCode as StringOperators?,
      id: _zorphyCopyWithIdentical(id, _sentinel)
          ? _value.id
          : id as IDOperators?,
      languageCode: _zorphyCopyWithIdentical(languageCode, _sentinel)
          ? _value.languageCode
          : languageCode as StringOperators?,
      name: _zorphyCopyWithIdentical(name, _sentinel)
          ? _value.name
          : name as StringOperators?,
      price: _zorphyCopyWithIdentical(price, _sentinel)
          ? _value.price
          : price as NumberOperators?,
      priceWithTax: _zorphyCopyWithIdentical(priceWithTax, _sentinel)
          ? _value.priceWithTax
          : priceWithTax as NumberOperators?,
      productId: _zorphyCopyWithIdentical(productId, _sentinel)
          ? _value.productId
          : productId as IDOperators?,
      sku: _zorphyCopyWithIdentical(sku, _sentinel)
          ? _value.sku
          : sku as StringOperators?,
      stockLevel: _zorphyCopyWithIdentical(stockLevel, _sentinel)
          ? _value.stockLevel
          : stockLevel as StringOperators?,
      updatedAt: _zorphyCopyWithIdentical(updatedAt, _sentinel)
          ? _value.updatedAt
          : updatedAt as DateOperators?,
    );
  }
}

class ProductVariantFilterParameterMockData {
  ProductVariantFilterParameterMockData._();

  static ProductVariantFilterParameter single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ProductVariantFilterParameterMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ProductVariantFilterParameter.fromTrusted(
      createdAt: DateOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      currencyCode: StringOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      id: IDOperatorsMockData.maybeSingle(seed: seed, depth: depth + 1),
      languageCode: StringOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      name: StringOperatorsMockData.maybeSingle(seed: seed, depth: depth + 1),
      price: NumberOperatorsMockData.maybeSingle(seed: seed, depth: depth + 1),
      priceWithTax: NumberOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      productId: IDOperatorsMockData.maybeSingle(seed: seed, depth: depth + 1),
      sku: StringOperatorsMockData.maybeSingle(seed: seed, depth: depth + 1),
      stockLevel: StringOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      updatedAt: DateOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static ProductVariantFilterParameter? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ProductVariantFilterParameter> list({int count = 10}) {
    return List<ProductVariantFilterParameter>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ProductVariantFilterParameterWireFixtures {
  ProductVariantFilterParameterWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ProductVariantFilterParameterMockData.single(seed: seed).toWire();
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

/// Typed lenses over [ProductVariantFilterParameter] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ProductVariantFilterParameter.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ProductVariantFilterParameterLenses {
  const ProductVariantFilterParameterLenses();

  ZorphyLens<ProductVariantFilterParameter, DateOperators?> get createdAt =>
      const ZorphyLens<ProductVariantFilterParameter, DateOperators?>(
        path: ProductVariantFilterParameter.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateOperators? _getCreatedAt(ProductVariantFilterParameter root) =>
      root.createdAt;

  static ProductVariantFilterParameter _setCreatedAt(
    ProductVariantFilterParameter root,
    DateOperators? value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<ProductVariantFilterParameter, StringOperators?>
  get currencyCode =>
      const ZorphyLens<ProductVariantFilterParameter, StringOperators?>(
        path: ProductVariantFilterParameter.currencyCodePointer,
        get: _getCurrencyCode,
        set: _setCurrencyCode,
      );

  static StringOperators? _getCurrencyCode(
    ProductVariantFilterParameter root,
  ) => root.currencyCode;

  static ProductVariantFilterParameter _setCurrencyCode(
    ProductVariantFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(currencyCode: value);

  ZorphyLens<ProductVariantFilterParameter, IDOperators?> get id =>
      const ZorphyLens<ProductVariantFilterParameter, IDOperators?>(
        path: ProductVariantFilterParameter.idPointer,
        get: _getId,
        set: _setId,
      );

  static IDOperators? _getId(ProductVariantFilterParameter root) => root.id;

  static ProductVariantFilterParameter _setId(
    ProductVariantFilterParameter root,
    IDOperators? value,
  ) => root.copyWith(id: value);

  ZorphyLens<ProductVariantFilterParameter, StringOperators?>
  get languageCode =>
      const ZorphyLens<ProductVariantFilterParameter, StringOperators?>(
        path: ProductVariantFilterParameter.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static StringOperators? _getLanguageCode(
    ProductVariantFilterParameter root,
  ) => root.languageCode;

  static ProductVariantFilterParameter _setLanguageCode(
    ProductVariantFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<ProductVariantFilterParameter, StringOperators?> get name =>
      const ZorphyLens<ProductVariantFilterParameter, StringOperators?>(
        path: ProductVariantFilterParameter.namePointer,
        get: _getName,
        set: _setName,
      );

  static StringOperators? _getName(ProductVariantFilterParameter root) =>
      root.name;

  static ProductVariantFilterParameter _setName(
    ProductVariantFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(name: value);

  ZorphyLens<ProductVariantFilterParameter, NumberOperators?> get price =>
      const ZorphyLens<ProductVariantFilterParameter, NumberOperators?>(
        path: ProductVariantFilterParameter.pricePointer,
        get: _getPrice,
        set: _setPrice,
      );

  static NumberOperators? _getPrice(ProductVariantFilterParameter root) =>
      root.price;

  static ProductVariantFilterParameter _setPrice(
    ProductVariantFilterParameter root,
    NumberOperators? value,
  ) => root.copyWith(price: value);

  ZorphyLens<ProductVariantFilterParameter, NumberOperators?>
  get priceWithTax =>
      const ZorphyLens<ProductVariantFilterParameter, NumberOperators?>(
        path: ProductVariantFilterParameter.priceWithTaxPointer,
        get: _getPriceWithTax,
        set: _setPriceWithTax,
      );

  static NumberOperators? _getPriceWithTax(
    ProductVariantFilterParameter root,
  ) => root.priceWithTax;

  static ProductVariantFilterParameter _setPriceWithTax(
    ProductVariantFilterParameter root,
    NumberOperators? value,
  ) => root.copyWith(priceWithTax: value);

  ZorphyLens<ProductVariantFilterParameter, IDOperators?> get productId =>
      const ZorphyLens<ProductVariantFilterParameter, IDOperators?>(
        path: ProductVariantFilterParameter.productIdPointer,
        get: _getProductId,
        set: _setProductId,
      );

  static IDOperators? _getProductId(ProductVariantFilterParameter root) =>
      root.productId;

  static ProductVariantFilterParameter _setProductId(
    ProductVariantFilterParameter root,
    IDOperators? value,
  ) => root.copyWith(productId: value);

  ZorphyLens<ProductVariantFilterParameter, StringOperators?> get sku =>
      const ZorphyLens<ProductVariantFilterParameter, StringOperators?>(
        path: ProductVariantFilterParameter.skuPointer,
        get: _getSku,
        set: _setSku,
      );

  static StringOperators? _getSku(ProductVariantFilterParameter root) =>
      root.sku;

  static ProductVariantFilterParameter _setSku(
    ProductVariantFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(sku: value);

  ZorphyLens<ProductVariantFilterParameter, StringOperators?> get stockLevel =>
      const ZorphyLens<ProductVariantFilterParameter, StringOperators?>(
        path: ProductVariantFilterParameter.stockLevelPointer,
        get: _getStockLevel,
        set: _setStockLevel,
      );

  static StringOperators? _getStockLevel(ProductVariantFilterParameter root) =>
      root.stockLevel;

  static ProductVariantFilterParameter _setStockLevel(
    ProductVariantFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(stockLevel: value);

  ZorphyLens<ProductVariantFilterParameter, DateOperators?> get updatedAt =>
      const ZorphyLens<ProductVariantFilterParameter, DateOperators?>(
        path: ProductVariantFilterParameter.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateOperators? _getUpdatedAt(ProductVariantFilterParameter root) =>
      root.updatedAt;

  static ProductVariantFilterParameter _setUpdatedAt(
    ProductVariantFilterParameter root,
    DateOperators? value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [ProductVariantFilterParameter] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ProductVariantFilterParameterFields.all`.
abstract final class ProductVariantFilterParameterFields {
  static const ZorphyField<ProductVariantFilterParameter, DateOperators?>
  createdAt = ZorphyField<ProductVariantFilterParameter, DateOperators?>(
    name: 'createdAt',
    jsonKey: 'createdAt',
    pointer: ProductVariantFilterParameter.createdAtPointer,
    get: _getCreatedAt,
    set: _setCreatedAt,
  );

  static const ZorphyField<ProductVariantFilterParameter, StringOperators?>
  currencyCode = ZorphyField<ProductVariantFilterParameter, StringOperators?>(
    name: 'currencyCode',
    jsonKey: 'currencyCode',
    pointer: ProductVariantFilterParameter.currencyCodePointer,
    get: _getCurrencyCode,
    set: _setCurrencyCode,
  );

  static const ZorphyField<ProductVariantFilterParameter, IDOperators?> id =
      ZorphyField<ProductVariantFilterParameter, IDOperators?>(
        name: 'id',
        jsonKey: 'id',
        pointer: ProductVariantFilterParameter.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<ProductVariantFilterParameter, StringOperators?>
  languageCode = ZorphyField<ProductVariantFilterParameter, StringOperators?>(
    name: 'languageCode',
    jsonKey: 'languageCode',
    pointer: ProductVariantFilterParameter.languageCodePointer,
    get: _getLanguageCode,
    set: _setLanguageCode,
  );

  static const ZorphyField<ProductVariantFilterParameter, StringOperators?>
  name = ZorphyField<ProductVariantFilterParameter, StringOperators?>(
    name: 'name',
    jsonKey: 'name',
    pointer: ProductVariantFilterParameter.namePointer,
    get: _getName,
    set: _setName,
  );

  static const ZorphyField<ProductVariantFilterParameter, NumberOperators?>
  price = ZorphyField<ProductVariantFilterParameter, NumberOperators?>(
    name: 'price',
    jsonKey: 'price',
    pointer: ProductVariantFilterParameter.pricePointer,
    get: _getPrice,
    set: _setPrice,
  );

  static const ZorphyField<ProductVariantFilterParameter, NumberOperators?>
  priceWithTax = ZorphyField<ProductVariantFilterParameter, NumberOperators?>(
    name: 'priceWithTax',
    jsonKey: 'priceWithTax',
    pointer: ProductVariantFilterParameter.priceWithTaxPointer,
    get: _getPriceWithTax,
    set: _setPriceWithTax,
  );

  static const ZorphyField<ProductVariantFilterParameter, IDOperators?>
  productId = ZorphyField<ProductVariantFilterParameter, IDOperators?>(
    name: 'productId',
    jsonKey: 'productId',
    pointer: ProductVariantFilterParameter.productIdPointer,
    get: _getProductId,
    set: _setProductId,
  );

  static const ZorphyField<ProductVariantFilterParameter, StringOperators?>
  sku = ZorphyField<ProductVariantFilterParameter, StringOperators?>(
    name: 'sku',
    jsonKey: 'sku',
    pointer: ProductVariantFilterParameter.skuPointer,
    get: _getSku,
    set: _setSku,
  );

  static const ZorphyField<ProductVariantFilterParameter, StringOperators?>
  stockLevel = ZorphyField<ProductVariantFilterParameter, StringOperators?>(
    name: 'stockLevel',
    jsonKey: 'stockLevel',
    pointer: ProductVariantFilterParameter.stockLevelPointer,
    get: _getStockLevel,
    set: _setStockLevel,
  );

  static const ZorphyField<ProductVariantFilterParameter, DateOperators?>
  updatedAt = ZorphyField<ProductVariantFilterParameter, DateOperators?>(
    name: 'updatedAt',
    jsonKey: 'updatedAt',
    pointer: ProductVariantFilterParameter.updatedAtPointer,
    get: _getUpdatedAt,
    set: _setUpdatedAt,
  );

  static final List<ZorphyField<ProductVariantFilterParameter, Object?>> all =
      List.unmodifiable([
        createdAt.asObject,
        currencyCode.asObject,
        id.asObject,
        languageCode.asObject,
        name.asObject,
        price.asObject,
        priceWithTax.asObject,
        productId.asObject,
        sku.asObject,
        stockLevel.asObject,
        updatedAt.asObject,
      ]);

  static DateOperators? _getCreatedAt(ProductVariantFilterParameter root) =>
      root.createdAt;

  static ProductVariantFilterParameter _setCreatedAt(
    ProductVariantFilterParameter root,
    DateOperators? value,
  ) => root.copyWith(createdAt: value);

  static StringOperators? _getCurrencyCode(
    ProductVariantFilterParameter root,
  ) => root.currencyCode;

  static ProductVariantFilterParameter _setCurrencyCode(
    ProductVariantFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(currencyCode: value);

  static IDOperators? _getId(ProductVariantFilterParameter root) => root.id;

  static ProductVariantFilterParameter _setId(
    ProductVariantFilterParameter root,
    IDOperators? value,
  ) => root.copyWith(id: value);

  static StringOperators? _getLanguageCode(
    ProductVariantFilterParameter root,
  ) => root.languageCode;

  static ProductVariantFilterParameter _setLanguageCode(
    ProductVariantFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(languageCode: value);

  static StringOperators? _getName(ProductVariantFilterParameter root) =>
      root.name;

  static ProductVariantFilterParameter _setName(
    ProductVariantFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(name: value);

  static NumberOperators? _getPrice(ProductVariantFilterParameter root) =>
      root.price;

  static ProductVariantFilterParameter _setPrice(
    ProductVariantFilterParameter root,
    NumberOperators? value,
  ) => root.copyWith(price: value);

  static NumberOperators? _getPriceWithTax(
    ProductVariantFilterParameter root,
  ) => root.priceWithTax;

  static ProductVariantFilterParameter _setPriceWithTax(
    ProductVariantFilterParameter root,
    NumberOperators? value,
  ) => root.copyWith(priceWithTax: value);

  static IDOperators? _getProductId(ProductVariantFilterParameter root) =>
      root.productId;

  static ProductVariantFilterParameter _setProductId(
    ProductVariantFilterParameter root,
    IDOperators? value,
  ) => root.copyWith(productId: value);

  static StringOperators? _getSku(ProductVariantFilterParameter root) =>
      root.sku;

  static ProductVariantFilterParameter _setSku(
    ProductVariantFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(sku: value);

  static StringOperators? _getStockLevel(ProductVariantFilterParameter root) =>
      root.stockLevel;

  static ProductVariantFilterParameter _setStockLevel(
    ProductVariantFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(stockLevel: value);

  static DateOperators? _getUpdatedAt(ProductVariantFilterParameter root) =>
      root.updatedAt;

  static ProductVariantFilterParameter _setUpdatedAt(
    ProductVariantFilterParameter root,
    DateOperators? value,
  ) => root.copyWith(updatedAt: value);
}

/// The reflection-free value descriptor for [ProductVariantFilterParameter] (arrrrny/zorphy#1167).
final class _ProductVariantFilterParameterDescriptor
    implements ZorphyValueDescriptor<ProductVariantFilterParameter> {
  const _ProductVariantFilterParameterDescriptor._();

  static final List<
    ZorphyDescriptorField<ProductVariantFilterParameter, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<ProductVariantFilterParameter, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateOperators?),
    )),
    (ZorphyDescriptorField<ProductVariantFilterParameter, Object?>(
      'currencyCode',
      (entity) => entity.currencyCode,
      (entity, value) =>
          entity.copyWith(currencyCode: value as StringOperators?),
    )),
    (ZorphyDescriptorField<ProductVariantFilterParameter, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as IDOperators?),
    )),
    (ZorphyDescriptorField<ProductVariantFilterParameter, Object?>(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) =>
          entity.copyWith(languageCode: value as StringOperators?),
    )),
    (ZorphyDescriptorField<ProductVariantFilterParameter, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as StringOperators?),
    )),
    (ZorphyDescriptorField<ProductVariantFilterParameter, Object?>(
      'price',
      (entity) => entity.price,
      (entity, value) => entity.copyWith(price: value as NumberOperators?),
    )),
    (ZorphyDescriptorField<ProductVariantFilterParameter, Object?>(
      'priceWithTax',
      (entity) => entity.priceWithTax,
      (entity, value) =>
          entity.copyWith(priceWithTax: value as NumberOperators?),
    )),
    (ZorphyDescriptorField<ProductVariantFilterParameter, Object?>(
      'productId',
      (entity) => entity.productId,
      (entity, value) => entity.copyWith(productId: value as IDOperators?),
    )),
    (ZorphyDescriptorField<ProductVariantFilterParameter, Object?>(
      'sku',
      (entity) => entity.sku,
      (entity, value) => entity.copyWith(sku: value as StringOperators?),
    )),
    (ZorphyDescriptorField<ProductVariantFilterParameter, Object?>(
      'stockLevel',
      (entity) => entity.stockLevel,
      (entity, value) => entity.copyWith(stockLevel: value as StringOperators?),
    )),
    (ZorphyDescriptorField<ProductVariantFilterParameter, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateOperators?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ProductVariantFilterParameter.createdAtPointer,
    ProductVariantFilterParameter.currencyCodePointer,
    ProductVariantFilterParameter.idPointer,
    ProductVariantFilterParameter.languageCodePointer,
    ProductVariantFilterParameter.namePointer,
    ProductVariantFilterParameter.pricePointer,
    ProductVariantFilterParameter.priceWithTaxPointer,
    ProductVariantFilterParameter.productIdPointer,
    ProductVariantFilterParameter.skuPointer,
    ProductVariantFilterParameter.stockLevelPointer,
    ProductVariantFilterParameter.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ProductVariantFilterParameter.createdAtPointer,
    ProductVariantFilterParameter.currencyCodePointer,
    ProductVariantFilterParameter.idPointer,
    ProductVariantFilterParameter.languageCodePointer,
    ProductVariantFilterParameter.namePointer,
    ProductVariantFilterParameter.pricePointer,
    ProductVariantFilterParameter.priceWithTaxPointer,
    ProductVariantFilterParameter.productIdPointer,
    ProductVariantFilterParameter.skuPointer,
    ProductVariantFilterParameter.stockLevelPointer,
    ProductVariantFilterParameter.updatedAtPointer,
  ];

  String get typeName {
    return 'ProductVariantFilterParameter';
  }

  List<ZorphyDescriptorField<ProductVariantFilterParameter, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<ProductVariantFilterParameter, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateOperators?),
      ),
      ZorphyDescriptorField<ProductVariantFilterParameter, Object?>(
        'currencyCode',
        (entity) => entity.currencyCode,
        (entity, value) =>
            entity.copyWith(currencyCode: value as StringOperators?),
      ),
      ZorphyDescriptorField<ProductVariantFilterParameter, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as IDOperators?),
      ),
      ZorphyDescriptorField<ProductVariantFilterParameter, Object?>(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) =>
            entity.copyWith(languageCode: value as StringOperators?),
      ),
      ZorphyDescriptorField<ProductVariantFilterParameter, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as StringOperators?),
      ),
      ZorphyDescriptorField<ProductVariantFilterParameter, Object?>(
        'price',
        (entity) => entity.price,
        (entity, value) => entity.copyWith(price: value as NumberOperators?),
      ),
      ZorphyDescriptorField<ProductVariantFilterParameter, Object?>(
        'priceWithTax',
        (entity) => entity.priceWithTax,
        (entity, value) =>
            entity.copyWith(priceWithTax: value as NumberOperators?),
      ),
      ZorphyDescriptorField<ProductVariantFilterParameter, Object?>(
        'productId',
        (entity) => entity.productId,
        (entity, value) => entity.copyWith(productId: value as IDOperators?),
      ),
      ZorphyDescriptorField<ProductVariantFilterParameter, Object?>(
        'sku',
        (entity) => entity.sku,
        (entity, value) => entity.copyWith(sku: value as StringOperators?),
      ),
      ZorphyDescriptorField<ProductVariantFilterParameter, Object?>(
        'stockLevel',
        (entity) => entity.stockLevel,
        (entity, value) =>
            entity.copyWith(stockLevel: value as StringOperators?),
      ),
      ZorphyDescriptorField<ProductVariantFilterParameter, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateOperators?),
      ),
    ];
  }

  Map<String, Object?> toWire(ProductVariantFilterParameter entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ProductVariantFilterParameter> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ProductVariantFilterParameter.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ProductVariantFilterParameter, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<ProductVariantFilterParameter, Object?>?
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
