// dart format width=80
part of 'shipping_line.dart';

// ignore_for_file: type=lint
final class ShippingLine
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  ShippingLine.fromTrusted({
    required this.discountedPrice,
    required this.discountedPriceWithTax,
    required List<Discount> discounts,
    required this.id,
    required this.price,
    required this.priceWithTax,
    required this.shippingMethod,
  }) : discounts = List<Discount>.unmodifiable(discounts);

  final double discountedPrice;

  final double discountedPriceWithTax;

  final List<Discount> discounts;

  final String id;

  final double price;

  final double priceWithTax;

  final ShippingMethod shippingMethod;

  static const ShippingLineLenses lenses = ShippingLineLenses();

  static const ZorphySingleKeyDescriptor<ShippingLine> descriptor =
      _ShippingLineDescriptor._();

  static const String discountedPricePointer = '/discountedPrice';

  static const String discountedPriceWithTaxPointer = '/discountedPriceWithTax';

  static const String discountsPointer = '/discounts';

  static const String idPointer = '/id';

  static const String pricePointer = '/price';

  static const String priceWithTaxPointer = '/priceWithTax';

  static const String shippingMethodPointer = '/shippingMethod';

  ShippingLineCopyWith get copyWith => _ShippingLineCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ShippingLine &&
        this.discountedPrice == other.discountedPrice &&
        this.discountedPriceWithTax == other.discountedPriceWithTax &&
        ZorphyCollections.equals(this.discounts, other.discounts) &&
        this.id == other.id &&
        this.price == other.price &&
        this.priceWithTax == other.priceWithTax &&
        this.shippingMethod == other.shippingMethod;
  }

  @override
  int get hashCode => Object.hashAll([
    discountedPrice,
    discountedPriceWithTax,
    ZorphyCollections.hash(discounts),
    id,
    price,
    priceWithTax,
    shippingMethod,
  ]);

  @override
  String toString() =>
      'ShippingLine(discountedPrice: ${discountedPrice}, discountedPriceWithTax: ${discountedPriceWithTax}, discounts: ${discounts}, id: ${id}, price: ${price}, priceWithTax: ${priceWithTax}, shippingMethod: ${shippingMethod})';

  String get principalKey => id;

  static ZorphyBoundaryResult<ShippingLine> fromWire(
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
      return BoundaryErr<ShippingLine>(
        targetType: 'ShippingLine',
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
          'discountedPrice',
          'discountedPriceWithTax',
          'discounts',
          'id',
          'price',
          'priceWithTax',
          'shippingMethod',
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
    final Object? raw_discountedPrice = rawMap['discountedPrice'];
    final double? _discountedPrice = _boundaryDouble(
      raw_discountedPrice,
      discountedPricePointer,
      violations,
    );
    final Object? raw_discountedPriceWithTax = rawMap['discountedPriceWithTax'];
    final double? _discountedPriceWithTax = _boundaryDouble(
      raw_discountedPriceWithTax,
      discountedPriceWithTaxPointer,
      violations,
    );
    final Object? raw_discounts = rawMap['discounts'];
    List<Discount>? _discounts;
    final list_discounts = _boundaryList(
      raw_discounts,
      discountsPointer,
      violations,
    );
    if (list_discounts != null) {
      final decoded_discounts = <Discount>[];
      for (var i = 0; i < list_discounts.length; i++) {
        final path_discounts = discountsPointer + '[$i]';
        final element_discounts = _boundaryObject(
          list_discounts[i],
          path_discounts,
          violations,
        );
        if (element_discounts != null) {
          Discount.fromWire(
            element_discounts,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_discounts.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_discounts),
            ),
          );
        }
      }
      _discounts = decoded_discounts;
    }
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_price = rawMap['price'];
    final double? _price = _boundaryDouble(raw_price, pricePointer, violations);
    final Object? raw_priceWithTax = rawMap['priceWithTax'];
    final double? _priceWithTax = _boundaryDouble(
      raw_priceWithTax,
      priceWithTaxPointer,
      violations,
    );
    final Object? raw_shippingMethod = rawMap['shippingMethod'];
    ShippingMethod? _shippingMethod;
    final map_shippingMethod = _boundaryObject(
      raw_shippingMethod,
      shippingMethodPointer,
      violations,
    );
    if (map_shippingMethod != null) {
      ShippingMethod.fromWire(
        map_shippingMethod,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _shippingMethod = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, shippingMethodPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ShippingLine>(
        targetType: 'ShippingLine',
        violations: violations,
      );
    }
    return BoundaryOk<ShippingLine>(
      ShippingLine.fromTrusted(
        discountedPrice: _discountedPrice!,
        discountedPriceWithTax: _discountedPriceWithTax!,
        discounts: _discounts!,
        id: _id!,
        price: _price!,
        priceWithTax: _priceWithTax!,
        shippingMethod: _shippingMethod!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ShippingLine',
      );
    }
    final map = <String, Object?>{};
    map['discountedPrice'] = this.discountedPrice;
    map['discountedPriceWithTax'] = this.discountedPriceWithTax;
    map['discounts'] = this.discounts
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['id'] = this.id;
    map['price'] = this.price;
    map['priceWithTax'] = this.priceWithTax;
    map['shippingMethod'] = this.shippingMethod.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<ShippingLine> fromJson(
    Map<String, dynamic> json,
  ) {
    return ShippingLine.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ShippingLine].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ShippingLine, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      discountedPricePointer => ZorphyLens<ShippingLine, Object?>(
        path: discountedPricePointer,
        get: (root) => root.discountedPrice,
        set: (root, value) => root.copyWith(discountedPrice: value as double),
      ),
      discountedPriceWithTaxPointer => ZorphyLens<ShippingLine, Object?>(
        path: discountedPriceWithTaxPointer,
        get: (root) => root.discountedPriceWithTax,
        set: (root, value) =>
            root.copyWith(discountedPriceWithTax: value as double),
      ),
      discountsPointer => ZorphyLens<ShippingLine, Object?>(
        path: discountsPointer,
        get: (root) => root.discounts,
        set: (root, value) => root.copyWith(discounts: value as List<Discount>),
      ),
      idPointer => ZorphyLens<ShippingLine, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      pricePointer => ZorphyLens<ShippingLine, Object?>(
        path: pricePointer,
        get: (root) => root.price,
        set: (root, value) => root.copyWith(price: value as double),
      ),
      priceWithTaxPointer => ZorphyLens<ShippingLine, Object?>(
        path: priceWithTaxPointer,
        get: (root) => root.priceWithTax,
        set: (root, value) => root.copyWith(priceWithTax: value as double),
      ),
      shippingMethodPointer => ZorphyLens<ShippingLine, Object?>(
        path: shippingMethodPointer,
        get: (root) => root.shippingMethod,
        set: (root, value) =>
            root.copyWith(shippingMethod: value as ShippingMethod),
      ),
      _ => null,
    };
  }
}

abstract interface class ShippingLineCopyWith {
  ShippingLine call({
    double? discountedPrice,
    double? discountedPriceWithTax,
    List<Discount>? discounts,
    String? id,
    double? price,
    double? priceWithTax,
    ShippingMethod? shippingMethod,
  });
}

final class _ShippingLineCopyWith implements ShippingLineCopyWith {
  const _ShippingLineCopyWith(this._value);

  final ShippingLine _value;

  @override
  ShippingLine call({
    Object? discountedPrice,
    Object? discountedPriceWithTax,
    Object? discounts,
    Object? id,
    Object? price,
    Object? priceWithTax,
    Object? shippingMethod,
  }) {
    _value;
    return ShippingLine.fromTrusted(
      discountedPrice: discountedPrice == null
          ? _value.discountedPrice
          : discountedPrice as double,
      discountedPriceWithTax: discountedPriceWithTax == null
          ? _value.discountedPriceWithTax
          : discountedPriceWithTax as double,
      discounts: discounts == null
          ? _value.discounts
          : discounts as List<Discount>,
      id: id == null ? _value.id : id as String,
      price: price == null ? _value.price : price as double,
      priceWithTax: priceWithTax == null
          ? _value.priceWithTax
          : priceWithTax as double,
      shippingMethod: shippingMethod == null
          ? _value.shippingMethod
          : shippingMethod as ShippingMethod,
    );
  }
}

final class ShippingLinePatch implements ZorphyPatch<ShippingLine> {
  ShippingLinePatch({
    PatchValue<double> discountedPrice = const PatchValue.unchanged(),
    PatchValue<double> discountedPriceWithTax = const PatchValue.unchanged(),
    PatchValue<List<Discount>> discounts = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<double> price = const PatchValue.unchanged(),
    PatchValue<double> priceWithTax = const PatchValue.unchanged(),
    PatchValue<ShippingMethod> shippingMethod = const PatchValue.unchanged(),
  }) : discountedPrice = discountedPrice,
       discountedPriceWithTax = discountedPriceWithTax,
       discounts = discounts,
       id = id,
       price = price,
       priceWithTax = priceWithTax,
       shippingMethod = shippingMethod;

  final PatchValue<double> discountedPrice;

  final PatchValue<double> discountedPriceWithTax;

  final PatchValue<List<Discount>> discounts;

  final PatchValue<String> id;

  final PatchValue<double> price;

  final PatchValue<double> priceWithTax;

  final PatchValue<ShippingMethod> shippingMethod;

  ShippingLinePatch withDiscountedPrice(double value) {
    return ShippingLinePatch(
      discountedPrice: PatchValue.set(value),
      discountedPriceWithTax: this.discountedPriceWithTax,
      discounts: this.discounts,
      id: this.id,
      price: this.price,
      priceWithTax: this.priceWithTax,
      shippingMethod: this.shippingMethod,
    );
  }

  ShippingLinePatch withDiscountedPriceWithTax(double value) {
    return ShippingLinePatch(
      discountedPrice: this.discountedPrice,
      discountedPriceWithTax: PatchValue.set(value),
      discounts: this.discounts,
      id: this.id,
      price: this.price,
      priceWithTax: this.priceWithTax,
      shippingMethod: this.shippingMethod,
    );
  }

  ShippingLinePatch withDiscounts(List<Discount> value) {
    return ShippingLinePatch(
      discountedPrice: this.discountedPrice,
      discountedPriceWithTax: this.discountedPriceWithTax,
      discounts: PatchValue.set(value),
      id: this.id,
      price: this.price,
      priceWithTax: this.priceWithTax,
      shippingMethod: this.shippingMethod,
    );
  }

  ShippingLinePatch withId(String value) {
    return ShippingLinePatch(
      discountedPrice: this.discountedPrice,
      discountedPriceWithTax: this.discountedPriceWithTax,
      discounts: this.discounts,
      id: PatchValue.set(value),
      price: this.price,
      priceWithTax: this.priceWithTax,
      shippingMethod: this.shippingMethod,
    );
  }

  ShippingLinePatch withPrice(double value) {
    return ShippingLinePatch(
      discountedPrice: this.discountedPrice,
      discountedPriceWithTax: this.discountedPriceWithTax,
      discounts: this.discounts,
      id: this.id,
      price: PatchValue.set(value),
      priceWithTax: this.priceWithTax,
      shippingMethod: this.shippingMethod,
    );
  }

  ShippingLinePatch withPriceWithTax(double value) {
    return ShippingLinePatch(
      discountedPrice: this.discountedPrice,
      discountedPriceWithTax: this.discountedPriceWithTax,
      discounts: this.discounts,
      id: this.id,
      price: this.price,
      priceWithTax: PatchValue.set(value),
      shippingMethod: this.shippingMethod,
    );
  }

  ShippingLinePatch withShippingMethod(ShippingMethod value) {
    return ShippingLinePatch(
      discountedPrice: this.discountedPrice,
      discountedPriceWithTax: this.discountedPriceWithTax,
      discounts: this.discounts,
      id: this.id,
      price: this.price,
      priceWithTax: this.priceWithTax,
      shippingMethod: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return discountedPrice.isUnchanged &&
        discountedPriceWithTax.isUnchanged &&
        discounts.isUnchanged &&
        id.isUnchanged &&
        price.isUnchanged &&
        priceWithTax.isUnchanged &&
        shippingMethod.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.discountedPrice.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ShippingLine.discountedPricePointer
            : '${ShippingLine.discountedPricePointer}$pointer',
      );
    }
    for (final pointer in this.discountedPriceWithTax.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ShippingLine.discountedPriceWithTaxPointer
            : '${ShippingLine.discountedPriceWithTaxPointer}$pointer',
      );
    }
    for (final pointer in this.discounts.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ShippingLine.discountsPointer
            : '${ShippingLine.discountsPointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ShippingLine.idPointer
            : '${ShippingLine.idPointer}$pointer',
      );
    }
    for (final pointer in this.price.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ShippingLine.pricePointer
            : '${ShippingLine.pricePointer}$pointer',
      );
    }
    for (final pointer in this.priceWithTax.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ShippingLine.priceWithTaxPointer
            : '${ShippingLine.priceWithTaxPointer}$pointer',
      );
    }
    for (final pointer in this.shippingMethod.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ShippingLine.shippingMethodPointer
            : '${ShippingLine.shippingMethodPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  ShippingLine apply(covariant ShippingLine target) {
    if (isEmpty) return target;
    return target.copyWith(
      discountedPrice: this.discountedPrice.isUnchanged
          ? target.discountedPrice
          : this.discountedPrice.valueOrNull,
      discountedPriceWithTax: this.discountedPriceWithTax.isUnchanged
          ? target.discountedPriceWithTax
          : this.discountedPriceWithTax.valueOrNull,
      discounts: this.discounts.isUnchanged
          ? target.discounts
          : this.discounts.valueOrNull,
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      price: this.price.isUnchanged ? target.price : this.price.valueOrNull,
      priceWithTax: this.priceWithTax.isUnchanged
          ? target.priceWithTax
          : this.priceWithTax.valueOrNull,
      shippingMethod: this.shippingMethod.isUnchanged
          ? target.shippingMethod
          : this.shippingMethod.valueOrNull,
    );
  }

  @override
  ShippingLinePatch compose(ZorphyPatch<ShippingLine> next) {
    if (next.isEmpty) return this;
    if (next is! ShippingLinePatch) {
      throw ArgumentError.value(
        next,
        'next',
        'ShippingLinePatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return ShippingLinePatch(
      discountedPrice: next.discountedPrice.isUnchanged
          ? this.discountedPrice
          : next.discountedPrice,
      discountedPriceWithTax: next.discountedPriceWithTax.isUnchanged
          ? this.discountedPriceWithTax
          : next.discountedPriceWithTax,
      discounts: next.discounts.isUnchanged ? this.discounts : next.discounts,
      id: next.id.isUnchanged ? this.id : next.id,
      price: next.price.isUnchanged ? this.price : next.price,
      priceWithTax: next.priceWithTax.isUnchanged
          ? this.priceWithTax
          : next.priceWithTax,
      shippingMethod: next.shippingMethod.isUnchanged
          ? this.shippingMethod
          : next.shippingMethod,
    );
  }

  @override
  ShippingLinePatch invert(ShippingLine before) {
    return ShippingLinePatch(
      discountedPrice: this.discountedPrice.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.discountedPrice),
      discountedPriceWithTax: this.discountedPriceWithTax.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.discountedPriceWithTax),
      discounts: this.discounts.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.discounts),
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      price: this.price.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.price),
      priceWithTax: this.priceWithTax.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.priceWithTax),
      shippingMethod: this.shippingMethod.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.shippingMethod),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.discountedPrice.isSet)
      wire['discountedPrice'] = this.discountedPrice.valueOrNull;
    if (this.discountedPriceWithTax.isSet)
      wire['discountedPriceWithTax'] = this.discountedPriceWithTax.valueOrNull;
    if (this.discounts.isSet)
      wire['discounts'] = this.discounts.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.price.isSet) wire['price'] = this.price.valueOrNull;
    if (this.priceWithTax.isSet)
      wire['priceWithTax'] = this.priceWithTax.valueOrNull;
    if (this.shippingMethod.isSet)
      wire['shippingMethod'] = this.shippingMethod.valueOrNull?.toWire();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'ShippingLine',
      'patchKind': 'ShippingLine',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static ShippingLinePatch diff(ShippingLine previous, ShippingLine next) {
    if (identical(previous, next)) return ShippingLinePatch();
    final patch_discountedPrice =
        previous.discountedPrice != next.discountedPrice
        ? PatchValue<double>.set(next.discountedPrice)
        : const PatchValue<double>.unchanged();
    final patch_discountedPriceWithTax =
        previous.discountedPriceWithTax != next.discountedPriceWithTax
        ? PatchValue<double>.set(next.discountedPriceWithTax)
        : const PatchValue<double>.unchanged();
    final patch_discounts =
        !zorphyCollectionEquals(previous.discounts, next.discounts)
        ? PatchValue<List<Discount>>.set(next.discounts)
        : const PatchValue<List<Discount>>.unchanged();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_price = previous.price != next.price
        ? PatchValue<double>.set(next.price)
        : const PatchValue<double>.unchanged();
    final patch_priceWithTax = previous.priceWithTax != next.priceWithTax
        ? PatchValue<double>.set(next.priceWithTax)
        : const PatchValue<double>.unchanged();
    final patch_shippingMethod = previous.shippingMethod != next.shippingMethod
        ? PatchValue<ShippingMethod>.set(next.shippingMethod)
        : const PatchValue<ShippingMethod>.unchanged();
    return ShippingLinePatch(
      discountedPrice: patch_discountedPrice,
      discountedPriceWithTax: patch_discountedPriceWithTax,
      discounts: patch_discounts,
      id: patch_id,
      price: patch_price,
      priceWithTax: patch_priceWithTax,
      shippingMethod: patch_shippingMethod,
    );
  }

  static ZorphyBoundaryResult<ShippingLinePatch> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<double>? discountedPriceValue;
    if (ops != null && ops.containsKey('discountedPrice')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['discountedPrice'],
        '$prefix/discountedPrice',
        violations,
      );
      discountedPriceValue = (() {
        final discountedPriceDecoded = ZorphyPatchWire.asDouble(
          rawValue,
          '$prefix/discountedPrice',
          violations,
        );
        return discountedPriceDecoded == null
            ? null
            : PatchValue<double>.set(discountedPriceDecoded);
      })();
    }
    PatchValue<double>? discountedPriceWithTaxValue;
    if (ops != null && ops.containsKey('discountedPriceWithTax')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['discountedPriceWithTax'],
        '$prefix/discountedPriceWithTax',
        violations,
      );
      discountedPriceWithTaxValue = (() {
        final discountedPriceWithTaxDecoded = ZorphyPatchWire.asDouble(
          rawValue,
          '$prefix/discountedPriceWithTax',
          violations,
        );
        return discountedPriceWithTaxDecoded == null
            ? null
            : PatchValue<double>.set(discountedPriceWithTaxDecoded);
      })();
    }
    PatchValue<List<Discount>>? discountsValue;
    if (ops != null && ops.containsKey('discounts')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['discounts'],
        '$prefix/discounts',
        violations,
      );
      discountsValue = (() {
        final discountsDecoded = ZorphyPatchWire.listValue<Discount>(
          rawValue,
          '$prefix/discounts',
          violations,
          (element, elementPath, violations) => (() {
            final map = ZorphyPatchWire.asObject(
              element,
              elementPath,
              violations,
            );
            return map == null
                ? null
                : Discount.fromWire(
                    map,
                    mode: mode,
                    maxDepth: maxDepth,
                    depth: (depth) + 1,
                  ).fold<Discount?>((decoded) => decoded, (error) {
                    violations.addAll(
                      ZorphyPatchWire.prefix(error.violations, elementPath),
                    );
                    return null;
                  });
          })(),
        );
        return discountsDecoded == null
            ? null
            : PatchValue<List<Discount>>.set(discountsDecoded);
      })();
    }
    PatchValue<String>? idValue;
    if (ops != null && ops.containsKey('id')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['id'],
        '$prefix/id',
        violations,
      );
      idValue = (() {
        final idDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/id',
          violations,
        );
        return idDecoded == null ? null : PatchValue<String>.set(idDecoded);
      })();
    }
    PatchValue<double>? priceValue;
    if (ops != null && ops.containsKey('price')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['price'],
        '$prefix/price',
        violations,
      );
      priceValue = (() {
        final priceDecoded = ZorphyPatchWire.asDouble(
          rawValue,
          '$prefix/price',
          violations,
        );
        return priceDecoded == null
            ? null
            : PatchValue<double>.set(priceDecoded);
      })();
    }
    PatchValue<double>? priceWithTaxValue;
    if (ops != null && ops.containsKey('priceWithTax')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['priceWithTax'],
        '$prefix/priceWithTax',
        violations,
      );
      priceWithTaxValue = (() {
        final priceWithTaxDecoded = ZorphyPatchWire.asDouble(
          rawValue,
          '$prefix/priceWithTax',
          violations,
        );
        return priceWithTaxDecoded == null
            ? null
            : PatchValue<double>.set(priceWithTaxDecoded);
      })();
    }
    PatchValue<ShippingMethod>? shippingMethodValue;
    if (ops != null && ops.containsKey('shippingMethod')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['shippingMethod'],
        '$prefix/shippingMethod',
        violations,
      );
      shippingMethodValue = (() {
        final shippingMethodDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/shippingMethod',
            violations,
          );
          return map == null
              ? null
              : ShippingMethod.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<ShippingMethod?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(
                      error.violations,
                      '$prefix/shippingMethod',
                    ),
                  );
                  return null;
                });
        })();
        return shippingMethodDecoded == null
            ? null
            : PatchValue<ShippingMethod>.set(shippingMethodDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ShippingLinePatch>(
        targetType: 'ShippingLinePatch',
        violations: violations,
      );
    }
    return BoundaryOk<ShippingLinePatch>(
      ShippingLinePatch(
        discountedPrice:
            discountedPriceValue ?? const PatchValue<double>.unchanged(),
        discountedPriceWithTax:
            discountedPriceWithTaxValue ?? const PatchValue<double>.unchanged(),
        discounts:
            discountsValue ?? const PatchValue<List<Discount>>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        price: priceValue ?? const PatchValue<double>.unchanged(),
        priceWithTax: priceWithTaxValue ?? const PatchValue<double>.unchanged(),
        shippingMethod:
            shippingMethodValue ?? const PatchValue<ShippingMethod>.unchanged(),
      ),
    );
  }
}

class ShippingLineMockData {
  ShippingLineMockData._();

  static ShippingLine single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ShippingLineMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ShippingLine.fromTrusted(
      discountedPrice: (seed % 97 + 553).toDouble() + 0.5,
      discountedPriceWithTax: (seed % 97 + 36).toDouble() + 0.5,
      discounts: [?DiscountMockData.maybeSingle(seed: seed, depth: depth + 1)],
      id: 'id-${seed}',
      price: (seed % 97 + 601).toDouble() + 0.5,
      priceWithTax: (seed % 97 + 364).toDouble() + 0.5,
      shippingMethod: ShippingMethodMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static ShippingLine? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ShippingLine> list({int count = 10}) {
    return List<ShippingLine>.generate(count, (index) => single(seed: index));
  }

  static ShippingLinePatch samplePatch() {
    var patch = ShippingLinePatch();
    patch = patch.withDiscountedPrice((0 % 97 + 553).toDouble() + 0.5);
    patch = patch.withDiscountedPriceWithTax((0 % 97 + 36).toDouble() + 0.5);
    patch = patch.withId('id-${0}');
    patch = patch.withPrice((0 % 97 + 601).toDouble() + 0.5);
    patch = patch.withPriceWithTax((0 % 97 + 364).toDouble() + 0.5);
    return patch;
  }
}

class ShippingLineWireFixtures {
  ShippingLineWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ShippingLineMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('discountedPrice'));
    maps.add(
      Map<String, Object?>.of(base)..['discountedPrice'] = 'not-a-number',
    );
    maps.add(Map<String, Object?>.of(base)..remove('discountedPriceWithTax'));
    maps.add(
      Map<String, Object?>.of(base)
        ..['discountedPriceWithTax'] = 'not-a-number',
    );
    maps.add(Map<String, Object?>.of(base)..remove('discounts'));
    maps.add(Map<String, Object?>.of(base)..['discounts'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('price'));
    maps.add(Map<String, Object?>.of(base)..['price'] = 'not-a-number');
    maps.add(Map<String, Object?>.of(base)..remove('priceWithTax'));
    maps.add(Map<String, Object?>.of(base)..['priceWithTax'] = 'not-a-number');
    maps.add(Map<String, Object?>.of(base)..remove('shippingMethod'));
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

double? _boundaryDouble(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is double) {
    return value;
  }
  if (value is num) {
    return value.toDouble();
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'double',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [ShippingLine] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ShippingLine.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ShippingLineLenses {
  const ShippingLineLenses();

  ZorphyLens<ShippingLine, double> get discountedPrice =>
      const ZorphyLens<ShippingLine, double>(
        path: ShippingLine.discountedPricePointer,
        get: _getDiscountedPrice,
        set: _setDiscountedPrice,
      );

  static double _getDiscountedPrice(ShippingLine root) => root.discountedPrice;

  static ShippingLine _setDiscountedPrice(ShippingLine root, double value) =>
      root.copyWith(discountedPrice: value);

  ZorphyLens<ShippingLine, double> get discountedPriceWithTax =>
      const ZorphyLens<ShippingLine, double>(
        path: ShippingLine.discountedPriceWithTaxPointer,
        get: _getDiscountedPriceWithTax,
        set: _setDiscountedPriceWithTax,
      );

  static double _getDiscountedPriceWithTax(ShippingLine root) =>
      root.discountedPriceWithTax;

  static ShippingLine _setDiscountedPriceWithTax(
    ShippingLine root,
    double value,
  ) => root.copyWith(discountedPriceWithTax: value);

  ZorphyLens<ShippingLine, List<Discount>> get discounts =>
      const ZorphyLens<ShippingLine, List<Discount>>(
        path: ShippingLine.discountsPointer,
        get: _getDiscounts,
        set: _setDiscounts,
      );

  static List<Discount> _getDiscounts(ShippingLine root) => root.discounts;

  static ShippingLine _setDiscounts(ShippingLine root, List<Discount> value) =>
      root.copyWith(discounts: value);

  ZorphyLens<ShippingLine, String> get id =>
      const ZorphyLens<ShippingLine, String>(
        path: ShippingLine.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(ShippingLine root) => root.id;

  static ShippingLine _setId(ShippingLine root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<ShippingLine, double> get price =>
      const ZorphyLens<ShippingLine, double>(
        path: ShippingLine.pricePointer,
        get: _getPrice,
        set: _setPrice,
      );

  static double _getPrice(ShippingLine root) => root.price;

  static ShippingLine _setPrice(ShippingLine root, double value) =>
      root.copyWith(price: value);

  ZorphyLens<ShippingLine, double> get priceWithTax =>
      const ZorphyLens<ShippingLine, double>(
        path: ShippingLine.priceWithTaxPointer,
        get: _getPriceWithTax,
        set: _setPriceWithTax,
      );

  static double _getPriceWithTax(ShippingLine root) => root.priceWithTax;

  static ShippingLine _setPriceWithTax(ShippingLine root, double value) =>
      root.copyWith(priceWithTax: value);

  ZorphyLens<ShippingLine, ShippingMethod> get shippingMethod =>
      const ZorphyLens<ShippingLine, ShippingMethod>(
        path: ShippingLine.shippingMethodPointer,
        get: _getShippingMethod,
        set: _setShippingMethod,
      );

  static ShippingMethod _getShippingMethod(ShippingLine root) =>
      root.shippingMethod;

  static ShippingLine _setShippingMethod(
    ShippingLine root,
    ShippingMethod value,
  ) => root.copyWith(shippingMethod: value);
}

/// Typed field descriptors over [ShippingLine] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ShippingLineFields.all`.
abstract final class ShippingLineFields {
  static const ZorphyField<ShippingLine, double> discountedPrice =
      ZorphyField<ShippingLine, double>(
        name: 'discountedPrice',
        jsonKey: 'discountedPrice',
        pointer: ShippingLine.discountedPricePointer,
        get: _getDiscountedPrice,
        set: _setDiscountedPrice,
      );

  static const ZorphyField<ShippingLine, double> discountedPriceWithTax =
      ZorphyField<ShippingLine, double>(
        name: 'discountedPriceWithTax',
        jsonKey: 'discountedPriceWithTax',
        pointer: ShippingLine.discountedPriceWithTaxPointer,
        get: _getDiscountedPriceWithTax,
        set: _setDiscountedPriceWithTax,
      );

  static const ZorphyField<ShippingLine, List<Discount>> discounts =
      ZorphyField<ShippingLine, List<Discount>>(
        name: 'discounts',
        jsonKey: 'discounts',
        pointer: ShippingLine.discountsPointer,
        get: _getDiscounts,
        set: _setDiscounts,
      );

  static const ZorphyField<ShippingLine, String> id =
      ZorphyField<ShippingLine, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: ShippingLine.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<ShippingLine, double> price =
      ZorphyField<ShippingLine, double>(
        name: 'price',
        jsonKey: 'price',
        pointer: ShippingLine.pricePointer,
        get: _getPrice,
        set: _setPrice,
      );

  static const ZorphyField<ShippingLine, double> priceWithTax =
      ZorphyField<ShippingLine, double>(
        name: 'priceWithTax',
        jsonKey: 'priceWithTax',
        pointer: ShippingLine.priceWithTaxPointer,
        get: _getPriceWithTax,
        set: _setPriceWithTax,
      );

  static const ZorphyField<ShippingLine, ShippingMethod> shippingMethod =
      ZorphyField<ShippingLine, ShippingMethod>(
        name: 'shippingMethod',
        jsonKey: 'shippingMethod',
        pointer: ShippingLine.shippingMethodPointer,
        get: _getShippingMethod,
        set: _setShippingMethod,
      );

  static final List<ZorphyField<ShippingLine, Object?>> all = List.unmodifiable(
    [
      discountedPrice.asObject,
      discountedPriceWithTax.asObject,
      discounts.asObject,
      id.asObject,
      price.asObject,
      priceWithTax.asObject,
      shippingMethod.asObject,
    ],
  );

  static double _getDiscountedPrice(ShippingLine root) => root.discountedPrice;

  static ShippingLine _setDiscountedPrice(ShippingLine root, double value) =>
      root.copyWith(discountedPrice: value);

  static double _getDiscountedPriceWithTax(ShippingLine root) =>
      root.discountedPriceWithTax;

  static ShippingLine _setDiscountedPriceWithTax(
    ShippingLine root,
    double value,
  ) => root.copyWith(discountedPriceWithTax: value);

  static List<Discount> _getDiscounts(ShippingLine root) => root.discounts;

  static ShippingLine _setDiscounts(ShippingLine root, List<Discount> value) =>
      root.copyWith(discounts: value);

  static String _getId(ShippingLine root) => root.id;

  static ShippingLine _setId(ShippingLine root, String value) =>
      root.copyWith(id: value);

  static double _getPrice(ShippingLine root) => root.price;

  static ShippingLine _setPrice(ShippingLine root, double value) =>
      root.copyWith(price: value);

  static double _getPriceWithTax(ShippingLine root) => root.priceWithTax;

  static ShippingLine _setPriceWithTax(ShippingLine root, double value) =>
      root.copyWith(priceWithTax: value);

  static ShippingMethod _getShippingMethod(ShippingLine root) =>
      root.shippingMethod;

  static ShippingLine _setShippingMethod(
    ShippingLine root,
    ShippingMethod value,
  ) => root.copyWith(shippingMethod: value);
}

/// The reflection-free descriptor for [ShippingLine] (issue #251).
final class _ShippingLineDescriptor
    implements
        ZorphySingleKeyDescriptor<ShippingLine>,
        ZorphyPatchWireDecodable<ShippingLine>,
        ZorphyKeyMapDigestible<ShippingLine>,
        ZorphySingleKeyDigestible<ShippingLine> {
  const _ShippingLineDescriptor._();

  static final List<ZorphyDescriptorField<ShippingLine, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ShippingLine, Object?>(
      'discountedPrice',
      (entity) => entity.discountedPrice,
      (entity, value) => entity.copyWith(discountedPrice: value as double),
    )),
    (ZorphyDescriptorField<ShippingLine, Object?>(
      'discountedPriceWithTax',
      (entity) => entity.discountedPriceWithTax,
      (entity, value) =>
          entity.copyWith(discountedPriceWithTax: value as double),
    )),
    (ZorphyDescriptorField<ShippingLine, Object?>(
      'discounts',
      (entity) => entity.discounts,
      (entity, value) => entity.copyWith(discounts: value as List<Discount>),
    )),
    (ZorphyDescriptorField<ShippingLine, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<ShippingLine, Object?>(
      'price',
      (entity) => entity.price,
      (entity, value) => entity.copyWith(price: value as double),
    )),
    (ZorphyDescriptorField<ShippingLine, Object?>(
      'priceWithTax',
      (entity) => entity.priceWithTax,
      (entity, value) => entity.copyWith(priceWithTax: value as double),
    )),
    (ZorphyDescriptorField<ShippingLine, Object?>(
      'shippingMethod',
      (entity) => entity.shippingMethod,
      (entity, value) =>
          entity.copyWith(shippingMethod: value as ShippingMethod),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ShippingLine.discountedPricePointer,
    ShippingLine.discountedPriceWithTaxPointer,
    ShippingLine.discountsPointer,
    ShippingLine.idPointer,
    ShippingLine.pricePointer,
    ShippingLine.priceWithTaxPointer,
    ShippingLine.shippingMethodPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ShippingLine.discountedPricePointer,
    ShippingLine.discountedPriceWithTaxPointer,
    ShippingLine.discountsPointer,
    ShippingLine.idPointer,
    ShippingLine.pricePointer,
    ShippingLine.priceWithTaxPointer,
    ShippingLine.shippingMethodPointer,
  ];

  String get typeName {
    return 'ShippingLine';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<ShippingLine, Object?>> get principalKeyFields {
    return [
      ZorphyDescriptorField<ShippingLine, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<ShippingLine, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(ShippingLine entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(ShippingLine entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'ShippingLine',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(ShippingLine entity) {
    return _keySegment('id', entity.id);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(Object key) {
    if (key is! String) {
      throw ArgumentError.value(key, 'id', 'expected String');
    }
    return _keySegment('id', key);
  }

  Object? keyComponent(ShippingLine entity, String field) {
    switch (field) {
      case 'id':
        return entity.id;
    }
    return null;
  }

  ZorphyBoundaryResult<String> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['id'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: ShippingLine.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'ShippingLine',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<ShippingLine, Object?>> get fields {
    return [
      ZorphyDescriptorField<ShippingLine, Object?>(
        'discountedPrice',
        (entity) => entity.discountedPrice,
        (entity, value) => entity.copyWith(discountedPrice: value as double),
      ),
      ZorphyDescriptorField<ShippingLine, Object?>(
        'discountedPriceWithTax',
        (entity) => entity.discountedPriceWithTax,
        (entity, value) =>
            entity.copyWith(discountedPriceWithTax: value as double),
      ),
      ZorphyDescriptorField<ShippingLine, Object?>(
        'discounts',
        (entity) => entity.discounts,
        (entity, value) => entity.copyWith(discounts: value as List<Discount>),
      ),
      ZorphyDescriptorField<ShippingLine, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<ShippingLine, Object?>(
        'price',
        (entity) => entity.price,
        (entity, value) => entity.copyWith(price: value as double),
      ),
      ZorphyDescriptorField<ShippingLine, Object?>(
        'priceWithTax',
        (entity) => entity.priceWithTax,
        (entity, value) => entity.copyWith(priceWithTax: value as double),
      ),
      ZorphyDescriptorField<ShippingLine, Object?>(
        'shippingMethod',
        (entity) => entity.shippingMethod,
        (entity, value) =>
            entity.copyWith(shippingMethod: value as ShippingMethod),
      ),
    ];
  }

  List<ZorphyIndex<ShippingLine>> get indexes {
    return const <ZorphyIndex<ShippingLine>>[];
  }

  ZorphyPatch<ShippingLine> diff(ShippingLine previous, ShippingLine next) {
    return ShippingLinePatch.diff(previous, next);
  }

  ShippingLine applyPatch(
    ShippingLine entity,
    ZorphyPatch<ShippingLine> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(ShippingLine entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ShippingLine> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ShippingLine.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<ShippingLine>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return ShippingLinePatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<ShippingLine>>>(
          (value) => BoundaryOk<ZorphyPatch<ShippingLine>>(value),
          (error) => BoundaryErr<ZorphyPatch<ShippingLine>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(_keySegment('id', value)),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Object principalKeyOf(ShippingLine entity) {
    return entity.id;
  }

  ZorphyDescriptorField<ShippingLine, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(
    ZorphyPatch<ShippingLine> a,
    ZorphyPatch<ShippingLine> b,
  ) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<ShippingLine> composePatches(
    ZorphyPatch<ShippingLine> base,
    ZorphyPatch<ShippingLine> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<ShippingLine, Object?>? _descriptorByPointer(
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
