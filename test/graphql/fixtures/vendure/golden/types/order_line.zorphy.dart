// dart format width=80
part of 'order_line.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class OrderLine
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  OrderLine.fromTrusted({
    required this.createdAt,
    this.customFields,
    required this.discountedLinePrice,
    required this.discountedLinePriceWithTax,
    required this.discountedUnitPrice,
    required this.discountedUnitPriceWithTax,
    required List<Discount> discounts,
    this.featuredAsset,
    List<FulfillmentLine>? fulfillmentLines,
    required this.id,
    required this.linePrice,
    required this.linePriceWithTax,
    required this.lineTax,
    required this.order,
    required this.orderPlacedQuantity,
    required this.productVariant,
    required this.proratedLinePrice,
    required this.proratedLinePriceWithTax,
    required this.proratedUnitPrice,
    required this.proratedUnitPriceWithTax,
    required this.quantity,
    required List<TaxLine> taxLines,
    required this.taxRate,
    required this.unitPrice,
    required this.unitPriceChangeSinceAdded,
    required this.unitPriceWithTax,
    required this.unitPriceWithTaxChangeSinceAdded,
    required this.updatedAt,
  }) : discounts = List<Discount>.unmodifiable(discounts),
       fulfillmentLines = fulfillmentLines == null
           ? null
           : List<FulfillmentLine>.unmodifiable(fulfillmentLines),
       taxLines = List<TaxLine>.unmodifiable(taxLines);

  final DateTime createdAt;

  final Object? customFields;

  final ZfaMoney discountedLinePrice;

  final ZfaMoney discountedLinePriceWithTax;

  final ZfaMoney discountedUnitPrice;

  final ZfaMoney discountedUnitPriceWithTax;

  final List<Discount> discounts;

  final Asset? featuredAsset;

  final List<FulfillmentLine>? fulfillmentLines;

  final String id;

  final ZfaMoney linePrice;

  final ZfaMoney linePriceWithTax;

  final ZfaMoney lineTax;

  final Order order;

  final int orderPlacedQuantity;

  final ProductVariant productVariant;

  final ZfaMoney proratedLinePrice;

  final ZfaMoney proratedLinePriceWithTax;

  final ZfaMoney proratedUnitPrice;

  final ZfaMoney proratedUnitPriceWithTax;

  final int quantity;

  final List<TaxLine> taxLines;

  final double taxRate;

  final ZfaMoney unitPrice;

  final ZfaMoney unitPriceChangeSinceAdded;

  final ZfaMoney unitPriceWithTax;

  final ZfaMoney unitPriceWithTaxChangeSinceAdded;

  final DateTime updatedAt;

  static const OrderLineLenses lenses = OrderLineLenses();

  static const ZorphySingleKeyDescriptor<OrderLine> descriptor =
      _OrderLineDescriptor._();

  static const String createdAtPointer = '/createdAt';

  static const String customFieldsPointer = '/customFields';

  static const String discountedLinePricePointer = '/discountedLinePrice';

  static const String discountedLinePriceWithTaxPointer =
      '/discountedLinePriceWithTax';

  static const String discountedUnitPricePointer = '/discountedUnitPrice';

  static const String discountedUnitPriceWithTaxPointer =
      '/discountedUnitPriceWithTax';

  static const String discountsPointer = '/discounts';

  static const String featuredAssetPointer = '/featuredAsset';

  static const String fulfillmentLinesPointer = '/fulfillmentLines';

  static const String idPointer = '/id';

  static const String linePricePointer = '/linePrice';

  static const String linePriceWithTaxPointer = '/linePriceWithTax';

  static const String lineTaxPointer = '/lineTax';

  static const String orderPointer = '/order';

  static const String orderPlacedQuantityPointer = '/orderPlacedQuantity';

  static const String productVariantPointer = '/productVariant';

  static const String proratedLinePricePointer = '/proratedLinePrice';

  static const String proratedLinePriceWithTaxPointer =
      '/proratedLinePriceWithTax';

  static const String proratedUnitPricePointer = '/proratedUnitPrice';

  static const String proratedUnitPriceWithTaxPointer =
      '/proratedUnitPriceWithTax';

  static const String quantityPointer = '/quantity';

  static const String taxLinesPointer = '/taxLines';

  static const String taxRatePointer = '/taxRate';

  static const String unitPricePointer = '/unitPrice';

  static const String unitPriceChangeSinceAddedPointer =
      '/unitPriceChangeSinceAdded';

  static const String unitPriceWithTaxPointer = '/unitPriceWithTax';

  static const String unitPriceWithTaxChangeSinceAddedPointer =
      '/unitPriceWithTaxChangeSinceAdded';

  static const String updatedAtPointer = '/updatedAt';

  OrderLineCopyWith get copyWith => _OrderLineCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is OrderLine &&
        this.createdAt == other.createdAt &&
        this.customFields == other.customFields &&
        this.discountedLinePrice == other.discountedLinePrice &&
        this.discountedLinePriceWithTax == other.discountedLinePriceWithTax &&
        this.discountedUnitPrice == other.discountedUnitPrice &&
        this.discountedUnitPriceWithTax == other.discountedUnitPriceWithTax &&
        ZorphyCollections.equals(this.discounts, other.discounts) &&
        this.featuredAsset == other.featuredAsset &&
        ZorphyCollections.equals(
          this.fulfillmentLines,
          other.fulfillmentLines,
        ) &&
        this.id == other.id &&
        this.linePrice == other.linePrice &&
        this.linePriceWithTax == other.linePriceWithTax &&
        this.lineTax == other.lineTax &&
        this.order == other.order &&
        this.orderPlacedQuantity == other.orderPlacedQuantity &&
        this.productVariant == other.productVariant &&
        this.proratedLinePrice == other.proratedLinePrice &&
        this.proratedLinePriceWithTax == other.proratedLinePriceWithTax &&
        this.proratedUnitPrice == other.proratedUnitPrice &&
        this.proratedUnitPriceWithTax == other.proratedUnitPriceWithTax &&
        this.quantity == other.quantity &&
        ZorphyCollections.equals(this.taxLines, other.taxLines) &&
        this.taxRate == other.taxRate &&
        this.unitPrice == other.unitPrice &&
        this.unitPriceChangeSinceAdded == other.unitPriceChangeSinceAdded &&
        this.unitPriceWithTax == other.unitPriceWithTax &&
        this.unitPriceWithTaxChangeSinceAdded ==
            other.unitPriceWithTaxChangeSinceAdded &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([
    createdAt,
    customFields,
    discountedLinePrice,
    discountedLinePriceWithTax,
    discountedUnitPrice,
    discountedUnitPriceWithTax,
    ZorphyCollections.hash(discounts),
    featuredAsset,
    ZorphyCollections.hash(fulfillmentLines),
    id,
    linePrice,
    linePriceWithTax,
    lineTax,
    order,
    orderPlacedQuantity,
    productVariant,
    proratedLinePrice,
    proratedLinePriceWithTax,
    proratedUnitPrice,
    proratedUnitPriceWithTax,
    quantity,
    ZorphyCollections.hash(taxLines),
    taxRate,
    unitPrice,
    unitPriceChangeSinceAdded,
    unitPriceWithTax,
    unitPriceWithTaxChangeSinceAdded,
    updatedAt,
  ]);

  @override
  String toString() =>
      'OrderLine(createdAt: ${createdAt}, customFields: ${customFields}, discountedLinePrice: ${discountedLinePrice}, discountedLinePriceWithTax: ${discountedLinePriceWithTax}, discountedUnitPrice: ${discountedUnitPrice}, discountedUnitPriceWithTax: ${discountedUnitPriceWithTax}, discounts: ${discounts}, featuredAsset: ${featuredAsset}, fulfillmentLines: ${fulfillmentLines}, id: ${id}, linePrice: ${linePrice}, linePriceWithTax: ${linePriceWithTax}, lineTax: ${lineTax}, order: ${order}, orderPlacedQuantity: ${orderPlacedQuantity}, productVariant: ${productVariant}, proratedLinePrice: ${proratedLinePrice}, proratedLinePriceWithTax: ${proratedLinePriceWithTax}, proratedUnitPrice: ${proratedUnitPrice}, proratedUnitPriceWithTax: ${proratedUnitPriceWithTax}, quantity: ${quantity}, taxLines: ${taxLines}, taxRate: ${taxRate}, unitPrice: ${unitPrice}, unitPriceChangeSinceAdded: ${unitPriceChangeSinceAdded}, unitPriceWithTax: ${unitPriceWithTax}, unitPriceWithTaxChangeSinceAdded: ${unitPriceWithTaxChangeSinceAdded}, updatedAt: ${updatedAt})';

  String get principalKey => id;

  static ZorphyBoundaryResult<OrderLine> fromWire(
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
      return BoundaryErr<OrderLine>(
        targetType: 'OrderLine',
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
          'customFields',
          'discountedLinePrice',
          'discountedLinePriceWithTax',
          'discountedUnitPrice',
          'discountedUnitPriceWithTax',
          'discounts',
          'featuredAsset',
          'fulfillmentLines',
          'id',
          'linePrice',
          'linePriceWithTax',
          'lineTax',
          'order',
          'orderPlacedQuantity',
          'productVariant',
          'proratedLinePrice',
          'proratedLinePriceWithTax',
          'proratedUnitPrice',
          'proratedUnitPriceWithTax',
          'quantity',
          'taxLines',
          'taxRate',
          'unitPrice',
          'unitPriceChangeSinceAdded',
          'unitPriceWithTax',
          'unitPriceWithTaxChangeSinceAdded',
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
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_customFields = rawMap['customFields'];
    Object? _customFields;
    if (raw_customFields != null) {
      _customFields = _boundaryAs<Object>(
        raw_customFields,
        customFieldsPointer,
        violations,
      );
    }
    final Object? raw_discountedLinePrice = rawMap['discountedLinePrice'];
    ZfaMoney? _discountedLinePrice;
    final map_discountedLinePrice = _boundaryObject(
      raw_discountedLinePrice,
      discountedLinePricePointer,
      violations,
    );
    if (map_discountedLinePrice != null) {
      ZfaMoney.fromWire(
        map_discountedLinePrice,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _discountedLinePrice = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, discountedLinePricePointer),
        ),
      );
    }
    final Object? raw_discountedLinePriceWithTax =
        rawMap['discountedLinePriceWithTax'];
    ZfaMoney? _discountedLinePriceWithTax;
    final map_discountedLinePriceWithTax = _boundaryObject(
      raw_discountedLinePriceWithTax,
      discountedLinePriceWithTaxPointer,
      violations,
    );
    if (map_discountedLinePriceWithTax != null) {
      ZfaMoney.fromWire(
        map_discountedLinePriceWithTax,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _discountedLinePriceWithTax = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, discountedLinePriceWithTaxPointer),
        ),
      );
    }
    final Object? raw_discountedUnitPrice = rawMap['discountedUnitPrice'];
    ZfaMoney? _discountedUnitPrice;
    final map_discountedUnitPrice = _boundaryObject(
      raw_discountedUnitPrice,
      discountedUnitPricePointer,
      violations,
    );
    if (map_discountedUnitPrice != null) {
      ZfaMoney.fromWire(
        map_discountedUnitPrice,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _discountedUnitPrice = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, discountedUnitPricePointer),
        ),
      );
    }
    final Object? raw_discountedUnitPriceWithTax =
        rawMap['discountedUnitPriceWithTax'];
    ZfaMoney? _discountedUnitPriceWithTax;
    final map_discountedUnitPriceWithTax = _boundaryObject(
      raw_discountedUnitPriceWithTax,
      discountedUnitPriceWithTaxPointer,
      violations,
    );
    if (map_discountedUnitPriceWithTax != null) {
      ZfaMoney.fromWire(
        map_discountedUnitPriceWithTax,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _discountedUnitPriceWithTax = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, discountedUnitPriceWithTaxPointer),
        ),
      );
    }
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
    final Object? raw_featuredAsset = rawMap['featuredAsset'];
    Asset? _featuredAsset;
    if (raw_featuredAsset != null) {
      final map_featuredAsset = _boundaryObject(
        raw_featuredAsset,
        featuredAssetPointer,
        violations,
      );
      if (map_featuredAsset != null) {
        Asset.fromWire(
          map_featuredAsset,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _featuredAsset = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, featuredAssetPointer),
          ),
        );
      }
    }
    final Object? raw_fulfillmentLines = rawMap['fulfillmentLines'];
    List<FulfillmentLine>? _fulfillmentLines;
    if (raw_fulfillmentLines != null) {
      final list_fulfillmentLines = _boundaryList(
        raw_fulfillmentLines,
        fulfillmentLinesPointer,
        violations,
      );
      if (list_fulfillmentLines != null) {
        final decoded_fulfillmentLines = <FulfillmentLine>[];
        for (var i = 0; i < list_fulfillmentLines.length; i++) {
          final path_fulfillmentLines = fulfillmentLinesPointer + '[$i]';
          final element_fulfillmentLines = _boundaryObject(
            list_fulfillmentLines[i],
            path_fulfillmentLines,
            violations,
          );
          if (element_fulfillmentLines != null) {
            FulfillmentLine.fromWire(
              element_fulfillmentLines,
              mode: mode,
              depth: depth + 1,
              maxDepth: maxDepth,
            ).fold(
              (value) => decoded_fulfillmentLines.add(value),
              (error) => violations.addAll(
                _boundaryPrefix(error.violations, path_fulfillmentLines),
              ),
            );
          }
        }
        _fulfillmentLines = decoded_fulfillmentLines;
      }
    }
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_linePrice = rawMap['linePrice'];
    ZfaMoney? _linePrice;
    final map_linePrice = _boundaryObject(
      raw_linePrice,
      linePricePointer,
      violations,
    );
    if (map_linePrice != null) {
      ZfaMoney.fromWire(
        map_linePrice,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _linePrice = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, linePricePointer),
        ),
      );
    }
    final Object? raw_linePriceWithTax = rawMap['linePriceWithTax'];
    ZfaMoney? _linePriceWithTax;
    final map_linePriceWithTax = _boundaryObject(
      raw_linePriceWithTax,
      linePriceWithTaxPointer,
      violations,
    );
    if (map_linePriceWithTax != null) {
      ZfaMoney.fromWire(
        map_linePriceWithTax,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _linePriceWithTax = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, linePriceWithTaxPointer),
        ),
      );
    }
    final Object? raw_lineTax = rawMap['lineTax'];
    ZfaMoney? _lineTax;
    final map_lineTax = _boundaryObject(
      raw_lineTax,
      lineTaxPointer,
      violations,
    );
    if (map_lineTax != null) {
      ZfaMoney.fromWire(
        map_lineTax,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _lineTax = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, lineTaxPointer),
        ),
      );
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
    final Object? raw_orderPlacedQuantity = rawMap['orderPlacedQuantity'];
    final int? _orderPlacedQuantity = _boundaryAs<int>(
      raw_orderPlacedQuantity,
      orderPlacedQuantityPointer,
      violations,
    );
    final Object? raw_productVariant = rawMap['productVariant'];
    ProductVariant? _productVariant;
    final map_productVariant = _boundaryObject(
      raw_productVariant,
      productVariantPointer,
      violations,
    );
    if (map_productVariant != null) {
      ProductVariant.fromWire(
        map_productVariant,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _productVariant = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, productVariantPointer),
        ),
      );
    }
    final Object? raw_proratedLinePrice = rawMap['proratedLinePrice'];
    ZfaMoney? _proratedLinePrice;
    final map_proratedLinePrice = _boundaryObject(
      raw_proratedLinePrice,
      proratedLinePricePointer,
      violations,
    );
    if (map_proratedLinePrice != null) {
      ZfaMoney.fromWire(
        map_proratedLinePrice,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _proratedLinePrice = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, proratedLinePricePointer),
        ),
      );
    }
    final Object? raw_proratedLinePriceWithTax =
        rawMap['proratedLinePriceWithTax'];
    ZfaMoney? _proratedLinePriceWithTax;
    final map_proratedLinePriceWithTax = _boundaryObject(
      raw_proratedLinePriceWithTax,
      proratedLinePriceWithTaxPointer,
      violations,
    );
    if (map_proratedLinePriceWithTax != null) {
      ZfaMoney.fromWire(
        map_proratedLinePriceWithTax,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _proratedLinePriceWithTax = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, proratedLinePriceWithTaxPointer),
        ),
      );
    }
    final Object? raw_proratedUnitPrice = rawMap['proratedUnitPrice'];
    ZfaMoney? _proratedUnitPrice;
    final map_proratedUnitPrice = _boundaryObject(
      raw_proratedUnitPrice,
      proratedUnitPricePointer,
      violations,
    );
    if (map_proratedUnitPrice != null) {
      ZfaMoney.fromWire(
        map_proratedUnitPrice,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _proratedUnitPrice = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, proratedUnitPricePointer),
        ),
      );
    }
    final Object? raw_proratedUnitPriceWithTax =
        rawMap['proratedUnitPriceWithTax'];
    ZfaMoney? _proratedUnitPriceWithTax;
    final map_proratedUnitPriceWithTax = _boundaryObject(
      raw_proratedUnitPriceWithTax,
      proratedUnitPriceWithTaxPointer,
      violations,
    );
    if (map_proratedUnitPriceWithTax != null) {
      ZfaMoney.fromWire(
        map_proratedUnitPriceWithTax,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _proratedUnitPriceWithTax = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, proratedUnitPriceWithTaxPointer),
        ),
      );
    }
    final Object? raw_quantity = rawMap['quantity'];
    final int? _quantity = _boundaryAs<int>(
      raw_quantity,
      quantityPointer,
      violations,
    );
    final Object? raw_taxLines = rawMap['taxLines'];
    List<TaxLine>? _taxLines;
    final list_taxLines = _boundaryList(
      raw_taxLines,
      taxLinesPointer,
      violations,
    );
    if (list_taxLines != null) {
      final decoded_taxLines = <TaxLine>[];
      for (var i = 0; i < list_taxLines.length; i++) {
        final path_taxLines = taxLinesPointer + '[$i]';
        final element_taxLines = _boundaryObject(
          list_taxLines[i],
          path_taxLines,
          violations,
        );
        if (element_taxLines != null) {
          TaxLine.fromWire(
            element_taxLines,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_taxLines.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_taxLines),
            ),
          );
        }
      }
      _taxLines = decoded_taxLines;
    }
    final Object? raw_taxRate = rawMap['taxRate'];
    final double? _taxRate = _boundaryDouble(
      raw_taxRate,
      taxRatePointer,
      violations,
    );
    final Object? raw_unitPrice = rawMap['unitPrice'];
    ZfaMoney? _unitPrice;
    final map_unitPrice = _boundaryObject(
      raw_unitPrice,
      unitPricePointer,
      violations,
    );
    if (map_unitPrice != null) {
      ZfaMoney.fromWire(
        map_unitPrice,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _unitPrice = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, unitPricePointer),
        ),
      );
    }
    final Object? raw_unitPriceChangeSinceAdded =
        rawMap['unitPriceChangeSinceAdded'];
    ZfaMoney? _unitPriceChangeSinceAdded;
    final map_unitPriceChangeSinceAdded = _boundaryObject(
      raw_unitPriceChangeSinceAdded,
      unitPriceChangeSinceAddedPointer,
      violations,
    );
    if (map_unitPriceChangeSinceAdded != null) {
      ZfaMoney.fromWire(
        map_unitPriceChangeSinceAdded,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _unitPriceChangeSinceAdded = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, unitPriceChangeSinceAddedPointer),
        ),
      );
    }
    final Object? raw_unitPriceWithTax = rawMap['unitPriceWithTax'];
    ZfaMoney? _unitPriceWithTax;
    final map_unitPriceWithTax = _boundaryObject(
      raw_unitPriceWithTax,
      unitPriceWithTaxPointer,
      violations,
    );
    if (map_unitPriceWithTax != null) {
      ZfaMoney.fromWire(
        map_unitPriceWithTax,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _unitPriceWithTax = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, unitPriceWithTaxPointer),
        ),
      );
    }
    final Object? raw_unitPriceWithTaxChangeSinceAdded =
        rawMap['unitPriceWithTaxChangeSinceAdded'];
    ZfaMoney? _unitPriceWithTaxChangeSinceAdded;
    final map_unitPriceWithTaxChangeSinceAdded = _boundaryObject(
      raw_unitPriceWithTaxChangeSinceAdded,
      unitPriceWithTaxChangeSinceAddedPointer,
      violations,
    );
    if (map_unitPriceWithTaxChangeSinceAdded != null) {
      ZfaMoney.fromWire(
        map_unitPriceWithTaxChangeSinceAdded,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _unitPriceWithTaxChangeSinceAdded = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(
            error.violations,
            unitPriceWithTaxChangeSinceAddedPointer,
          ),
        ),
      );
    }
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<OrderLine>(
        targetType: 'OrderLine',
        violations: violations,
      );
    }
    return BoundaryOk<OrderLine>(
      OrderLine.fromTrusted(
        createdAt: _createdAt!,
        customFields: _customFields,
        discountedLinePrice: _discountedLinePrice!,
        discountedLinePriceWithTax: _discountedLinePriceWithTax!,
        discountedUnitPrice: _discountedUnitPrice!,
        discountedUnitPriceWithTax: _discountedUnitPriceWithTax!,
        discounts: _discounts!,
        featuredAsset: _featuredAsset,
        fulfillmentLines: _fulfillmentLines,
        id: _id!,
        linePrice: _linePrice!,
        linePriceWithTax: _linePriceWithTax!,
        lineTax: _lineTax!,
        order: _order!,
        orderPlacedQuantity: _orderPlacedQuantity!,
        productVariant: _productVariant!,
        proratedLinePrice: _proratedLinePrice!,
        proratedLinePriceWithTax: _proratedLinePriceWithTax!,
        proratedUnitPrice: _proratedUnitPrice!,
        proratedUnitPriceWithTax: _proratedUnitPriceWithTax!,
        quantity: _quantity!,
        taxLines: _taxLines!,
        taxRate: _taxRate!,
        unitPrice: _unitPrice!,
        unitPriceChangeSinceAdded: _unitPriceChangeSinceAdded!,
        unitPriceWithTax: _unitPriceWithTax!,
        unitPriceWithTaxChangeSinceAdded: _unitPriceWithTaxChangeSinceAdded!,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding OrderLine',
      );
    }
    final map = <String, Object?>{};
    map['createdAt'] = this.createdAt.toIso8601String();
    final _customFields = this.customFields;
    if (_customFields != null) {
      map['customFields'] = _customFields;
    }
    map['discountedLinePrice'] = this.discountedLinePrice.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    map['discountedLinePriceWithTax'] = this.discountedLinePriceWithTax.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    map['discountedUnitPrice'] = this.discountedUnitPrice.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    map['discountedUnitPriceWithTax'] = this.discountedUnitPriceWithTax.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    map['discounts'] = this.discounts
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    final _featuredAsset = this.featuredAsset;
    if (_featuredAsset != null) {
      map['featuredAsset'] = _featuredAsset.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    final _fulfillmentLines = this.fulfillmentLines;
    if (_fulfillmentLines != null) {
      map['fulfillmentLines'] = _fulfillmentLines
          .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
          .toList();
    }
    map['id'] = this.id;
    map['linePrice'] = this.linePrice.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    map['linePriceWithTax'] = this.linePriceWithTax.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    map['lineTax'] = this.lineTax.toWire(depth: depth + 1, maxDepth: maxDepth);
    map['order'] = this.order.toWire(depth: depth + 1, maxDepth: maxDepth);
    map['orderPlacedQuantity'] = this.orderPlacedQuantity;
    map['productVariant'] = this.productVariant.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    map['proratedLinePrice'] = this.proratedLinePrice.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    map['proratedLinePriceWithTax'] = this.proratedLinePriceWithTax.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    map['proratedUnitPrice'] = this.proratedUnitPrice.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    map['proratedUnitPriceWithTax'] = this.proratedUnitPriceWithTax.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    map['quantity'] = this.quantity;
    map['taxLines'] = this.taxLines
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['taxRate'] = this.taxRate;
    map['unitPrice'] = this.unitPrice.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    map['unitPriceChangeSinceAdded'] = this.unitPriceChangeSinceAdded.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    map['unitPriceWithTax'] = this.unitPriceWithTax.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    map['unitPriceWithTaxChangeSinceAdded'] = this
        .unitPriceWithTaxChangeSinceAdded
        .toWire(depth: depth + 1, maxDepth: maxDepth);
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<OrderLine> fromJson(Map<String, dynamic> json) {
    return OrderLine.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [OrderLine].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<OrderLine, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      createdAtPointer => ZorphyLens<OrderLine, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      customFieldsPointer => ZorphyLens<OrderLine, Object?>(
        path: customFieldsPointer,
        get: (root) => root.customFields,
        set: (root, value) => root.copyWith(customFields: value),
      ),
      discountedLinePricePointer => ZorphyLens<OrderLine, Object?>(
        path: discountedLinePricePointer,
        get: (root) => root.discountedLinePrice,
        set: (root, value) =>
            root.copyWith(discountedLinePrice: value as ZfaMoney),
      ),
      discountedLinePriceWithTaxPointer => ZorphyLens<OrderLine, Object?>(
        path: discountedLinePriceWithTaxPointer,
        get: (root) => root.discountedLinePriceWithTax,
        set: (root, value) =>
            root.copyWith(discountedLinePriceWithTax: value as ZfaMoney),
      ),
      discountedUnitPricePointer => ZorphyLens<OrderLine, Object?>(
        path: discountedUnitPricePointer,
        get: (root) => root.discountedUnitPrice,
        set: (root, value) =>
            root.copyWith(discountedUnitPrice: value as ZfaMoney),
      ),
      discountedUnitPriceWithTaxPointer => ZorphyLens<OrderLine, Object?>(
        path: discountedUnitPriceWithTaxPointer,
        get: (root) => root.discountedUnitPriceWithTax,
        set: (root, value) =>
            root.copyWith(discountedUnitPriceWithTax: value as ZfaMoney),
      ),
      discountsPointer => ZorphyLens<OrderLine, Object?>(
        path: discountsPointer,
        get: (root) => root.discounts,
        set: (root, value) => root.copyWith(discounts: value as List<Discount>),
      ),
      featuredAssetPointer => ZorphyLens<OrderLine, Object?>(
        path: featuredAssetPointer,
        get: (root) => root.featuredAsset,
        set: (root, value) => root.copyWith(featuredAsset: value as Asset?),
      ),
      fulfillmentLinesPointer => ZorphyLens<OrderLine, Object?>(
        path: fulfillmentLinesPointer,
        get: (root) => root.fulfillmentLines,
        set: (root, value) =>
            root.copyWith(fulfillmentLines: value as List<FulfillmentLine>?),
      ),
      idPointer => ZorphyLens<OrderLine, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      linePricePointer => ZorphyLens<OrderLine, Object?>(
        path: linePricePointer,
        get: (root) => root.linePrice,
        set: (root, value) => root.copyWith(linePrice: value as ZfaMoney),
      ),
      linePriceWithTaxPointer => ZorphyLens<OrderLine, Object?>(
        path: linePriceWithTaxPointer,
        get: (root) => root.linePriceWithTax,
        set: (root, value) =>
            root.copyWith(linePriceWithTax: value as ZfaMoney),
      ),
      lineTaxPointer => ZorphyLens<OrderLine, Object?>(
        path: lineTaxPointer,
        get: (root) => root.lineTax,
        set: (root, value) => root.copyWith(lineTax: value as ZfaMoney),
      ),
      orderPointer => ZorphyLens<OrderLine, Object?>(
        path: orderPointer,
        get: (root) => root.order,
        set: (root, value) => root.copyWith(order: value as Order),
      ),
      orderPlacedQuantityPointer => ZorphyLens<OrderLine, Object?>(
        path: orderPlacedQuantityPointer,
        get: (root) => root.orderPlacedQuantity,
        set: (root, value) => root.copyWith(orderPlacedQuantity: value as int),
      ),
      productVariantPointer => ZorphyLens<OrderLine, Object?>(
        path: productVariantPointer,
        get: (root) => root.productVariant,
        set: (root, value) =>
            root.copyWith(productVariant: value as ProductVariant),
      ),
      proratedLinePricePointer => ZorphyLens<OrderLine, Object?>(
        path: proratedLinePricePointer,
        get: (root) => root.proratedLinePrice,
        set: (root, value) =>
            root.copyWith(proratedLinePrice: value as ZfaMoney),
      ),
      proratedLinePriceWithTaxPointer => ZorphyLens<OrderLine, Object?>(
        path: proratedLinePriceWithTaxPointer,
        get: (root) => root.proratedLinePriceWithTax,
        set: (root, value) =>
            root.copyWith(proratedLinePriceWithTax: value as ZfaMoney),
      ),
      proratedUnitPricePointer => ZorphyLens<OrderLine, Object?>(
        path: proratedUnitPricePointer,
        get: (root) => root.proratedUnitPrice,
        set: (root, value) =>
            root.copyWith(proratedUnitPrice: value as ZfaMoney),
      ),
      proratedUnitPriceWithTaxPointer => ZorphyLens<OrderLine, Object?>(
        path: proratedUnitPriceWithTaxPointer,
        get: (root) => root.proratedUnitPriceWithTax,
        set: (root, value) =>
            root.copyWith(proratedUnitPriceWithTax: value as ZfaMoney),
      ),
      quantityPointer => ZorphyLens<OrderLine, Object?>(
        path: quantityPointer,
        get: (root) => root.quantity,
        set: (root, value) => root.copyWith(quantity: value as int),
      ),
      taxLinesPointer => ZorphyLens<OrderLine, Object?>(
        path: taxLinesPointer,
        get: (root) => root.taxLines,
        set: (root, value) => root.copyWith(taxLines: value as List<TaxLine>),
      ),
      taxRatePointer => ZorphyLens<OrderLine, Object?>(
        path: taxRatePointer,
        get: (root) => root.taxRate,
        set: (root, value) => root.copyWith(taxRate: value as double),
      ),
      unitPricePointer => ZorphyLens<OrderLine, Object?>(
        path: unitPricePointer,
        get: (root) => root.unitPrice,
        set: (root, value) => root.copyWith(unitPrice: value as ZfaMoney),
      ),
      unitPriceChangeSinceAddedPointer => ZorphyLens<OrderLine, Object?>(
        path: unitPriceChangeSinceAddedPointer,
        get: (root) => root.unitPriceChangeSinceAdded,
        set: (root, value) =>
            root.copyWith(unitPriceChangeSinceAdded: value as ZfaMoney),
      ),
      unitPriceWithTaxPointer => ZorphyLens<OrderLine, Object?>(
        path: unitPriceWithTaxPointer,
        get: (root) => root.unitPriceWithTax,
        set: (root, value) =>
            root.copyWith(unitPriceWithTax: value as ZfaMoney),
      ),
      unitPriceWithTaxChangeSinceAddedPointer => ZorphyLens<OrderLine, Object?>(
        path: unitPriceWithTaxChangeSinceAddedPointer,
        get: (root) => root.unitPriceWithTaxChangeSinceAdded,
        set: (root, value) =>
            root.copyWith(unitPriceWithTaxChangeSinceAdded: value as ZfaMoney),
      ),
      updatedAtPointer => ZorphyLens<OrderLine, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class OrderLineCopyWith {
  OrderLine call({
    DateTime? createdAt,
    Object? customFields = _sentinel,
    ZfaMoney? discountedLinePrice,
    ZfaMoney? discountedLinePriceWithTax,
    ZfaMoney? discountedUnitPrice,
    ZfaMoney? discountedUnitPriceWithTax,
    List<Discount>? discounts,
    Object? featuredAsset = _sentinel,
    Object? fulfillmentLines = _sentinel,
    String? id,
    ZfaMoney? linePrice,
    ZfaMoney? linePriceWithTax,
    ZfaMoney? lineTax,
    Order? order,
    int? orderPlacedQuantity,
    ProductVariant? productVariant,
    ZfaMoney? proratedLinePrice,
    ZfaMoney? proratedLinePriceWithTax,
    ZfaMoney? proratedUnitPrice,
    ZfaMoney? proratedUnitPriceWithTax,
    int? quantity,
    List<TaxLine>? taxLines,
    double? taxRate,
    ZfaMoney? unitPrice,
    ZfaMoney? unitPriceChangeSinceAdded,
    ZfaMoney? unitPriceWithTax,
    ZfaMoney? unitPriceWithTaxChangeSinceAdded,
    DateTime? updatedAt,
  });
}

final class _OrderLineCopyWith implements OrderLineCopyWith {
  const _OrderLineCopyWith(this._value);

  final OrderLine _value;

  @override
  OrderLine call({
    Object? createdAt,
    Object? customFields = _sentinel,
    Object? discountedLinePrice,
    Object? discountedLinePriceWithTax,
    Object? discountedUnitPrice,
    Object? discountedUnitPriceWithTax,
    Object? discounts,
    Object? featuredAsset = _sentinel,
    Object? fulfillmentLines = _sentinel,
    Object? id,
    Object? linePrice,
    Object? linePriceWithTax,
    Object? lineTax,
    Object? order,
    Object? orderPlacedQuantity,
    Object? productVariant,
    Object? proratedLinePrice,
    Object? proratedLinePriceWithTax,
    Object? proratedUnitPrice,
    Object? proratedUnitPriceWithTax,
    Object? quantity,
    Object? taxLines,
    Object? taxRate,
    Object? unitPrice,
    Object? unitPriceChangeSinceAdded,
    Object? unitPriceWithTax,
    Object? unitPriceWithTaxChangeSinceAdded,
    Object? updatedAt,
  }) {
    _value;
    return OrderLine.fromTrusted(
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      customFields: _zorphyCopyWithIdentical(customFields, _sentinel)
          ? _value.customFields
          : customFields,
      discountedLinePrice: discountedLinePrice == null
          ? _value.discountedLinePrice
          : discountedLinePrice as ZfaMoney,
      discountedLinePriceWithTax: discountedLinePriceWithTax == null
          ? _value.discountedLinePriceWithTax
          : discountedLinePriceWithTax as ZfaMoney,
      discountedUnitPrice: discountedUnitPrice == null
          ? _value.discountedUnitPrice
          : discountedUnitPrice as ZfaMoney,
      discountedUnitPriceWithTax: discountedUnitPriceWithTax == null
          ? _value.discountedUnitPriceWithTax
          : discountedUnitPriceWithTax as ZfaMoney,
      discounts: discounts == null
          ? _value.discounts
          : discounts as List<Discount>,
      featuredAsset: _zorphyCopyWithIdentical(featuredAsset, _sentinel)
          ? _value.featuredAsset
          : featuredAsset as Asset?,
      fulfillmentLines: _zorphyCopyWithIdentical(fulfillmentLines, _sentinel)
          ? _value.fulfillmentLines
          : fulfillmentLines as List<FulfillmentLine>?,
      id: id == null ? _value.id : id as String,
      linePrice: linePrice == null ? _value.linePrice : linePrice as ZfaMoney,
      linePriceWithTax: linePriceWithTax == null
          ? _value.linePriceWithTax
          : linePriceWithTax as ZfaMoney,
      lineTax: lineTax == null ? _value.lineTax : lineTax as ZfaMoney,
      order: order == null ? _value.order : order as Order,
      orderPlacedQuantity: orderPlacedQuantity == null
          ? _value.orderPlacedQuantity
          : orderPlacedQuantity as int,
      productVariant: productVariant == null
          ? _value.productVariant
          : productVariant as ProductVariant,
      proratedLinePrice: proratedLinePrice == null
          ? _value.proratedLinePrice
          : proratedLinePrice as ZfaMoney,
      proratedLinePriceWithTax: proratedLinePriceWithTax == null
          ? _value.proratedLinePriceWithTax
          : proratedLinePriceWithTax as ZfaMoney,
      proratedUnitPrice: proratedUnitPrice == null
          ? _value.proratedUnitPrice
          : proratedUnitPrice as ZfaMoney,
      proratedUnitPriceWithTax: proratedUnitPriceWithTax == null
          ? _value.proratedUnitPriceWithTax
          : proratedUnitPriceWithTax as ZfaMoney,
      quantity: quantity == null ? _value.quantity : quantity as int,
      taxLines: taxLines == null ? _value.taxLines : taxLines as List<TaxLine>,
      taxRate: taxRate == null ? _value.taxRate : taxRate as double,
      unitPrice: unitPrice == null ? _value.unitPrice : unitPrice as ZfaMoney,
      unitPriceChangeSinceAdded: unitPriceChangeSinceAdded == null
          ? _value.unitPriceChangeSinceAdded
          : unitPriceChangeSinceAdded as ZfaMoney,
      unitPriceWithTax: unitPriceWithTax == null
          ? _value.unitPriceWithTax
          : unitPriceWithTax as ZfaMoney,
      unitPriceWithTaxChangeSinceAdded: unitPriceWithTaxChangeSinceAdded == null
          ? _value.unitPriceWithTaxChangeSinceAdded
          : unitPriceWithTaxChangeSinceAdded as ZfaMoney,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

final class OrderLinePatch implements ZorphyPatch<OrderLine> {
  OrderLinePatch({
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<Object?> customFields = const PatchValue.unchanged(),
    PatchValue<ZfaMoney> discountedLinePrice = const PatchValue.unchanged(),
    PatchValue<ZfaMoney> discountedLinePriceWithTax =
        const PatchValue.unchanged(),
    PatchValue<ZfaMoney> discountedUnitPrice = const PatchValue.unchanged(),
    PatchValue<ZfaMoney> discountedUnitPriceWithTax =
        const PatchValue.unchanged(),
    PatchValue<List<Discount>> discounts = const PatchValue.unchanged(),
    PatchValue<Asset?> featuredAsset = const PatchValue.unchanged(),
    PatchValue<List<FulfillmentLine>?> fulfillmentLines =
        const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<ZfaMoney> linePrice = const PatchValue.unchanged(),
    PatchValue<ZfaMoney> linePriceWithTax = const PatchValue.unchanged(),
    PatchValue<ZfaMoney> lineTax = const PatchValue.unchanged(),
    PatchValue<Order> order = const PatchValue.unchanged(),
    PatchValue<int> orderPlacedQuantity = const PatchValue.unchanged(),
    PatchValue<ProductVariant> productVariant = const PatchValue.unchanged(),
    PatchValue<ZfaMoney> proratedLinePrice = const PatchValue.unchanged(),
    PatchValue<ZfaMoney> proratedLinePriceWithTax =
        const PatchValue.unchanged(),
    PatchValue<ZfaMoney> proratedUnitPrice = const PatchValue.unchanged(),
    PatchValue<ZfaMoney> proratedUnitPriceWithTax =
        const PatchValue.unchanged(),
    PatchValue<int> quantity = const PatchValue.unchanged(),
    PatchValue<List<TaxLine>> taxLines = const PatchValue.unchanged(),
    PatchValue<double> taxRate = const PatchValue.unchanged(),
    PatchValue<ZfaMoney> unitPrice = const PatchValue.unchanged(),
    PatchValue<ZfaMoney> unitPriceChangeSinceAdded =
        const PatchValue.unchanged(),
    PatchValue<ZfaMoney> unitPriceWithTax = const PatchValue.unchanged(),
    PatchValue<ZfaMoney> unitPriceWithTaxChangeSinceAdded =
        const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
  }) : createdAt = createdAt,
       customFields = customFields,
       discountedLinePrice = discountedLinePrice,
       discountedLinePriceWithTax = discountedLinePriceWithTax,
       discountedUnitPrice = discountedUnitPrice,
       discountedUnitPriceWithTax = discountedUnitPriceWithTax,
       discounts = discounts,
       featuredAsset = featuredAsset,
       fulfillmentLines = fulfillmentLines,
       id = id,
       linePrice = linePrice,
       linePriceWithTax = linePriceWithTax,
       lineTax = lineTax,
       order = order,
       orderPlacedQuantity = orderPlacedQuantity,
       productVariant = productVariant,
       proratedLinePrice = proratedLinePrice,
       proratedLinePriceWithTax = proratedLinePriceWithTax,
       proratedUnitPrice = proratedUnitPrice,
       proratedUnitPriceWithTax = proratedUnitPriceWithTax,
       quantity = quantity,
       taxLines = taxLines,
       taxRate = taxRate,
       unitPrice = unitPrice,
       unitPriceChangeSinceAdded = unitPriceChangeSinceAdded,
       unitPriceWithTax = unitPriceWithTax,
       unitPriceWithTaxChangeSinceAdded = unitPriceWithTaxChangeSinceAdded,
       updatedAt = updatedAt;

  final PatchValue<DateTime> createdAt;

  final PatchValue<Object?> customFields;

  final PatchValue<ZfaMoney> discountedLinePrice;

  final PatchValue<ZfaMoney> discountedLinePriceWithTax;

  final PatchValue<ZfaMoney> discountedUnitPrice;

  final PatchValue<ZfaMoney> discountedUnitPriceWithTax;

  final PatchValue<List<Discount>> discounts;

  final PatchValue<Asset?> featuredAsset;

  final PatchValue<List<FulfillmentLine>?> fulfillmentLines;

  final PatchValue<String> id;

  final PatchValue<ZfaMoney> linePrice;

  final PatchValue<ZfaMoney> linePriceWithTax;

  final PatchValue<ZfaMoney> lineTax;

  final PatchValue<Order> order;

  final PatchValue<int> orderPlacedQuantity;

  final PatchValue<ProductVariant> productVariant;

  final PatchValue<ZfaMoney> proratedLinePrice;

  final PatchValue<ZfaMoney> proratedLinePriceWithTax;

  final PatchValue<ZfaMoney> proratedUnitPrice;

  final PatchValue<ZfaMoney> proratedUnitPriceWithTax;

  final PatchValue<int> quantity;

  final PatchValue<List<TaxLine>> taxLines;

  final PatchValue<double> taxRate;

  final PatchValue<ZfaMoney> unitPrice;

  final PatchValue<ZfaMoney> unitPriceChangeSinceAdded;

  final PatchValue<ZfaMoney> unitPriceWithTax;

  final PatchValue<ZfaMoney> unitPriceWithTaxChangeSinceAdded;

  final PatchValue<DateTime> updatedAt;

  OrderLinePatch withCreatedAt(DateTime value) {
    return OrderLinePatch(
      createdAt: PatchValue.set(value),
      customFields: this.customFields,
      discountedLinePrice: this.discountedLinePrice,
      discountedLinePriceWithTax: this.discountedLinePriceWithTax,
      discountedUnitPrice: this.discountedUnitPrice,
      discountedUnitPriceWithTax: this.discountedUnitPriceWithTax,
      discounts: this.discounts,
      featuredAsset: this.featuredAsset,
      fulfillmentLines: this.fulfillmentLines,
      id: this.id,
      linePrice: this.linePrice,
      linePriceWithTax: this.linePriceWithTax,
      lineTax: this.lineTax,
      order: this.order,
      orderPlacedQuantity: this.orderPlacedQuantity,
      productVariant: this.productVariant,
      proratedLinePrice: this.proratedLinePrice,
      proratedLinePriceWithTax: this.proratedLinePriceWithTax,
      proratedUnitPrice: this.proratedUnitPrice,
      proratedUnitPriceWithTax: this.proratedUnitPriceWithTax,
      quantity: this.quantity,
      taxLines: this.taxLines,
      taxRate: this.taxRate,
      unitPrice: this.unitPrice,
      unitPriceChangeSinceAdded: this.unitPriceChangeSinceAdded,
      unitPriceWithTax: this.unitPriceWithTax,
      unitPriceWithTaxChangeSinceAdded: this.unitPriceWithTaxChangeSinceAdded,
      updatedAt: this.updatedAt,
    );
  }

  OrderLinePatch withCustomFields(Object? value) {
    return OrderLinePatch(
      createdAt: this.createdAt,
      customFields: PatchValue.set(value),
      discountedLinePrice: this.discountedLinePrice,
      discountedLinePriceWithTax: this.discountedLinePriceWithTax,
      discountedUnitPrice: this.discountedUnitPrice,
      discountedUnitPriceWithTax: this.discountedUnitPriceWithTax,
      discounts: this.discounts,
      featuredAsset: this.featuredAsset,
      fulfillmentLines: this.fulfillmentLines,
      id: this.id,
      linePrice: this.linePrice,
      linePriceWithTax: this.linePriceWithTax,
      lineTax: this.lineTax,
      order: this.order,
      orderPlacedQuantity: this.orderPlacedQuantity,
      productVariant: this.productVariant,
      proratedLinePrice: this.proratedLinePrice,
      proratedLinePriceWithTax: this.proratedLinePriceWithTax,
      proratedUnitPrice: this.proratedUnitPrice,
      proratedUnitPriceWithTax: this.proratedUnitPriceWithTax,
      quantity: this.quantity,
      taxLines: this.taxLines,
      taxRate: this.taxRate,
      unitPrice: this.unitPrice,
      unitPriceChangeSinceAdded: this.unitPriceChangeSinceAdded,
      unitPriceWithTax: this.unitPriceWithTax,
      unitPriceWithTaxChangeSinceAdded: this.unitPriceWithTaxChangeSinceAdded,
      updatedAt: this.updatedAt,
    );
  }

  OrderLinePatch withDiscountedLinePrice(ZfaMoney value) {
    return OrderLinePatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      discountedLinePrice: PatchValue.set(value),
      discountedLinePriceWithTax: this.discountedLinePriceWithTax,
      discountedUnitPrice: this.discountedUnitPrice,
      discountedUnitPriceWithTax: this.discountedUnitPriceWithTax,
      discounts: this.discounts,
      featuredAsset: this.featuredAsset,
      fulfillmentLines: this.fulfillmentLines,
      id: this.id,
      linePrice: this.linePrice,
      linePriceWithTax: this.linePriceWithTax,
      lineTax: this.lineTax,
      order: this.order,
      orderPlacedQuantity: this.orderPlacedQuantity,
      productVariant: this.productVariant,
      proratedLinePrice: this.proratedLinePrice,
      proratedLinePriceWithTax: this.proratedLinePriceWithTax,
      proratedUnitPrice: this.proratedUnitPrice,
      proratedUnitPriceWithTax: this.proratedUnitPriceWithTax,
      quantity: this.quantity,
      taxLines: this.taxLines,
      taxRate: this.taxRate,
      unitPrice: this.unitPrice,
      unitPriceChangeSinceAdded: this.unitPriceChangeSinceAdded,
      unitPriceWithTax: this.unitPriceWithTax,
      unitPriceWithTaxChangeSinceAdded: this.unitPriceWithTaxChangeSinceAdded,
      updatedAt: this.updatedAt,
    );
  }

  OrderLinePatch withDiscountedLinePriceWithTax(ZfaMoney value) {
    return OrderLinePatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      discountedLinePrice: this.discountedLinePrice,
      discountedLinePriceWithTax: PatchValue.set(value),
      discountedUnitPrice: this.discountedUnitPrice,
      discountedUnitPriceWithTax: this.discountedUnitPriceWithTax,
      discounts: this.discounts,
      featuredAsset: this.featuredAsset,
      fulfillmentLines: this.fulfillmentLines,
      id: this.id,
      linePrice: this.linePrice,
      linePriceWithTax: this.linePriceWithTax,
      lineTax: this.lineTax,
      order: this.order,
      orderPlacedQuantity: this.orderPlacedQuantity,
      productVariant: this.productVariant,
      proratedLinePrice: this.proratedLinePrice,
      proratedLinePriceWithTax: this.proratedLinePriceWithTax,
      proratedUnitPrice: this.proratedUnitPrice,
      proratedUnitPriceWithTax: this.proratedUnitPriceWithTax,
      quantity: this.quantity,
      taxLines: this.taxLines,
      taxRate: this.taxRate,
      unitPrice: this.unitPrice,
      unitPriceChangeSinceAdded: this.unitPriceChangeSinceAdded,
      unitPriceWithTax: this.unitPriceWithTax,
      unitPriceWithTaxChangeSinceAdded: this.unitPriceWithTaxChangeSinceAdded,
      updatedAt: this.updatedAt,
    );
  }

  OrderLinePatch withDiscountedUnitPrice(ZfaMoney value) {
    return OrderLinePatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      discountedLinePrice: this.discountedLinePrice,
      discountedLinePriceWithTax: this.discountedLinePriceWithTax,
      discountedUnitPrice: PatchValue.set(value),
      discountedUnitPriceWithTax: this.discountedUnitPriceWithTax,
      discounts: this.discounts,
      featuredAsset: this.featuredAsset,
      fulfillmentLines: this.fulfillmentLines,
      id: this.id,
      linePrice: this.linePrice,
      linePriceWithTax: this.linePriceWithTax,
      lineTax: this.lineTax,
      order: this.order,
      orderPlacedQuantity: this.orderPlacedQuantity,
      productVariant: this.productVariant,
      proratedLinePrice: this.proratedLinePrice,
      proratedLinePriceWithTax: this.proratedLinePriceWithTax,
      proratedUnitPrice: this.proratedUnitPrice,
      proratedUnitPriceWithTax: this.proratedUnitPriceWithTax,
      quantity: this.quantity,
      taxLines: this.taxLines,
      taxRate: this.taxRate,
      unitPrice: this.unitPrice,
      unitPriceChangeSinceAdded: this.unitPriceChangeSinceAdded,
      unitPriceWithTax: this.unitPriceWithTax,
      unitPriceWithTaxChangeSinceAdded: this.unitPriceWithTaxChangeSinceAdded,
      updatedAt: this.updatedAt,
    );
  }

  OrderLinePatch withDiscountedUnitPriceWithTax(ZfaMoney value) {
    return OrderLinePatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      discountedLinePrice: this.discountedLinePrice,
      discountedLinePriceWithTax: this.discountedLinePriceWithTax,
      discountedUnitPrice: this.discountedUnitPrice,
      discountedUnitPriceWithTax: PatchValue.set(value),
      discounts: this.discounts,
      featuredAsset: this.featuredAsset,
      fulfillmentLines: this.fulfillmentLines,
      id: this.id,
      linePrice: this.linePrice,
      linePriceWithTax: this.linePriceWithTax,
      lineTax: this.lineTax,
      order: this.order,
      orderPlacedQuantity: this.orderPlacedQuantity,
      productVariant: this.productVariant,
      proratedLinePrice: this.proratedLinePrice,
      proratedLinePriceWithTax: this.proratedLinePriceWithTax,
      proratedUnitPrice: this.proratedUnitPrice,
      proratedUnitPriceWithTax: this.proratedUnitPriceWithTax,
      quantity: this.quantity,
      taxLines: this.taxLines,
      taxRate: this.taxRate,
      unitPrice: this.unitPrice,
      unitPriceChangeSinceAdded: this.unitPriceChangeSinceAdded,
      unitPriceWithTax: this.unitPriceWithTax,
      unitPriceWithTaxChangeSinceAdded: this.unitPriceWithTaxChangeSinceAdded,
      updatedAt: this.updatedAt,
    );
  }

  OrderLinePatch withDiscounts(List<Discount> value) {
    return OrderLinePatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      discountedLinePrice: this.discountedLinePrice,
      discountedLinePriceWithTax: this.discountedLinePriceWithTax,
      discountedUnitPrice: this.discountedUnitPrice,
      discountedUnitPriceWithTax: this.discountedUnitPriceWithTax,
      discounts: PatchValue.set(value),
      featuredAsset: this.featuredAsset,
      fulfillmentLines: this.fulfillmentLines,
      id: this.id,
      linePrice: this.linePrice,
      linePriceWithTax: this.linePriceWithTax,
      lineTax: this.lineTax,
      order: this.order,
      orderPlacedQuantity: this.orderPlacedQuantity,
      productVariant: this.productVariant,
      proratedLinePrice: this.proratedLinePrice,
      proratedLinePriceWithTax: this.proratedLinePriceWithTax,
      proratedUnitPrice: this.proratedUnitPrice,
      proratedUnitPriceWithTax: this.proratedUnitPriceWithTax,
      quantity: this.quantity,
      taxLines: this.taxLines,
      taxRate: this.taxRate,
      unitPrice: this.unitPrice,
      unitPriceChangeSinceAdded: this.unitPriceChangeSinceAdded,
      unitPriceWithTax: this.unitPriceWithTax,
      unitPriceWithTaxChangeSinceAdded: this.unitPriceWithTaxChangeSinceAdded,
      updatedAt: this.updatedAt,
    );
  }

  OrderLinePatch withFeaturedAsset(Asset? value) {
    return OrderLinePatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      discountedLinePrice: this.discountedLinePrice,
      discountedLinePriceWithTax: this.discountedLinePriceWithTax,
      discountedUnitPrice: this.discountedUnitPrice,
      discountedUnitPriceWithTax: this.discountedUnitPriceWithTax,
      discounts: this.discounts,
      featuredAsset: PatchValue.set(value),
      fulfillmentLines: this.fulfillmentLines,
      id: this.id,
      linePrice: this.linePrice,
      linePriceWithTax: this.linePriceWithTax,
      lineTax: this.lineTax,
      order: this.order,
      orderPlacedQuantity: this.orderPlacedQuantity,
      productVariant: this.productVariant,
      proratedLinePrice: this.proratedLinePrice,
      proratedLinePriceWithTax: this.proratedLinePriceWithTax,
      proratedUnitPrice: this.proratedUnitPrice,
      proratedUnitPriceWithTax: this.proratedUnitPriceWithTax,
      quantity: this.quantity,
      taxLines: this.taxLines,
      taxRate: this.taxRate,
      unitPrice: this.unitPrice,
      unitPriceChangeSinceAdded: this.unitPriceChangeSinceAdded,
      unitPriceWithTax: this.unitPriceWithTax,
      unitPriceWithTaxChangeSinceAdded: this.unitPriceWithTaxChangeSinceAdded,
      updatedAt: this.updatedAt,
    );
  }

  OrderLinePatch withFulfillmentLines(List<FulfillmentLine>? value) {
    return OrderLinePatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      discountedLinePrice: this.discountedLinePrice,
      discountedLinePriceWithTax: this.discountedLinePriceWithTax,
      discountedUnitPrice: this.discountedUnitPrice,
      discountedUnitPriceWithTax: this.discountedUnitPriceWithTax,
      discounts: this.discounts,
      featuredAsset: this.featuredAsset,
      fulfillmentLines: PatchValue.set(value),
      id: this.id,
      linePrice: this.linePrice,
      linePriceWithTax: this.linePriceWithTax,
      lineTax: this.lineTax,
      order: this.order,
      orderPlacedQuantity: this.orderPlacedQuantity,
      productVariant: this.productVariant,
      proratedLinePrice: this.proratedLinePrice,
      proratedLinePriceWithTax: this.proratedLinePriceWithTax,
      proratedUnitPrice: this.proratedUnitPrice,
      proratedUnitPriceWithTax: this.proratedUnitPriceWithTax,
      quantity: this.quantity,
      taxLines: this.taxLines,
      taxRate: this.taxRate,
      unitPrice: this.unitPrice,
      unitPriceChangeSinceAdded: this.unitPriceChangeSinceAdded,
      unitPriceWithTax: this.unitPriceWithTax,
      unitPriceWithTaxChangeSinceAdded: this.unitPriceWithTaxChangeSinceAdded,
      updatedAt: this.updatedAt,
    );
  }

  OrderLinePatch withId(String value) {
    return OrderLinePatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      discountedLinePrice: this.discountedLinePrice,
      discountedLinePriceWithTax: this.discountedLinePriceWithTax,
      discountedUnitPrice: this.discountedUnitPrice,
      discountedUnitPriceWithTax: this.discountedUnitPriceWithTax,
      discounts: this.discounts,
      featuredAsset: this.featuredAsset,
      fulfillmentLines: this.fulfillmentLines,
      id: PatchValue.set(value),
      linePrice: this.linePrice,
      linePriceWithTax: this.linePriceWithTax,
      lineTax: this.lineTax,
      order: this.order,
      orderPlacedQuantity: this.orderPlacedQuantity,
      productVariant: this.productVariant,
      proratedLinePrice: this.proratedLinePrice,
      proratedLinePriceWithTax: this.proratedLinePriceWithTax,
      proratedUnitPrice: this.proratedUnitPrice,
      proratedUnitPriceWithTax: this.proratedUnitPriceWithTax,
      quantity: this.quantity,
      taxLines: this.taxLines,
      taxRate: this.taxRate,
      unitPrice: this.unitPrice,
      unitPriceChangeSinceAdded: this.unitPriceChangeSinceAdded,
      unitPriceWithTax: this.unitPriceWithTax,
      unitPriceWithTaxChangeSinceAdded: this.unitPriceWithTaxChangeSinceAdded,
      updatedAt: this.updatedAt,
    );
  }

  OrderLinePatch withLinePrice(ZfaMoney value) {
    return OrderLinePatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      discountedLinePrice: this.discountedLinePrice,
      discountedLinePriceWithTax: this.discountedLinePriceWithTax,
      discountedUnitPrice: this.discountedUnitPrice,
      discountedUnitPriceWithTax: this.discountedUnitPriceWithTax,
      discounts: this.discounts,
      featuredAsset: this.featuredAsset,
      fulfillmentLines: this.fulfillmentLines,
      id: this.id,
      linePrice: PatchValue.set(value),
      linePriceWithTax: this.linePriceWithTax,
      lineTax: this.lineTax,
      order: this.order,
      orderPlacedQuantity: this.orderPlacedQuantity,
      productVariant: this.productVariant,
      proratedLinePrice: this.proratedLinePrice,
      proratedLinePriceWithTax: this.proratedLinePriceWithTax,
      proratedUnitPrice: this.proratedUnitPrice,
      proratedUnitPriceWithTax: this.proratedUnitPriceWithTax,
      quantity: this.quantity,
      taxLines: this.taxLines,
      taxRate: this.taxRate,
      unitPrice: this.unitPrice,
      unitPriceChangeSinceAdded: this.unitPriceChangeSinceAdded,
      unitPriceWithTax: this.unitPriceWithTax,
      unitPriceWithTaxChangeSinceAdded: this.unitPriceWithTaxChangeSinceAdded,
      updatedAt: this.updatedAt,
    );
  }

  OrderLinePatch withLinePriceWithTax(ZfaMoney value) {
    return OrderLinePatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      discountedLinePrice: this.discountedLinePrice,
      discountedLinePriceWithTax: this.discountedLinePriceWithTax,
      discountedUnitPrice: this.discountedUnitPrice,
      discountedUnitPriceWithTax: this.discountedUnitPriceWithTax,
      discounts: this.discounts,
      featuredAsset: this.featuredAsset,
      fulfillmentLines: this.fulfillmentLines,
      id: this.id,
      linePrice: this.linePrice,
      linePriceWithTax: PatchValue.set(value),
      lineTax: this.lineTax,
      order: this.order,
      orderPlacedQuantity: this.orderPlacedQuantity,
      productVariant: this.productVariant,
      proratedLinePrice: this.proratedLinePrice,
      proratedLinePriceWithTax: this.proratedLinePriceWithTax,
      proratedUnitPrice: this.proratedUnitPrice,
      proratedUnitPriceWithTax: this.proratedUnitPriceWithTax,
      quantity: this.quantity,
      taxLines: this.taxLines,
      taxRate: this.taxRate,
      unitPrice: this.unitPrice,
      unitPriceChangeSinceAdded: this.unitPriceChangeSinceAdded,
      unitPriceWithTax: this.unitPriceWithTax,
      unitPriceWithTaxChangeSinceAdded: this.unitPriceWithTaxChangeSinceAdded,
      updatedAt: this.updatedAt,
    );
  }

  OrderLinePatch withLineTax(ZfaMoney value) {
    return OrderLinePatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      discountedLinePrice: this.discountedLinePrice,
      discountedLinePriceWithTax: this.discountedLinePriceWithTax,
      discountedUnitPrice: this.discountedUnitPrice,
      discountedUnitPriceWithTax: this.discountedUnitPriceWithTax,
      discounts: this.discounts,
      featuredAsset: this.featuredAsset,
      fulfillmentLines: this.fulfillmentLines,
      id: this.id,
      linePrice: this.linePrice,
      linePriceWithTax: this.linePriceWithTax,
      lineTax: PatchValue.set(value),
      order: this.order,
      orderPlacedQuantity: this.orderPlacedQuantity,
      productVariant: this.productVariant,
      proratedLinePrice: this.proratedLinePrice,
      proratedLinePriceWithTax: this.proratedLinePriceWithTax,
      proratedUnitPrice: this.proratedUnitPrice,
      proratedUnitPriceWithTax: this.proratedUnitPriceWithTax,
      quantity: this.quantity,
      taxLines: this.taxLines,
      taxRate: this.taxRate,
      unitPrice: this.unitPrice,
      unitPriceChangeSinceAdded: this.unitPriceChangeSinceAdded,
      unitPriceWithTax: this.unitPriceWithTax,
      unitPriceWithTaxChangeSinceAdded: this.unitPriceWithTaxChangeSinceAdded,
      updatedAt: this.updatedAt,
    );
  }

  OrderLinePatch withOrder(Order value) {
    return OrderLinePatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      discountedLinePrice: this.discountedLinePrice,
      discountedLinePriceWithTax: this.discountedLinePriceWithTax,
      discountedUnitPrice: this.discountedUnitPrice,
      discountedUnitPriceWithTax: this.discountedUnitPriceWithTax,
      discounts: this.discounts,
      featuredAsset: this.featuredAsset,
      fulfillmentLines: this.fulfillmentLines,
      id: this.id,
      linePrice: this.linePrice,
      linePriceWithTax: this.linePriceWithTax,
      lineTax: this.lineTax,
      order: PatchValue.set(value),
      orderPlacedQuantity: this.orderPlacedQuantity,
      productVariant: this.productVariant,
      proratedLinePrice: this.proratedLinePrice,
      proratedLinePriceWithTax: this.proratedLinePriceWithTax,
      proratedUnitPrice: this.proratedUnitPrice,
      proratedUnitPriceWithTax: this.proratedUnitPriceWithTax,
      quantity: this.quantity,
      taxLines: this.taxLines,
      taxRate: this.taxRate,
      unitPrice: this.unitPrice,
      unitPriceChangeSinceAdded: this.unitPriceChangeSinceAdded,
      unitPriceWithTax: this.unitPriceWithTax,
      unitPriceWithTaxChangeSinceAdded: this.unitPriceWithTaxChangeSinceAdded,
      updatedAt: this.updatedAt,
    );
  }

  OrderLinePatch withOrderPlacedQuantity(int value) {
    return OrderLinePatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      discountedLinePrice: this.discountedLinePrice,
      discountedLinePriceWithTax: this.discountedLinePriceWithTax,
      discountedUnitPrice: this.discountedUnitPrice,
      discountedUnitPriceWithTax: this.discountedUnitPriceWithTax,
      discounts: this.discounts,
      featuredAsset: this.featuredAsset,
      fulfillmentLines: this.fulfillmentLines,
      id: this.id,
      linePrice: this.linePrice,
      linePriceWithTax: this.linePriceWithTax,
      lineTax: this.lineTax,
      order: this.order,
      orderPlacedQuantity: PatchValue.set(value),
      productVariant: this.productVariant,
      proratedLinePrice: this.proratedLinePrice,
      proratedLinePriceWithTax: this.proratedLinePriceWithTax,
      proratedUnitPrice: this.proratedUnitPrice,
      proratedUnitPriceWithTax: this.proratedUnitPriceWithTax,
      quantity: this.quantity,
      taxLines: this.taxLines,
      taxRate: this.taxRate,
      unitPrice: this.unitPrice,
      unitPriceChangeSinceAdded: this.unitPriceChangeSinceAdded,
      unitPriceWithTax: this.unitPriceWithTax,
      unitPriceWithTaxChangeSinceAdded: this.unitPriceWithTaxChangeSinceAdded,
      updatedAt: this.updatedAt,
    );
  }

  OrderLinePatch withProductVariant(ProductVariant value) {
    return OrderLinePatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      discountedLinePrice: this.discountedLinePrice,
      discountedLinePriceWithTax: this.discountedLinePriceWithTax,
      discountedUnitPrice: this.discountedUnitPrice,
      discountedUnitPriceWithTax: this.discountedUnitPriceWithTax,
      discounts: this.discounts,
      featuredAsset: this.featuredAsset,
      fulfillmentLines: this.fulfillmentLines,
      id: this.id,
      linePrice: this.linePrice,
      linePriceWithTax: this.linePriceWithTax,
      lineTax: this.lineTax,
      order: this.order,
      orderPlacedQuantity: this.orderPlacedQuantity,
      productVariant: PatchValue.set(value),
      proratedLinePrice: this.proratedLinePrice,
      proratedLinePriceWithTax: this.proratedLinePriceWithTax,
      proratedUnitPrice: this.proratedUnitPrice,
      proratedUnitPriceWithTax: this.proratedUnitPriceWithTax,
      quantity: this.quantity,
      taxLines: this.taxLines,
      taxRate: this.taxRate,
      unitPrice: this.unitPrice,
      unitPriceChangeSinceAdded: this.unitPriceChangeSinceAdded,
      unitPriceWithTax: this.unitPriceWithTax,
      unitPriceWithTaxChangeSinceAdded: this.unitPriceWithTaxChangeSinceAdded,
      updatedAt: this.updatedAt,
    );
  }

  OrderLinePatch withProratedLinePrice(ZfaMoney value) {
    return OrderLinePatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      discountedLinePrice: this.discountedLinePrice,
      discountedLinePriceWithTax: this.discountedLinePriceWithTax,
      discountedUnitPrice: this.discountedUnitPrice,
      discountedUnitPriceWithTax: this.discountedUnitPriceWithTax,
      discounts: this.discounts,
      featuredAsset: this.featuredAsset,
      fulfillmentLines: this.fulfillmentLines,
      id: this.id,
      linePrice: this.linePrice,
      linePriceWithTax: this.linePriceWithTax,
      lineTax: this.lineTax,
      order: this.order,
      orderPlacedQuantity: this.orderPlacedQuantity,
      productVariant: this.productVariant,
      proratedLinePrice: PatchValue.set(value),
      proratedLinePriceWithTax: this.proratedLinePriceWithTax,
      proratedUnitPrice: this.proratedUnitPrice,
      proratedUnitPriceWithTax: this.proratedUnitPriceWithTax,
      quantity: this.quantity,
      taxLines: this.taxLines,
      taxRate: this.taxRate,
      unitPrice: this.unitPrice,
      unitPriceChangeSinceAdded: this.unitPriceChangeSinceAdded,
      unitPriceWithTax: this.unitPriceWithTax,
      unitPriceWithTaxChangeSinceAdded: this.unitPriceWithTaxChangeSinceAdded,
      updatedAt: this.updatedAt,
    );
  }

  OrderLinePatch withProratedLinePriceWithTax(ZfaMoney value) {
    return OrderLinePatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      discountedLinePrice: this.discountedLinePrice,
      discountedLinePriceWithTax: this.discountedLinePriceWithTax,
      discountedUnitPrice: this.discountedUnitPrice,
      discountedUnitPriceWithTax: this.discountedUnitPriceWithTax,
      discounts: this.discounts,
      featuredAsset: this.featuredAsset,
      fulfillmentLines: this.fulfillmentLines,
      id: this.id,
      linePrice: this.linePrice,
      linePriceWithTax: this.linePriceWithTax,
      lineTax: this.lineTax,
      order: this.order,
      orderPlacedQuantity: this.orderPlacedQuantity,
      productVariant: this.productVariant,
      proratedLinePrice: this.proratedLinePrice,
      proratedLinePriceWithTax: PatchValue.set(value),
      proratedUnitPrice: this.proratedUnitPrice,
      proratedUnitPriceWithTax: this.proratedUnitPriceWithTax,
      quantity: this.quantity,
      taxLines: this.taxLines,
      taxRate: this.taxRate,
      unitPrice: this.unitPrice,
      unitPriceChangeSinceAdded: this.unitPriceChangeSinceAdded,
      unitPriceWithTax: this.unitPriceWithTax,
      unitPriceWithTaxChangeSinceAdded: this.unitPriceWithTaxChangeSinceAdded,
      updatedAt: this.updatedAt,
    );
  }

  OrderLinePatch withProratedUnitPrice(ZfaMoney value) {
    return OrderLinePatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      discountedLinePrice: this.discountedLinePrice,
      discountedLinePriceWithTax: this.discountedLinePriceWithTax,
      discountedUnitPrice: this.discountedUnitPrice,
      discountedUnitPriceWithTax: this.discountedUnitPriceWithTax,
      discounts: this.discounts,
      featuredAsset: this.featuredAsset,
      fulfillmentLines: this.fulfillmentLines,
      id: this.id,
      linePrice: this.linePrice,
      linePriceWithTax: this.linePriceWithTax,
      lineTax: this.lineTax,
      order: this.order,
      orderPlacedQuantity: this.orderPlacedQuantity,
      productVariant: this.productVariant,
      proratedLinePrice: this.proratedLinePrice,
      proratedLinePriceWithTax: this.proratedLinePriceWithTax,
      proratedUnitPrice: PatchValue.set(value),
      proratedUnitPriceWithTax: this.proratedUnitPriceWithTax,
      quantity: this.quantity,
      taxLines: this.taxLines,
      taxRate: this.taxRate,
      unitPrice: this.unitPrice,
      unitPriceChangeSinceAdded: this.unitPriceChangeSinceAdded,
      unitPriceWithTax: this.unitPriceWithTax,
      unitPriceWithTaxChangeSinceAdded: this.unitPriceWithTaxChangeSinceAdded,
      updatedAt: this.updatedAt,
    );
  }

  OrderLinePatch withProratedUnitPriceWithTax(ZfaMoney value) {
    return OrderLinePatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      discountedLinePrice: this.discountedLinePrice,
      discountedLinePriceWithTax: this.discountedLinePriceWithTax,
      discountedUnitPrice: this.discountedUnitPrice,
      discountedUnitPriceWithTax: this.discountedUnitPriceWithTax,
      discounts: this.discounts,
      featuredAsset: this.featuredAsset,
      fulfillmentLines: this.fulfillmentLines,
      id: this.id,
      linePrice: this.linePrice,
      linePriceWithTax: this.linePriceWithTax,
      lineTax: this.lineTax,
      order: this.order,
      orderPlacedQuantity: this.orderPlacedQuantity,
      productVariant: this.productVariant,
      proratedLinePrice: this.proratedLinePrice,
      proratedLinePriceWithTax: this.proratedLinePriceWithTax,
      proratedUnitPrice: this.proratedUnitPrice,
      proratedUnitPriceWithTax: PatchValue.set(value),
      quantity: this.quantity,
      taxLines: this.taxLines,
      taxRate: this.taxRate,
      unitPrice: this.unitPrice,
      unitPriceChangeSinceAdded: this.unitPriceChangeSinceAdded,
      unitPriceWithTax: this.unitPriceWithTax,
      unitPriceWithTaxChangeSinceAdded: this.unitPriceWithTaxChangeSinceAdded,
      updatedAt: this.updatedAt,
    );
  }

  OrderLinePatch withQuantity(int value) {
    return OrderLinePatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      discountedLinePrice: this.discountedLinePrice,
      discountedLinePriceWithTax: this.discountedLinePriceWithTax,
      discountedUnitPrice: this.discountedUnitPrice,
      discountedUnitPriceWithTax: this.discountedUnitPriceWithTax,
      discounts: this.discounts,
      featuredAsset: this.featuredAsset,
      fulfillmentLines: this.fulfillmentLines,
      id: this.id,
      linePrice: this.linePrice,
      linePriceWithTax: this.linePriceWithTax,
      lineTax: this.lineTax,
      order: this.order,
      orderPlacedQuantity: this.orderPlacedQuantity,
      productVariant: this.productVariant,
      proratedLinePrice: this.proratedLinePrice,
      proratedLinePriceWithTax: this.proratedLinePriceWithTax,
      proratedUnitPrice: this.proratedUnitPrice,
      proratedUnitPriceWithTax: this.proratedUnitPriceWithTax,
      quantity: PatchValue.set(value),
      taxLines: this.taxLines,
      taxRate: this.taxRate,
      unitPrice: this.unitPrice,
      unitPriceChangeSinceAdded: this.unitPriceChangeSinceAdded,
      unitPriceWithTax: this.unitPriceWithTax,
      unitPriceWithTaxChangeSinceAdded: this.unitPriceWithTaxChangeSinceAdded,
      updatedAt: this.updatedAt,
    );
  }

  OrderLinePatch withTaxLines(List<TaxLine> value) {
    return OrderLinePatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      discountedLinePrice: this.discountedLinePrice,
      discountedLinePriceWithTax: this.discountedLinePriceWithTax,
      discountedUnitPrice: this.discountedUnitPrice,
      discountedUnitPriceWithTax: this.discountedUnitPriceWithTax,
      discounts: this.discounts,
      featuredAsset: this.featuredAsset,
      fulfillmentLines: this.fulfillmentLines,
      id: this.id,
      linePrice: this.linePrice,
      linePriceWithTax: this.linePriceWithTax,
      lineTax: this.lineTax,
      order: this.order,
      orderPlacedQuantity: this.orderPlacedQuantity,
      productVariant: this.productVariant,
      proratedLinePrice: this.proratedLinePrice,
      proratedLinePriceWithTax: this.proratedLinePriceWithTax,
      proratedUnitPrice: this.proratedUnitPrice,
      proratedUnitPriceWithTax: this.proratedUnitPriceWithTax,
      quantity: this.quantity,
      taxLines: PatchValue.set(value),
      taxRate: this.taxRate,
      unitPrice: this.unitPrice,
      unitPriceChangeSinceAdded: this.unitPriceChangeSinceAdded,
      unitPriceWithTax: this.unitPriceWithTax,
      unitPriceWithTaxChangeSinceAdded: this.unitPriceWithTaxChangeSinceAdded,
      updatedAt: this.updatedAt,
    );
  }

  OrderLinePatch withTaxRate(double value) {
    return OrderLinePatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      discountedLinePrice: this.discountedLinePrice,
      discountedLinePriceWithTax: this.discountedLinePriceWithTax,
      discountedUnitPrice: this.discountedUnitPrice,
      discountedUnitPriceWithTax: this.discountedUnitPriceWithTax,
      discounts: this.discounts,
      featuredAsset: this.featuredAsset,
      fulfillmentLines: this.fulfillmentLines,
      id: this.id,
      linePrice: this.linePrice,
      linePriceWithTax: this.linePriceWithTax,
      lineTax: this.lineTax,
      order: this.order,
      orderPlacedQuantity: this.orderPlacedQuantity,
      productVariant: this.productVariant,
      proratedLinePrice: this.proratedLinePrice,
      proratedLinePriceWithTax: this.proratedLinePriceWithTax,
      proratedUnitPrice: this.proratedUnitPrice,
      proratedUnitPriceWithTax: this.proratedUnitPriceWithTax,
      quantity: this.quantity,
      taxLines: this.taxLines,
      taxRate: PatchValue.set(value),
      unitPrice: this.unitPrice,
      unitPriceChangeSinceAdded: this.unitPriceChangeSinceAdded,
      unitPriceWithTax: this.unitPriceWithTax,
      unitPriceWithTaxChangeSinceAdded: this.unitPriceWithTaxChangeSinceAdded,
      updatedAt: this.updatedAt,
    );
  }

  OrderLinePatch withUnitPrice(ZfaMoney value) {
    return OrderLinePatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      discountedLinePrice: this.discountedLinePrice,
      discountedLinePriceWithTax: this.discountedLinePriceWithTax,
      discountedUnitPrice: this.discountedUnitPrice,
      discountedUnitPriceWithTax: this.discountedUnitPriceWithTax,
      discounts: this.discounts,
      featuredAsset: this.featuredAsset,
      fulfillmentLines: this.fulfillmentLines,
      id: this.id,
      linePrice: this.linePrice,
      linePriceWithTax: this.linePriceWithTax,
      lineTax: this.lineTax,
      order: this.order,
      orderPlacedQuantity: this.orderPlacedQuantity,
      productVariant: this.productVariant,
      proratedLinePrice: this.proratedLinePrice,
      proratedLinePriceWithTax: this.proratedLinePriceWithTax,
      proratedUnitPrice: this.proratedUnitPrice,
      proratedUnitPriceWithTax: this.proratedUnitPriceWithTax,
      quantity: this.quantity,
      taxLines: this.taxLines,
      taxRate: this.taxRate,
      unitPrice: PatchValue.set(value),
      unitPriceChangeSinceAdded: this.unitPriceChangeSinceAdded,
      unitPriceWithTax: this.unitPriceWithTax,
      unitPriceWithTaxChangeSinceAdded: this.unitPriceWithTaxChangeSinceAdded,
      updatedAt: this.updatedAt,
    );
  }

  OrderLinePatch withUnitPriceChangeSinceAdded(ZfaMoney value) {
    return OrderLinePatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      discountedLinePrice: this.discountedLinePrice,
      discountedLinePriceWithTax: this.discountedLinePriceWithTax,
      discountedUnitPrice: this.discountedUnitPrice,
      discountedUnitPriceWithTax: this.discountedUnitPriceWithTax,
      discounts: this.discounts,
      featuredAsset: this.featuredAsset,
      fulfillmentLines: this.fulfillmentLines,
      id: this.id,
      linePrice: this.linePrice,
      linePriceWithTax: this.linePriceWithTax,
      lineTax: this.lineTax,
      order: this.order,
      orderPlacedQuantity: this.orderPlacedQuantity,
      productVariant: this.productVariant,
      proratedLinePrice: this.proratedLinePrice,
      proratedLinePriceWithTax: this.proratedLinePriceWithTax,
      proratedUnitPrice: this.proratedUnitPrice,
      proratedUnitPriceWithTax: this.proratedUnitPriceWithTax,
      quantity: this.quantity,
      taxLines: this.taxLines,
      taxRate: this.taxRate,
      unitPrice: this.unitPrice,
      unitPriceChangeSinceAdded: PatchValue.set(value),
      unitPriceWithTax: this.unitPriceWithTax,
      unitPriceWithTaxChangeSinceAdded: this.unitPriceWithTaxChangeSinceAdded,
      updatedAt: this.updatedAt,
    );
  }

  OrderLinePatch withUnitPriceWithTax(ZfaMoney value) {
    return OrderLinePatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      discountedLinePrice: this.discountedLinePrice,
      discountedLinePriceWithTax: this.discountedLinePriceWithTax,
      discountedUnitPrice: this.discountedUnitPrice,
      discountedUnitPriceWithTax: this.discountedUnitPriceWithTax,
      discounts: this.discounts,
      featuredAsset: this.featuredAsset,
      fulfillmentLines: this.fulfillmentLines,
      id: this.id,
      linePrice: this.linePrice,
      linePriceWithTax: this.linePriceWithTax,
      lineTax: this.lineTax,
      order: this.order,
      orderPlacedQuantity: this.orderPlacedQuantity,
      productVariant: this.productVariant,
      proratedLinePrice: this.proratedLinePrice,
      proratedLinePriceWithTax: this.proratedLinePriceWithTax,
      proratedUnitPrice: this.proratedUnitPrice,
      proratedUnitPriceWithTax: this.proratedUnitPriceWithTax,
      quantity: this.quantity,
      taxLines: this.taxLines,
      taxRate: this.taxRate,
      unitPrice: this.unitPrice,
      unitPriceChangeSinceAdded: this.unitPriceChangeSinceAdded,
      unitPriceWithTax: PatchValue.set(value),
      unitPriceWithTaxChangeSinceAdded: this.unitPriceWithTaxChangeSinceAdded,
      updatedAt: this.updatedAt,
    );
  }

  OrderLinePatch withUnitPriceWithTaxChangeSinceAdded(ZfaMoney value) {
    return OrderLinePatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      discountedLinePrice: this.discountedLinePrice,
      discountedLinePriceWithTax: this.discountedLinePriceWithTax,
      discountedUnitPrice: this.discountedUnitPrice,
      discountedUnitPriceWithTax: this.discountedUnitPriceWithTax,
      discounts: this.discounts,
      featuredAsset: this.featuredAsset,
      fulfillmentLines: this.fulfillmentLines,
      id: this.id,
      linePrice: this.linePrice,
      linePriceWithTax: this.linePriceWithTax,
      lineTax: this.lineTax,
      order: this.order,
      orderPlacedQuantity: this.orderPlacedQuantity,
      productVariant: this.productVariant,
      proratedLinePrice: this.proratedLinePrice,
      proratedLinePriceWithTax: this.proratedLinePriceWithTax,
      proratedUnitPrice: this.proratedUnitPrice,
      proratedUnitPriceWithTax: this.proratedUnitPriceWithTax,
      quantity: this.quantity,
      taxLines: this.taxLines,
      taxRate: this.taxRate,
      unitPrice: this.unitPrice,
      unitPriceChangeSinceAdded: this.unitPriceChangeSinceAdded,
      unitPriceWithTax: this.unitPriceWithTax,
      unitPriceWithTaxChangeSinceAdded: PatchValue.set(value),
      updatedAt: this.updatedAt,
    );
  }

  OrderLinePatch withUpdatedAt(DateTime value) {
    return OrderLinePatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      discountedLinePrice: this.discountedLinePrice,
      discountedLinePriceWithTax: this.discountedLinePriceWithTax,
      discountedUnitPrice: this.discountedUnitPrice,
      discountedUnitPriceWithTax: this.discountedUnitPriceWithTax,
      discounts: this.discounts,
      featuredAsset: this.featuredAsset,
      fulfillmentLines: this.fulfillmentLines,
      id: this.id,
      linePrice: this.linePrice,
      linePriceWithTax: this.linePriceWithTax,
      lineTax: this.lineTax,
      order: this.order,
      orderPlacedQuantity: this.orderPlacedQuantity,
      productVariant: this.productVariant,
      proratedLinePrice: this.proratedLinePrice,
      proratedLinePriceWithTax: this.proratedLinePriceWithTax,
      proratedUnitPrice: this.proratedUnitPrice,
      proratedUnitPriceWithTax: this.proratedUnitPriceWithTax,
      quantity: this.quantity,
      taxLines: this.taxLines,
      taxRate: this.taxRate,
      unitPrice: this.unitPrice,
      unitPriceChangeSinceAdded: this.unitPriceChangeSinceAdded,
      unitPriceWithTax: this.unitPriceWithTax,
      unitPriceWithTaxChangeSinceAdded: this.unitPriceWithTaxChangeSinceAdded,
      updatedAt: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return createdAt.isUnchanged &&
        customFields.isUnchanged &&
        discountedLinePrice.isUnchanged &&
        discountedLinePriceWithTax.isUnchanged &&
        discountedUnitPrice.isUnchanged &&
        discountedUnitPriceWithTax.isUnchanged &&
        discounts.isUnchanged &&
        featuredAsset.isUnchanged &&
        fulfillmentLines.isUnchanged &&
        id.isUnchanged &&
        linePrice.isUnchanged &&
        linePriceWithTax.isUnchanged &&
        lineTax.isUnchanged &&
        order.isUnchanged &&
        orderPlacedQuantity.isUnchanged &&
        productVariant.isUnchanged &&
        proratedLinePrice.isUnchanged &&
        proratedLinePriceWithTax.isUnchanged &&
        proratedUnitPrice.isUnchanged &&
        proratedUnitPriceWithTax.isUnchanged &&
        quantity.isUnchanged &&
        taxLines.isUnchanged &&
        taxRate.isUnchanged &&
        unitPrice.isUnchanged &&
        unitPriceChangeSinceAdded.isUnchanged &&
        unitPriceWithTax.isUnchanged &&
        unitPriceWithTaxChangeSinceAdded.isUnchanged &&
        updatedAt.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.createdAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? OrderLine.createdAtPointer
            : '${OrderLine.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.customFields.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? OrderLine.customFieldsPointer
            : '${OrderLine.customFieldsPointer}$pointer',
      );
    }
    for (final pointer in this.discountedLinePrice.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? OrderLine.discountedLinePricePointer
            : '${OrderLine.discountedLinePricePointer}$pointer',
      );
    }
    for (final pointer in this.discountedLinePriceWithTax.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? OrderLine.discountedLinePriceWithTaxPointer
            : '${OrderLine.discountedLinePriceWithTaxPointer}$pointer',
      );
    }
    for (final pointer in this.discountedUnitPrice.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? OrderLine.discountedUnitPricePointer
            : '${OrderLine.discountedUnitPricePointer}$pointer',
      );
    }
    for (final pointer in this.discountedUnitPriceWithTax.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? OrderLine.discountedUnitPriceWithTaxPointer
            : '${OrderLine.discountedUnitPriceWithTaxPointer}$pointer',
      );
    }
    for (final pointer in this.discounts.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? OrderLine.discountsPointer
            : '${OrderLine.discountsPointer}$pointer',
      );
    }
    for (final pointer in this.featuredAsset.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? OrderLine.featuredAssetPointer
            : '${OrderLine.featuredAssetPointer}$pointer',
      );
    }
    for (final pointer in this.fulfillmentLines.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? OrderLine.fulfillmentLinesPointer
            : '${OrderLine.fulfillmentLinesPointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? OrderLine.idPointer
            : '${OrderLine.idPointer}$pointer',
      );
    }
    for (final pointer in this.linePrice.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? OrderLine.linePricePointer
            : '${OrderLine.linePricePointer}$pointer',
      );
    }
    for (final pointer in this.linePriceWithTax.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? OrderLine.linePriceWithTaxPointer
            : '${OrderLine.linePriceWithTaxPointer}$pointer',
      );
    }
    for (final pointer in this.lineTax.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? OrderLine.lineTaxPointer
            : '${OrderLine.lineTaxPointer}$pointer',
      );
    }
    for (final pointer in this.order.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? OrderLine.orderPointer
            : '${OrderLine.orderPointer}$pointer',
      );
    }
    for (final pointer in this.orderPlacedQuantity.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? OrderLine.orderPlacedQuantityPointer
            : '${OrderLine.orderPlacedQuantityPointer}$pointer',
      );
    }
    for (final pointer in this.productVariant.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? OrderLine.productVariantPointer
            : '${OrderLine.productVariantPointer}$pointer',
      );
    }
    for (final pointer in this.proratedLinePrice.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? OrderLine.proratedLinePricePointer
            : '${OrderLine.proratedLinePricePointer}$pointer',
      );
    }
    for (final pointer in this.proratedLinePriceWithTax.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? OrderLine.proratedLinePriceWithTaxPointer
            : '${OrderLine.proratedLinePriceWithTaxPointer}$pointer',
      );
    }
    for (final pointer in this.proratedUnitPrice.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? OrderLine.proratedUnitPricePointer
            : '${OrderLine.proratedUnitPricePointer}$pointer',
      );
    }
    for (final pointer in this.proratedUnitPriceWithTax.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? OrderLine.proratedUnitPriceWithTaxPointer
            : '${OrderLine.proratedUnitPriceWithTaxPointer}$pointer',
      );
    }
    for (final pointer in this.quantity.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? OrderLine.quantityPointer
            : '${OrderLine.quantityPointer}$pointer',
      );
    }
    for (final pointer in this.taxLines.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? OrderLine.taxLinesPointer
            : '${OrderLine.taxLinesPointer}$pointer',
      );
    }
    for (final pointer in this.taxRate.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? OrderLine.taxRatePointer
            : '${OrderLine.taxRatePointer}$pointer',
      );
    }
    for (final pointer in this.unitPrice.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? OrderLine.unitPricePointer
            : '${OrderLine.unitPricePointer}$pointer',
      );
    }
    for (final pointer in this.unitPriceChangeSinceAdded.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? OrderLine.unitPriceChangeSinceAddedPointer
            : '${OrderLine.unitPriceChangeSinceAddedPointer}$pointer',
      );
    }
    for (final pointer in this.unitPriceWithTax.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? OrderLine.unitPriceWithTaxPointer
            : '${OrderLine.unitPriceWithTaxPointer}$pointer',
      );
    }
    for (final pointer in this.unitPriceWithTaxChangeSinceAdded.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? OrderLine.unitPriceWithTaxChangeSinceAddedPointer
            : '${OrderLine.unitPriceWithTaxChangeSinceAddedPointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? OrderLine.updatedAtPointer
            : '${OrderLine.updatedAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  OrderLine apply(covariant OrderLine target) {
    if (isEmpty) return target;
    return target.copyWith(
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
      customFields: this.customFields.isUnchanged
          ? target.customFields
          : this.customFields.valueOrNull,
      discountedLinePrice: this.discountedLinePrice.isUnchanged
          ? target.discountedLinePrice
          : this.discountedLinePrice.valueOrNull,
      discountedLinePriceWithTax: this.discountedLinePriceWithTax.isUnchanged
          ? target.discountedLinePriceWithTax
          : this.discountedLinePriceWithTax.valueOrNull,
      discountedUnitPrice: this.discountedUnitPrice.isUnchanged
          ? target.discountedUnitPrice
          : this.discountedUnitPrice.valueOrNull,
      discountedUnitPriceWithTax: this.discountedUnitPriceWithTax.isUnchanged
          ? target.discountedUnitPriceWithTax
          : this.discountedUnitPriceWithTax.valueOrNull,
      discounts: this.discounts.isUnchanged
          ? target.discounts
          : this.discounts.valueOrNull,
      featuredAsset: this.featuredAsset.isUnchanged
          ? target.featuredAsset
          : this.featuredAsset.valueOrNull,
      fulfillmentLines: this.fulfillmentLines.isUnchanged
          ? target.fulfillmentLines
          : this.fulfillmentLines.valueOrNull,
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      linePrice: this.linePrice.isUnchanged
          ? target.linePrice
          : this.linePrice.valueOrNull,
      linePriceWithTax: this.linePriceWithTax.isUnchanged
          ? target.linePriceWithTax
          : this.linePriceWithTax.valueOrNull,
      lineTax: this.lineTax.isUnchanged
          ? target.lineTax
          : this.lineTax.valueOrNull,
      order: this.order.isUnchanged ? target.order : this.order.valueOrNull,
      orderPlacedQuantity: this.orderPlacedQuantity.isUnchanged
          ? target.orderPlacedQuantity
          : this.orderPlacedQuantity.valueOrNull,
      productVariant: this.productVariant.isUnchanged
          ? target.productVariant
          : this.productVariant.valueOrNull,
      proratedLinePrice: this.proratedLinePrice.isUnchanged
          ? target.proratedLinePrice
          : this.proratedLinePrice.valueOrNull,
      proratedLinePriceWithTax: this.proratedLinePriceWithTax.isUnchanged
          ? target.proratedLinePriceWithTax
          : this.proratedLinePriceWithTax.valueOrNull,
      proratedUnitPrice: this.proratedUnitPrice.isUnchanged
          ? target.proratedUnitPrice
          : this.proratedUnitPrice.valueOrNull,
      proratedUnitPriceWithTax: this.proratedUnitPriceWithTax.isUnchanged
          ? target.proratedUnitPriceWithTax
          : this.proratedUnitPriceWithTax.valueOrNull,
      quantity: this.quantity.isUnchanged
          ? target.quantity
          : this.quantity.valueOrNull,
      taxLines: this.taxLines.isUnchanged
          ? target.taxLines
          : this.taxLines.valueOrNull,
      taxRate: this.taxRate.isUnchanged
          ? target.taxRate
          : this.taxRate.valueOrNull,
      unitPrice: this.unitPrice.isUnchanged
          ? target.unitPrice
          : this.unitPrice.valueOrNull,
      unitPriceChangeSinceAdded: this.unitPriceChangeSinceAdded.isUnchanged
          ? target.unitPriceChangeSinceAdded
          : this.unitPriceChangeSinceAdded.valueOrNull,
      unitPriceWithTax: this.unitPriceWithTax.isUnchanged
          ? target.unitPriceWithTax
          : this.unitPriceWithTax.valueOrNull,
      unitPriceWithTaxChangeSinceAdded:
          this.unitPriceWithTaxChangeSinceAdded.isUnchanged
          ? target.unitPriceWithTaxChangeSinceAdded
          : this.unitPriceWithTaxChangeSinceAdded.valueOrNull,
      updatedAt: this.updatedAt.isUnchanged
          ? target.updatedAt
          : this.updatedAt.valueOrNull,
    );
  }

  @override
  OrderLinePatch compose(ZorphyPatch<OrderLine> next) {
    if (next.isEmpty) return this;
    if (next is! OrderLinePatch) {
      throw ArgumentError.value(
        next,
        'next',
        'OrderLinePatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return OrderLinePatch(
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      customFields: next.customFields.isUnchanged
          ? this.customFields
          : next.customFields,
      discountedLinePrice: next.discountedLinePrice.isUnchanged
          ? this.discountedLinePrice
          : next.discountedLinePrice,
      discountedLinePriceWithTax: next.discountedLinePriceWithTax.isUnchanged
          ? this.discountedLinePriceWithTax
          : next.discountedLinePriceWithTax,
      discountedUnitPrice: next.discountedUnitPrice.isUnchanged
          ? this.discountedUnitPrice
          : next.discountedUnitPrice,
      discountedUnitPriceWithTax: next.discountedUnitPriceWithTax.isUnchanged
          ? this.discountedUnitPriceWithTax
          : next.discountedUnitPriceWithTax,
      discounts: next.discounts.isUnchanged ? this.discounts : next.discounts,
      featuredAsset: next.featuredAsset.isUnchanged
          ? this.featuredAsset
          : next.featuredAsset,
      fulfillmentLines: next.fulfillmentLines.isUnchanged
          ? this.fulfillmentLines
          : next.fulfillmentLines,
      id: next.id.isUnchanged ? this.id : next.id,
      linePrice: next.linePrice.isUnchanged ? this.linePrice : next.linePrice,
      linePriceWithTax: next.linePriceWithTax.isUnchanged
          ? this.linePriceWithTax
          : next.linePriceWithTax,
      lineTax: next.lineTax.isUnchanged ? this.lineTax : next.lineTax,
      order: next.order.isUnchanged ? this.order : next.order,
      orderPlacedQuantity: next.orderPlacedQuantity.isUnchanged
          ? this.orderPlacedQuantity
          : next.orderPlacedQuantity,
      productVariant: next.productVariant.isUnchanged
          ? this.productVariant
          : next.productVariant,
      proratedLinePrice: next.proratedLinePrice.isUnchanged
          ? this.proratedLinePrice
          : next.proratedLinePrice,
      proratedLinePriceWithTax: next.proratedLinePriceWithTax.isUnchanged
          ? this.proratedLinePriceWithTax
          : next.proratedLinePriceWithTax,
      proratedUnitPrice: next.proratedUnitPrice.isUnchanged
          ? this.proratedUnitPrice
          : next.proratedUnitPrice,
      proratedUnitPriceWithTax: next.proratedUnitPriceWithTax.isUnchanged
          ? this.proratedUnitPriceWithTax
          : next.proratedUnitPriceWithTax,
      quantity: next.quantity.isUnchanged ? this.quantity : next.quantity,
      taxLines: next.taxLines.isUnchanged ? this.taxLines : next.taxLines,
      taxRate: next.taxRate.isUnchanged ? this.taxRate : next.taxRate,
      unitPrice: next.unitPrice.isUnchanged ? this.unitPrice : next.unitPrice,
      unitPriceChangeSinceAdded: next.unitPriceChangeSinceAdded.isUnchanged
          ? this.unitPriceChangeSinceAdded
          : next.unitPriceChangeSinceAdded,
      unitPriceWithTax: next.unitPriceWithTax.isUnchanged
          ? this.unitPriceWithTax
          : next.unitPriceWithTax,
      unitPriceWithTaxChangeSinceAdded:
          next.unitPriceWithTaxChangeSinceAdded.isUnchanged
          ? this.unitPriceWithTaxChangeSinceAdded
          : next.unitPriceWithTaxChangeSinceAdded,
      updatedAt: next.updatedAt.isUnchanged ? this.updatedAt : next.updatedAt,
    );
  }

  @override
  OrderLinePatch invert(OrderLine before) {
    return OrderLinePatch(
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
      customFields: this.customFields.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.customFields),
      discountedLinePrice: this.discountedLinePrice.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.discountedLinePrice),
      discountedLinePriceWithTax: this.discountedLinePriceWithTax.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.discountedLinePriceWithTax),
      discountedUnitPrice: this.discountedUnitPrice.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.discountedUnitPrice),
      discountedUnitPriceWithTax: this.discountedUnitPriceWithTax.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.discountedUnitPriceWithTax),
      discounts: this.discounts.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.discounts),
      featuredAsset: this.featuredAsset.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.featuredAsset),
      fulfillmentLines: this.fulfillmentLines.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.fulfillmentLines),
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      linePrice: this.linePrice.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.linePrice),
      linePriceWithTax: this.linePriceWithTax.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.linePriceWithTax),
      lineTax: this.lineTax.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.lineTax),
      order: this.order.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.order),
      orderPlacedQuantity: this.orderPlacedQuantity.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.orderPlacedQuantity),
      productVariant: this.productVariant.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.productVariant),
      proratedLinePrice: this.proratedLinePrice.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.proratedLinePrice),
      proratedLinePriceWithTax: this.proratedLinePriceWithTax.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.proratedLinePriceWithTax),
      proratedUnitPrice: this.proratedUnitPrice.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.proratedUnitPrice),
      proratedUnitPriceWithTax: this.proratedUnitPriceWithTax.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.proratedUnitPriceWithTax),
      quantity: this.quantity.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.quantity),
      taxLines: this.taxLines.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.taxLines),
      taxRate: this.taxRate.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.taxRate),
      unitPrice: this.unitPrice.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.unitPrice),
      unitPriceChangeSinceAdded: this.unitPriceChangeSinceAdded.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.unitPriceChangeSinceAdded),
      unitPriceWithTax: this.unitPriceWithTax.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.unitPriceWithTax),
      unitPriceWithTaxChangeSinceAdded:
          this.unitPriceWithTaxChangeSinceAdded.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.unitPriceWithTaxChangeSinceAdded),
      updatedAt: this.updatedAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.updatedAt),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.createdAt.isSet)
      wire['createdAt'] = this.createdAt.valueOrNull?.toIso8601String();
    if (this.customFields.isSet)
      wire['customFields'] = this.customFields.valueOrNull;
    if (this.discountedLinePrice.isSet)
      wire['discountedLinePrice'] = this.discountedLinePrice.valueOrNull
          ?.toWire();
    if (this.discountedLinePriceWithTax.isSet)
      wire['discountedLinePriceWithTax'] = this
          .discountedLinePriceWithTax
          .valueOrNull
          ?.toWire();
    if (this.discountedUnitPrice.isSet)
      wire['discountedUnitPrice'] = this.discountedUnitPrice.valueOrNull
          ?.toWire();
    if (this.discountedUnitPriceWithTax.isSet)
      wire['discountedUnitPriceWithTax'] = this
          .discountedUnitPriceWithTax
          .valueOrNull
          ?.toWire();
    if (this.discounts.isSet)
      wire['discounts'] = this.discounts.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.featuredAsset.isSet)
      wire['featuredAsset'] = this.featuredAsset.valueOrNull?.toWire();
    if (this.fulfillmentLines.isSet)
      wire['fulfillmentLines'] = this.fulfillmentLines.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.linePrice.isSet)
      wire['linePrice'] = this.linePrice.valueOrNull?.toWire();
    if (this.linePriceWithTax.isSet)
      wire['linePriceWithTax'] = this.linePriceWithTax.valueOrNull?.toWire();
    if (this.lineTax.isSet)
      wire['lineTax'] = this.lineTax.valueOrNull?.toWire();
    if (this.order.isSet) wire['order'] = this.order.valueOrNull?.toWire();
    if (this.orderPlacedQuantity.isSet)
      wire['orderPlacedQuantity'] = this.orderPlacedQuantity.valueOrNull;
    if (this.productVariant.isSet)
      wire['productVariant'] = this.productVariant.valueOrNull?.toWire();
    if (this.proratedLinePrice.isSet)
      wire['proratedLinePrice'] = this.proratedLinePrice.valueOrNull?.toWire();
    if (this.proratedLinePriceWithTax.isSet)
      wire['proratedLinePriceWithTax'] = this
          .proratedLinePriceWithTax
          .valueOrNull
          ?.toWire();
    if (this.proratedUnitPrice.isSet)
      wire['proratedUnitPrice'] = this.proratedUnitPrice.valueOrNull?.toWire();
    if (this.proratedUnitPriceWithTax.isSet)
      wire['proratedUnitPriceWithTax'] = this
          .proratedUnitPriceWithTax
          .valueOrNull
          ?.toWire();
    if (this.quantity.isSet) wire['quantity'] = this.quantity.valueOrNull;
    if (this.taxLines.isSet)
      wire['taxLines'] = this.taxLines.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.taxRate.isSet) wire['taxRate'] = this.taxRate.valueOrNull;
    if (this.unitPrice.isSet)
      wire['unitPrice'] = this.unitPrice.valueOrNull?.toWire();
    if (this.unitPriceChangeSinceAdded.isSet)
      wire['unitPriceChangeSinceAdded'] = this
          .unitPriceChangeSinceAdded
          .valueOrNull
          ?.toWire();
    if (this.unitPriceWithTax.isSet)
      wire['unitPriceWithTax'] = this.unitPriceWithTax.valueOrNull?.toWire();
    if (this.unitPriceWithTaxChangeSinceAdded.isSet)
      wire['unitPriceWithTaxChangeSinceAdded'] = this
          .unitPriceWithTaxChangeSinceAdded
          .valueOrNull
          ?.toWire();
    if (this.updatedAt.isSet)
      wire['updatedAt'] = this.updatedAt.valueOrNull?.toIso8601String();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'OrderLine',
      'patchKind': 'OrderLine',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static OrderLinePatch diff(OrderLine previous, OrderLine next) {
    if (identical(previous, next)) return OrderLinePatch();
    final patch_createdAt = previous.createdAt != next.createdAt
        ? PatchValue<DateTime>.set(next.createdAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_customFields = previous.customFields != next.customFields
        ? PatchValue<Object?>.set(next.customFields)
        : const PatchValue<Object?>.unchanged();
    final patch_discountedLinePrice =
        previous.discountedLinePrice != next.discountedLinePrice
        ? PatchValue<ZfaMoney>.set(next.discountedLinePrice)
        : const PatchValue<ZfaMoney>.unchanged();
    final patch_discountedLinePriceWithTax =
        previous.discountedLinePriceWithTax != next.discountedLinePriceWithTax
        ? PatchValue<ZfaMoney>.set(next.discountedLinePriceWithTax)
        : const PatchValue<ZfaMoney>.unchanged();
    final patch_discountedUnitPrice =
        previous.discountedUnitPrice != next.discountedUnitPrice
        ? PatchValue<ZfaMoney>.set(next.discountedUnitPrice)
        : const PatchValue<ZfaMoney>.unchanged();
    final patch_discountedUnitPriceWithTax =
        previous.discountedUnitPriceWithTax != next.discountedUnitPriceWithTax
        ? PatchValue<ZfaMoney>.set(next.discountedUnitPriceWithTax)
        : const PatchValue<ZfaMoney>.unchanged();
    final patch_discounts =
        !zorphyCollectionEquals(previous.discounts, next.discounts)
        ? PatchValue<List<Discount>>.set(next.discounts)
        : const PatchValue<List<Discount>>.unchanged();
    final patch_featuredAsset = previous.featuredAsset != next.featuredAsset
        ? PatchValue<Asset?>.set(next.featuredAsset)
        : const PatchValue<Asset?>.unchanged();
    final patch_fulfillmentLines =
        !zorphyCollectionEquals(
          previous.fulfillmentLines,
          next.fulfillmentLines,
        )
        ? PatchValue<List<FulfillmentLine>?>.set(next.fulfillmentLines)
        : const PatchValue<List<FulfillmentLine>?>.unchanged();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_linePrice = previous.linePrice != next.linePrice
        ? PatchValue<ZfaMoney>.set(next.linePrice)
        : const PatchValue<ZfaMoney>.unchanged();
    final patch_linePriceWithTax =
        previous.linePriceWithTax != next.linePriceWithTax
        ? PatchValue<ZfaMoney>.set(next.linePriceWithTax)
        : const PatchValue<ZfaMoney>.unchanged();
    final patch_lineTax = previous.lineTax != next.lineTax
        ? PatchValue<ZfaMoney>.set(next.lineTax)
        : const PatchValue<ZfaMoney>.unchanged();
    final patch_order = previous.order != next.order
        ? PatchValue<Order>.set(next.order)
        : const PatchValue<Order>.unchanged();
    final patch_orderPlacedQuantity =
        previous.orderPlacedQuantity != next.orderPlacedQuantity
        ? PatchValue<int>.set(next.orderPlacedQuantity)
        : const PatchValue<int>.unchanged();
    final patch_productVariant = previous.productVariant != next.productVariant
        ? PatchValue<ProductVariant>.set(next.productVariant)
        : const PatchValue<ProductVariant>.unchanged();
    final patch_proratedLinePrice =
        previous.proratedLinePrice != next.proratedLinePrice
        ? PatchValue<ZfaMoney>.set(next.proratedLinePrice)
        : const PatchValue<ZfaMoney>.unchanged();
    final patch_proratedLinePriceWithTax =
        previous.proratedLinePriceWithTax != next.proratedLinePriceWithTax
        ? PatchValue<ZfaMoney>.set(next.proratedLinePriceWithTax)
        : const PatchValue<ZfaMoney>.unchanged();
    final patch_proratedUnitPrice =
        previous.proratedUnitPrice != next.proratedUnitPrice
        ? PatchValue<ZfaMoney>.set(next.proratedUnitPrice)
        : const PatchValue<ZfaMoney>.unchanged();
    final patch_proratedUnitPriceWithTax =
        previous.proratedUnitPriceWithTax != next.proratedUnitPriceWithTax
        ? PatchValue<ZfaMoney>.set(next.proratedUnitPriceWithTax)
        : const PatchValue<ZfaMoney>.unchanged();
    final patch_quantity = previous.quantity != next.quantity
        ? PatchValue<int>.set(next.quantity)
        : const PatchValue<int>.unchanged();
    final patch_taxLines =
        !zorphyCollectionEquals(previous.taxLines, next.taxLines)
        ? PatchValue<List<TaxLine>>.set(next.taxLines)
        : const PatchValue<List<TaxLine>>.unchanged();
    final patch_taxRate = previous.taxRate != next.taxRate
        ? PatchValue<double>.set(next.taxRate)
        : const PatchValue<double>.unchanged();
    final patch_unitPrice = previous.unitPrice != next.unitPrice
        ? PatchValue<ZfaMoney>.set(next.unitPrice)
        : const PatchValue<ZfaMoney>.unchanged();
    final patch_unitPriceChangeSinceAdded =
        previous.unitPriceChangeSinceAdded != next.unitPriceChangeSinceAdded
        ? PatchValue<ZfaMoney>.set(next.unitPriceChangeSinceAdded)
        : const PatchValue<ZfaMoney>.unchanged();
    final patch_unitPriceWithTax =
        previous.unitPriceWithTax != next.unitPriceWithTax
        ? PatchValue<ZfaMoney>.set(next.unitPriceWithTax)
        : const PatchValue<ZfaMoney>.unchanged();
    final patch_unitPriceWithTaxChangeSinceAdded =
        previous.unitPriceWithTaxChangeSinceAdded !=
            next.unitPriceWithTaxChangeSinceAdded
        ? PatchValue<ZfaMoney>.set(next.unitPriceWithTaxChangeSinceAdded)
        : const PatchValue<ZfaMoney>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    return OrderLinePatch(
      createdAt: patch_createdAt,
      customFields: patch_customFields,
      discountedLinePrice: patch_discountedLinePrice,
      discountedLinePriceWithTax: patch_discountedLinePriceWithTax,
      discountedUnitPrice: patch_discountedUnitPrice,
      discountedUnitPriceWithTax: patch_discountedUnitPriceWithTax,
      discounts: patch_discounts,
      featuredAsset: patch_featuredAsset,
      fulfillmentLines: patch_fulfillmentLines,
      id: patch_id,
      linePrice: patch_linePrice,
      linePriceWithTax: patch_linePriceWithTax,
      lineTax: patch_lineTax,
      order: patch_order,
      orderPlacedQuantity: patch_orderPlacedQuantity,
      productVariant: patch_productVariant,
      proratedLinePrice: patch_proratedLinePrice,
      proratedLinePriceWithTax: patch_proratedLinePriceWithTax,
      proratedUnitPrice: patch_proratedUnitPrice,
      proratedUnitPriceWithTax: patch_proratedUnitPriceWithTax,
      quantity: patch_quantity,
      taxLines: patch_taxLines,
      taxRate: patch_taxRate,
      unitPrice: patch_unitPrice,
      unitPriceChangeSinceAdded: patch_unitPriceChangeSinceAdded,
      unitPriceWithTax: patch_unitPriceWithTax,
      unitPriceWithTaxChangeSinceAdded: patch_unitPriceWithTaxChangeSinceAdded,
      updatedAt: patch_updatedAt,
    );
  }

  static ZorphyBoundaryResult<OrderLinePatch> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<DateTime>? createdAtValue;
    if (ops != null && ops.containsKey('createdAt')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['createdAt'],
        '$prefix/createdAt',
        violations,
      );
      createdAtValue = (() {
        final createdAtDecoded = ZorphyPatchWire.asDateTime(
          rawValue,
          '$prefix/createdAt',
          violations,
        );
        return createdAtDecoded == null
            ? null
            : PatchValue<DateTime>.set(createdAtDecoded);
      })();
    }
    PatchValue<Object?>? customFieldsValue;
    if (ops != null && ops.containsKey('customFields')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['customFields'],
        '$prefix/customFields',
        violations,
      );
      customFieldsValue = (() {
        if (rawValue == null) return PatchValue<Object?>.set(null);
        final customFieldsDecoded = ZorphyPatchWire.as<Object>(
          rawValue,
          '$prefix/customFields',
          violations,
        );
        return customFieldsDecoded == null
            ? null
            : PatchValue<Object?>.set(customFieldsDecoded);
      })();
    }
    PatchValue<ZfaMoney>? discountedLinePriceValue;
    if (ops != null && ops.containsKey('discountedLinePrice')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['discountedLinePrice'],
        '$prefix/discountedLinePrice',
        violations,
      );
      discountedLinePriceValue = (() {
        final discountedLinePriceDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/discountedLinePrice',
            violations,
          );
          return map == null
              ? null
              : ZfaMoney.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<ZfaMoney?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(
                      error.violations,
                      '$prefix/discountedLinePrice',
                    ),
                  );
                  return null;
                });
        })();
        return discountedLinePriceDecoded == null
            ? null
            : PatchValue<ZfaMoney>.set(discountedLinePriceDecoded);
      })();
    }
    PatchValue<ZfaMoney>? discountedLinePriceWithTaxValue;
    if (ops != null && ops.containsKey('discountedLinePriceWithTax')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['discountedLinePriceWithTax'],
        '$prefix/discountedLinePriceWithTax',
        violations,
      );
      discountedLinePriceWithTaxValue = (() {
        final discountedLinePriceWithTaxDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/discountedLinePriceWithTax',
            violations,
          );
          return map == null
              ? null
              : ZfaMoney.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<ZfaMoney?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(
                      error.violations,
                      '$prefix/discountedLinePriceWithTax',
                    ),
                  );
                  return null;
                });
        })();
        return discountedLinePriceWithTaxDecoded == null
            ? null
            : PatchValue<ZfaMoney>.set(discountedLinePriceWithTaxDecoded);
      })();
    }
    PatchValue<ZfaMoney>? discountedUnitPriceValue;
    if (ops != null && ops.containsKey('discountedUnitPrice')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['discountedUnitPrice'],
        '$prefix/discountedUnitPrice',
        violations,
      );
      discountedUnitPriceValue = (() {
        final discountedUnitPriceDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/discountedUnitPrice',
            violations,
          );
          return map == null
              ? null
              : ZfaMoney.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<ZfaMoney?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(
                      error.violations,
                      '$prefix/discountedUnitPrice',
                    ),
                  );
                  return null;
                });
        })();
        return discountedUnitPriceDecoded == null
            ? null
            : PatchValue<ZfaMoney>.set(discountedUnitPriceDecoded);
      })();
    }
    PatchValue<ZfaMoney>? discountedUnitPriceWithTaxValue;
    if (ops != null && ops.containsKey('discountedUnitPriceWithTax')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['discountedUnitPriceWithTax'],
        '$prefix/discountedUnitPriceWithTax',
        violations,
      );
      discountedUnitPriceWithTaxValue = (() {
        final discountedUnitPriceWithTaxDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/discountedUnitPriceWithTax',
            violations,
          );
          return map == null
              ? null
              : ZfaMoney.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<ZfaMoney?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(
                      error.violations,
                      '$prefix/discountedUnitPriceWithTax',
                    ),
                  );
                  return null;
                });
        })();
        return discountedUnitPriceWithTaxDecoded == null
            ? null
            : PatchValue<ZfaMoney>.set(discountedUnitPriceWithTaxDecoded);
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
    PatchValue<Asset?>? featuredAssetValue;
    if (ops != null && ops.containsKey('featuredAsset')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['featuredAsset'],
        '$prefix/featuredAsset',
        violations,
      );
      featuredAssetValue = (() {
        if (rawValue == null) return PatchValue<Asset?>.set(null);
        final featuredAssetDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/featuredAsset',
            violations,
          );
          return map == null
              ? null
              : Asset.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<Asset?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(
                      error.violations,
                      '$prefix/featuredAsset',
                    ),
                  );
                  return null;
                });
        })();
        return featuredAssetDecoded == null
            ? null
            : PatchValue<Asset?>.set(featuredAssetDecoded);
      })();
    }
    PatchValue<List<FulfillmentLine>?>? fulfillmentLinesValue;
    if (ops != null && ops.containsKey('fulfillmentLines')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['fulfillmentLines'],
        '$prefix/fulfillmentLines',
        violations,
      );
      fulfillmentLinesValue = (() {
        if (rawValue == null)
          return PatchValue<List<FulfillmentLine>?>.set(null);
        final fulfillmentLinesDecoded =
            ZorphyPatchWire.listValue<FulfillmentLine>(
              rawValue,
              '$prefix/fulfillmentLines',
              violations,
              (element, elementPath, violations) => (() {
                final map = ZorphyPatchWire.asObject(
                  element,
                  elementPath,
                  violations,
                );
                return map == null
                    ? null
                    : FulfillmentLine.fromWire(
                        map,
                        mode: mode,
                        maxDepth: maxDepth,
                        depth: (depth) + 1,
                      ).fold<FulfillmentLine?>((decoded) => decoded, (error) {
                        violations.addAll(
                          ZorphyPatchWire.prefix(error.violations, elementPath),
                        );
                        return null;
                      });
              })(),
            );
        return fulfillmentLinesDecoded == null
            ? null
            : PatchValue<List<FulfillmentLine>?>.set(fulfillmentLinesDecoded);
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
    PatchValue<ZfaMoney>? linePriceValue;
    if (ops != null && ops.containsKey('linePrice')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['linePrice'],
        '$prefix/linePrice',
        violations,
      );
      linePriceValue = (() {
        final linePriceDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/linePrice',
            violations,
          );
          return map == null
              ? null
              : ZfaMoney.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<ZfaMoney?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(
                      error.violations,
                      '$prefix/linePrice',
                    ),
                  );
                  return null;
                });
        })();
        return linePriceDecoded == null
            ? null
            : PatchValue<ZfaMoney>.set(linePriceDecoded);
      })();
    }
    PatchValue<ZfaMoney>? linePriceWithTaxValue;
    if (ops != null && ops.containsKey('linePriceWithTax')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['linePriceWithTax'],
        '$prefix/linePriceWithTax',
        violations,
      );
      linePriceWithTaxValue = (() {
        final linePriceWithTaxDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/linePriceWithTax',
            violations,
          );
          return map == null
              ? null
              : ZfaMoney.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<ZfaMoney?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(
                      error.violations,
                      '$prefix/linePriceWithTax',
                    ),
                  );
                  return null;
                });
        })();
        return linePriceWithTaxDecoded == null
            ? null
            : PatchValue<ZfaMoney>.set(linePriceWithTaxDecoded);
      })();
    }
    PatchValue<ZfaMoney>? lineTaxValue;
    if (ops != null && ops.containsKey('lineTax')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['lineTax'],
        '$prefix/lineTax',
        violations,
      );
      lineTaxValue = (() {
        final lineTaxDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/lineTax',
            violations,
          );
          return map == null
              ? null
              : ZfaMoney.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<ZfaMoney?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(error.violations, '$prefix/lineTax'),
                  );
                  return null;
                });
        })();
        return lineTaxDecoded == null
            ? null
            : PatchValue<ZfaMoney>.set(lineTaxDecoded);
      })();
    }
    PatchValue<Order>? orderValue;
    if (ops != null && ops.containsKey('order')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['order'],
        '$prefix/order',
        violations,
      );
      orderValue = (() {
        final orderDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/order',
            violations,
          );
          return map == null
              ? null
              : Order.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<Order?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(error.violations, '$prefix/order'),
                  );
                  return null;
                });
        })();
        return orderDecoded == null
            ? null
            : PatchValue<Order>.set(orderDecoded);
      })();
    }
    PatchValue<int>? orderPlacedQuantityValue;
    if (ops != null && ops.containsKey('orderPlacedQuantity')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['orderPlacedQuantity'],
        '$prefix/orderPlacedQuantity',
        violations,
      );
      orderPlacedQuantityValue = (() {
        final orderPlacedQuantityDecoded = ZorphyPatchWire.as<int>(
          rawValue,
          '$prefix/orderPlacedQuantity',
          violations,
        );
        return orderPlacedQuantityDecoded == null
            ? null
            : PatchValue<int>.set(orderPlacedQuantityDecoded);
      })();
    }
    PatchValue<ProductVariant>? productVariantValue;
    if (ops != null && ops.containsKey('productVariant')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['productVariant'],
        '$prefix/productVariant',
        violations,
      );
      productVariantValue = (() {
        final productVariantDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/productVariant',
            violations,
          );
          return map == null
              ? null
              : ProductVariant.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<ProductVariant?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(
                      error.violations,
                      '$prefix/productVariant',
                    ),
                  );
                  return null;
                });
        })();
        return productVariantDecoded == null
            ? null
            : PatchValue<ProductVariant>.set(productVariantDecoded);
      })();
    }
    PatchValue<ZfaMoney>? proratedLinePriceValue;
    if (ops != null && ops.containsKey('proratedLinePrice')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['proratedLinePrice'],
        '$prefix/proratedLinePrice',
        violations,
      );
      proratedLinePriceValue = (() {
        final proratedLinePriceDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/proratedLinePrice',
            violations,
          );
          return map == null
              ? null
              : ZfaMoney.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<ZfaMoney?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(
                      error.violations,
                      '$prefix/proratedLinePrice',
                    ),
                  );
                  return null;
                });
        })();
        return proratedLinePriceDecoded == null
            ? null
            : PatchValue<ZfaMoney>.set(proratedLinePriceDecoded);
      })();
    }
    PatchValue<ZfaMoney>? proratedLinePriceWithTaxValue;
    if (ops != null && ops.containsKey('proratedLinePriceWithTax')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['proratedLinePriceWithTax'],
        '$prefix/proratedLinePriceWithTax',
        violations,
      );
      proratedLinePriceWithTaxValue = (() {
        final proratedLinePriceWithTaxDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/proratedLinePriceWithTax',
            violations,
          );
          return map == null
              ? null
              : ZfaMoney.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<ZfaMoney?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(
                      error.violations,
                      '$prefix/proratedLinePriceWithTax',
                    ),
                  );
                  return null;
                });
        })();
        return proratedLinePriceWithTaxDecoded == null
            ? null
            : PatchValue<ZfaMoney>.set(proratedLinePriceWithTaxDecoded);
      })();
    }
    PatchValue<ZfaMoney>? proratedUnitPriceValue;
    if (ops != null && ops.containsKey('proratedUnitPrice')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['proratedUnitPrice'],
        '$prefix/proratedUnitPrice',
        violations,
      );
      proratedUnitPriceValue = (() {
        final proratedUnitPriceDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/proratedUnitPrice',
            violations,
          );
          return map == null
              ? null
              : ZfaMoney.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<ZfaMoney?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(
                      error.violations,
                      '$prefix/proratedUnitPrice',
                    ),
                  );
                  return null;
                });
        })();
        return proratedUnitPriceDecoded == null
            ? null
            : PatchValue<ZfaMoney>.set(proratedUnitPriceDecoded);
      })();
    }
    PatchValue<ZfaMoney>? proratedUnitPriceWithTaxValue;
    if (ops != null && ops.containsKey('proratedUnitPriceWithTax')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['proratedUnitPriceWithTax'],
        '$prefix/proratedUnitPriceWithTax',
        violations,
      );
      proratedUnitPriceWithTaxValue = (() {
        final proratedUnitPriceWithTaxDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/proratedUnitPriceWithTax',
            violations,
          );
          return map == null
              ? null
              : ZfaMoney.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<ZfaMoney?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(
                      error.violations,
                      '$prefix/proratedUnitPriceWithTax',
                    ),
                  );
                  return null;
                });
        })();
        return proratedUnitPriceWithTaxDecoded == null
            ? null
            : PatchValue<ZfaMoney>.set(proratedUnitPriceWithTaxDecoded);
      })();
    }
    PatchValue<int>? quantityValue;
    if (ops != null && ops.containsKey('quantity')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['quantity'],
        '$prefix/quantity',
        violations,
      );
      quantityValue = (() {
        final quantityDecoded = ZorphyPatchWire.as<int>(
          rawValue,
          '$prefix/quantity',
          violations,
        );
        return quantityDecoded == null
            ? null
            : PatchValue<int>.set(quantityDecoded);
      })();
    }
    PatchValue<List<TaxLine>>? taxLinesValue;
    if (ops != null && ops.containsKey('taxLines')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['taxLines'],
        '$prefix/taxLines',
        violations,
      );
      taxLinesValue = (() {
        final taxLinesDecoded = ZorphyPatchWire.listValue<TaxLine>(
          rawValue,
          '$prefix/taxLines',
          violations,
          (element, elementPath, violations) => (() {
            final map = ZorphyPatchWire.asObject(
              element,
              elementPath,
              violations,
            );
            return map == null
                ? null
                : TaxLine.fromWire(
                    map,
                    mode: mode,
                    maxDepth: maxDepth,
                    depth: (depth) + 1,
                  ).fold<TaxLine?>((decoded) => decoded, (error) {
                    violations.addAll(
                      ZorphyPatchWire.prefix(error.violations, elementPath),
                    );
                    return null;
                  });
          })(),
        );
        return taxLinesDecoded == null
            ? null
            : PatchValue<List<TaxLine>>.set(taxLinesDecoded);
      })();
    }
    PatchValue<double>? taxRateValue;
    if (ops != null && ops.containsKey('taxRate')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['taxRate'],
        '$prefix/taxRate',
        violations,
      );
      taxRateValue = (() {
        final taxRateDecoded = ZorphyPatchWire.asDouble(
          rawValue,
          '$prefix/taxRate',
          violations,
        );
        return taxRateDecoded == null
            ? null
            : PatchValue<double>.set(taxRateDecoded);
      })();
    }
    PatchValue<ZfaMoney>? unitPriceValue;
    if (ops != null && ops.containsKey('unitPrice')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['unitPrice'],
        '$prefix/unitPrice',
        violations,
      );
      unitPriceValue = (() {
        final unitPriceDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/unitPrice',
            violations,
          );
          return map == null
              ? null
              : ZfaMoney.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<ZfaMoney?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(
                      error.violations,
                      '$prefix/unitPrice',
                    ),
                  );
                  return null;
                });
        })();
        return unitPriceDecoded == null
            ? null
            : PatchValue<ZfaMoney>.set(unitPriceDecoded);
      })();
    }
    PatchValue<ZfaMoney>? unitPriceChangeSinceAddedValue;
    if (ops != null && ops.containsKey('unitPriceChangeSinceAdded')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['unitPriceChangeSinceAdded'],
        '$prefix/unitPriceChangeSinceAdded',
        violations,
      );
      unitPriceChangeSinceAddedValue = (() {
        final unitPriceChangeSinceAddedDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/unitPriceChangeSinceAdded',
            violations,
          );
          return map == null
              ? null
              : ZfaMoney.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<ZfaMoney?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(
                      error.violations,
                      '$prefix/unitPriceChangeSinceAdded',
                    ),
                  );
                  return null;
                });
        })();
        return unitPriceChangeSinceAddedDecoded == null
            ? null
            : PatchValue<ZfaMoney>.set(unitPriceChangeSinceAddedDecoded);
      })();
    }
    PatchValue<ZfaMoney>? unitPriceWithTaxValue;
    if (ops != null && ops.containsKey('unitPriceWithTax')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['unitPriceWithTax'],
        '$prefix/unitPriceWithTax',
        violations,
      );
      unitPriceWithTaxValue = (() {
        final unitPriceWithTaxDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/unitPriceWithTax',
            violations,
          );
          return map == null
              ? null
              : ZfaMoney.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<ZfaMoney?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(
                      error.violations,
                      '$prefix/unitPriceWithTax',
                    ),
                  );
                  return null;
                });
        })();
        return unitPriceWithTaxDecoded == null
            ? null
            : PatchValue<ZfaMoney>.set(unitPriceWithTaxDecoded);
      })();
    }
    PatchValue<ZfaMoney>? unitPriceWithTaxChangeSinceAddedValue;
    if (ops != null && ops.containsKey('unitPriceWithTaxChangeSinceAdded')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['unitPriceWithTaxChangeSinceAdded'],
        '$prefix/unitPriceWithTaxChangeSinceAdded',
        violations,
      );
      unitPriceWithTaxChangeSinceAddedValue = (() {
        final unitPriceWithTaxChangeSinceAddedDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/unitPriceWithTaxChangeSinceAdded',
            violations,
          );
          return map == null
              ? null
              : ZfaMoney.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<ZfaMoney?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(
                      error.violations,
                      '$prefix/unitPriceWithTaxChangeSinceAdded',
                    ),
                  );
                  return null;
                });
        })();
        return unitPriceWithTaxChangeSinceAddedDecoded == null
            ? null
            : PatchValue<ZfaMoney>.set(unitPriceWithTaxChangeSinceAddedDecoded);
      })();
    }
    PatchValue<DateTime>? updatedAtValue;
    if (ops != null && ops.containsKey('updatedAt')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['updatedAt'],
        '$prefix/updatedAt',
        violations,
      );
      updatedAtValue = (() {
        final updatedAtDecoded = ZorphyPatchWire.asDateTime(
          rawValue,
          '$prefix/updatedAt',
          violations,
        );
        return updatedAtDecoded == null
            ? null
            : PatchValue<DateTime>.set(updatedAtDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<OrderLinePatch>(
        targetType: 'OrderLinePatch',
        violations: violations,
      );
    }
    return BoundaryOk<OrderLinePatch>(
      OrderLinePatch(
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        customFields:
            customFieldsValue ?? const PatchValue<Object?>.unchanged(),
        discountedLinePrice:
            discountedLinePriceValue ?? const PatchValue<ZfaMoney>.unchanged(),
        discountedLinePriceWithTax:
            discountedLinePriceWithTaxValue ??
            const PatchValue<ZfaMoney>.unchanged(),
        discountedUnitPrice:
            discountedUnitPriceValue ?? const PatchValue<ZfaMoney>.unchanged(),
        discountedUnitPriceWithTax:
            discountedUnitPriceWithTaxValue ??
            const PatchValue<ZfaMoney>.unchanged(),
        discounts:
            discountsValue ?? const PatchValue<List<Discount>>.unchanged(),
        featuredAsset:
            featuredAssetValue ?? const PatchValue<Asset?>.unchanged(),
        fulfillmentLines:
            fulfillmentLinesValue ??
            const PatchValue<List<FulfillmentLine>?>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        linePrice: linePriceValue ?? const PatchValue<ZfaMoney>.unchanged(),
        linePriceWithTax:
            linePriceWithTaxValue ?? const PatchValue<ZfaMoney>.unchanged(),
        lineTax: lineTaxValue ?? const PatchValue<ZfaMoney>.unchanged(),
        order: orderValue ?? const PatchValue<Order>.unchanged(),
        orderPlacedQuantity:
            orderPlacedQuantityValue ?? const PatchValue<int>.unchanged(),
        productVariant:
            productVariantValue ?? const PatchValue<ProductVariant>.unchanged(),
        proratedLinePrice:
            proratedLinePriceValue ?? const PatchValue<ZfaMoney>.unchanged(),
        proratedLinePriceWithTax:
            proratedLinePriceWithTaxValue ??
            const PatchValue<ZfaMoney>.unchanged(),
        proratedUnitPrice:
            proratedUnitPriceValue ?? const PatchValue<ZfaMoney>.unchanged(),
        proratedUnitPriceWithTax:
            proratedUnitPriceWithTaxValue ??
            const PatchValue<ZfaMoney>.unchanged(),
        quantity: quantityValue ?? const PatchValue<int>.unchanged(),
        taxLines: taxLinesValue ?? const PatchValue<List<TaxLine>>.unchanged(),
        taxRate: taxRateValue ?? const PatchValue<double>.unchanged(),
        unitPrice: unitPriceValue ?? const PatchValue<ZfaMoney>.unchanged(),
        unitPriceChangeSinceAdded:
            unitPriceChangeSinceAddedValue ??
            const PatchValue<ZfaMoney>.unchanged(),
        unitPriceWithTax:
            unitPriceWithTaxValue ?? const PatchValue<ZfaMoney>.unchanged(),
        unitPriceWithTaxChangeSinceAdded:
            unitPriceWithTaxChangeSinceAddedValue ??
            const PatchValue<ZfaMoney>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
      ),
    );
  }
}

class OrderLineMockData {
  OrderLineMockData._();

  static OrderLine single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'OrderLineMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return OrderLine.fromTrusted(
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      discountedLinePrice: ZfaMoneyMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
      discountedLinePriceWithTax: ZfaMoneyMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
      discountedUnitPrice: ZfaMoneyMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
      discountedUnitPriceWithTax: ZfaMoneyMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
      discounts: [?DiscountMockData.maybeSingle(seed: seed, depth: depth + 1)],
      featuredAsset: AssetMockData.maybeSingle(seed: seed, depth: depth + 1),
      fulfillmentLines: [
        ?FulfillmentLineMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      id: 'id-${seed}',
      linePrice: ZfaMoneyMockData.single(seed: seed, depth: depth + 1),
      linePriceWithTax: ZfaMoneyMockData.single(seed: seed, depth: depth + 1),
      lineTax: ZfaMoneyMockData.single(seed: seed, depth: depth + 1),
      order: OrderMockData.single(seed: seed, depth: depth + 1),
      orderPlacedQuantity: seed % 97 + 598,
      productVariant: ProductVariantMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
      proratedLinePrice: ZfaMoneyMockData.single(seed: seed, depth: depth + 1),
      proratedLinePriceWithTax: ZfaMoneyMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
      proratedUnitPrice: ZfaMoneyMockData.single(seed: seed, depth: depth + 1),
      proratedUnitPriceWithTax: ZfaMoneyMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
      quantity: seed % 97 + 555,
      taxLines: [?TaxLineMockData.maybeSingle(seed: seed, depth: depth + 1)],
      taxRate: (seed % 97 + 939).toDouble() + 0.5,
      unitPrice: ZfaMoneyMockData.single(seed: seed, depth: depth + 1),
      unitPriceChangeSinceAdded: ZfaMoneyMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
      unitPriceWithTax: ZfaMoneyMockData.single(seed: seed, depth: depth + 1),
      unitPriceWithTaxChangeSinceAdded: ZfaMoneyMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static OrderLine? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<OrderLine> list({int count = 10}) {
    return List<OrderLine>.generate(count, (index) => single(seed: index));
  }

  static OrderLinePatch samplePatch() {
    var patch = OrderLinePatch();
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withDiscountedLinePrice(
      ZfaMoneyMockData.single(seed: 0, depth: 1),
    );
    patch = patch.withDiscountedLinePriceWithTax(
      ZfaMoneyMockData.single(seed: 0, depth: 1),
    );
    patch = patch.withDiscountedUnitPrice(
      ZfaMoneyMockData.single(seed: 0, depth: 1),
    );
    patch = patch.withDiscountedUnitPriceWithTax(
      ZfaMoneyMockData.single(seed: 0, depth: 1),
    );
    patch = patch.withId('id-${0}');
    patch = patch.withLinePrice(ZfaMoneyMockData.single(seed: 0, depth: 1));
    patch = patch.withLinePriceWithTax(
      ZfaMoneyMockData.single(seed: 0, depth: 1),
    );
    patch = patch.withLineTax(ZfaMoneyMockData.single(seed: 0, depth: 1));
    patch = patch.withOrderPlacedQuantity(0 % 97 + 598);
    patch = patch.withProratedLinePrice(
      ZfaMoneyMockData.single(seed: 0, depth: 1),
    );
    patch = patch.withProratedLinePriceWithTax(
      ZfaMoneyMockData.single(seed: 0, depth: 1),
    );
    patch = patch.withProratedUnitPrice(
      ZfaMoneyMockData.single(seed: 0, depth: 1),
    );
    patch = patch.withProratedUnitPriceWithTax(
      ZfaMoneyMockData.single(seed: 0, depth: 1),
    );
    patch = patch.withQuantity(0 % 97 + 555);
    patch = patch.withTaxRate((0 % 97 + 939).toDouble() + 0.5);
    patch = patch.withUnitPrice(ZfaMoneyMockData.single(seed: 0, depth: 1));
    patch = patch.withUnitPriceChangeSinceAdded(
      ZfaMoneyMockData.single(seed: 0, depth: 1),
    );
    patch = patch.withUnitPriceWithTax(
      ZfaMoneyMockData.single(seed: 0, depth: 1),
    );
    patch = patch.withUnitPriceWithTaxChangeSinceAdded(
      ZfaMoneyMockData.single(seed: 0, depth: 1),
    );
    patch = patch.withUpdatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 334)),
    );
    return patch;
  }
}

class OrderLineWireFixtures {
  OrderLineWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return OrderLineMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('discountedLinePrice'));
    maps.add(
      Map<String, Object?>.of(base)..remove('discountedLinePriceWithTax'),
    );
    maps.add(Map<String, Object?>.of(base)..remove('discountedUnitPrice'));
    maps.add(
      Map<String, Object?>.of(base)..remove('discountedUnitPriceWithTax'),
    );
    maps.add(Map<String, Object?>.of(base)..remove('discounts'));
    maps.add(Map<String, Object?>.of(base)..['discounts'] = 'not-a-list');
    maps.add(
      Map<String, Object?>.of(base)..['fulfillmentLines'] = 'not-a-list',
    );
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('linePrice'));
    maps.add(Map<String, Object?>.of(base)..remove('linePriceWithTax'));
    maps.add(Map<String, Object?>.of(base)..remove('lineTax'));
    maps.add(Map<String, Object?>.of(base)..remove('order'));
    maps.add(Map<String, Object?>.of(base)..remove('orderPlacedQuantity'));
    maps.add(
      Map<String, Object?>.of(base)..['orderPlacedQuantity'] = 'not-an-int',
    );
    maps.add(Map<String, Object?>.of(base)..remove('productVariant'));
    maps.add(Map<String, Object?>.of(base)..remove('proratedLinePrice'));
    maps.add(Map<String, Object?>.of(base)..remove('proratedLinePriceWithTax'));
    maps.add(Map<String, Object?>.of(base)..remove('proratedUnitPrice'));
    maps.add(Map<String, Object?>.of(base)..remove('proratedUnitPriceWithTax'));
    maps.add(Map<String, Object?>.of(base)..remove('quantity'));
    maps.add(Map<String, Object?>.of(base)..['quantity'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('taxLines'));
    maps.add(Map<String, Object?>.of(base)..['taxLines'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('taxRate'));
    maps.add(Map<String, Object?>.of(base)..['taxRate'] = 'not-a-number');
    maps.add(Map<String, Object?>.of(base)..remove('unitPrice'));
    maps.add(
      Map<String, Object?>.of(base)..remove('unitPriceChangeSinceAdded'),
    );
    maps.add(Map<String, Object?>.of(base)..remove('unitPriceWithTax'));
    maps.add(
      Map<String, Object?>.of(base)..remove('unitPriceWithTaxChangeSinceAdded'),
    );
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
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

DateTime? _boundaryDateTime(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is DateTime) {
    return value;
  }
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) {
      return parsed;
    }
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'DateTime (ISO-8601 String)',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [OrderLine] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `OrderLine.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class OrderLineLenses {
  const OrderLineLenses();

  ZorphyLens<OrderLine, DateTime> get createdAt =>
      const ZorphyLens<OrderLine, DateTime>(
        path: OrderLine.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(OrderLine root) => root.createdAt;

  static OrderLine _setCreatedAt(OrderLine root, DateTime value) =>
      root.copyWith(createdAt: value);

  ZorphyLens<OrderLine, Object?> get customFields =>
      const ZorphyLens<OrderLine, Object?>(
        path: OrderLine.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static Object? _getCustomFields(OrderLine root) => root.customFields;

  static OrderLine _setCustomFields(OrderLine root, Object? value) =>
      root.copyWith(customFields: value);

  ZorphyLens<OrderLine, ZfaMoney> get discountedLinePrice =>
      const ZorphyLens<OrderLine, ZfaMoney>(
        path: OrderLine.discountedLinePricePointer,
        get: _getDiscountedLinePrice,
        set: _setDiscountedLinePrice,
      );

  static ZfaMoney _getDiscountedLinePrice(OrderLine root) =>
      root.discountedLinePrice;

  static OrderLine _setDiscountedLinePrice(OrderLine root, ZfaMoney value) =>
      root.copyWith(discountedLinePrice: value);

  ZorphyLens<OrderLine, ZfaMoney> get discountedLinePriceWithTax =>
      const ZorphyLens<OrderLine, ZfaMoney>(
        path: OrderLine.discountedLinePriceWithTaxPointer,
        get: _getDiscountedLinePriceWithTax,
        set: _setDiscountedLinePriceWithTax,
      );

  static ZfaMoney _getDiscountedLinePriceWithTax(OrderLine root) =>
      root.discountedLinePriceWithTax;

  static OrderLine _setDiscountedLinePriceWithTax(
    OrderLine root,
    ZfaMoney value,
  ) => root.copyWith(discountedLinePriceWithTax: value);

  ZorphyLens<OrderLine, ZfaMoney> get discountedUnitPrice =>
      const ZorphyLens<OrderLine, ZfaMoney>(
        path: OrderLine.discountedUnitPricePointer,
        get: _getDiscountedUnitPrice,
        set: _setDiscountedUnitPrice,
      );

  static ZfaMoney _getDiscountedUnitPrice(OrderLine root) =>
      root.discountedUnitPrice;

  static OrderLine _setDiscountedUnitPrice(OrderLine root, ZfaMoney value) =>
      root.copyWith(discountedUnitPrice: value);

  ZorphyLens<OrderLine, ZfaMoney> get discountedUnitPriceWithTax =>
      const ZorphyLens<OrderLine, ZfaMoney>(
        path: OrderLine.discountedUnitPriceWithTaxPointer,
        get: _getDiscountedUnitPriceWithTax,
        set: _setDiscountedUnitPriceWithTax,
      );

  static ZfaMoney _getDiscountedUnitPriceWithTax(OrderLine root) =>
      root.discountedUnitPriceWithTax;

  static OrderLine _setDiscountedUnitPriceWithTax(
    OrderLine root,
    ZfaMoney value,
  ) => root.copyWith(discountedUnitPriceWithTax: value);

  ZorphyLens<OrderLine, List<Discount>> get discounts =>
      const ZorphyLens<OrderLine, List<Discount>>(
        path: OrderLine.discountsPointer,
        get: _getDiscounts,
        set: _setDiscounts,
      );

  static List<Discount> _getDiscounts(OrderLine root) => root.discounts;

  static OrderLine _setDiscounts(OrderLine root, List<Discount> value) =>
      root.copyWith(discounts: value);

  ZorphyLens<OrderLine, Asset?> get featuredAsset =>
      const ZorphyLens<OrderLine, Asset?>(
        path: OrderLine.featuredAssetPointer,
        get: _getFeaturedAsset,
        set: _setFeaturedAsset,
      );

  static Asset? _getFeaturedAsset(OrderLine root) => root.featuredAsset;

  static OrderLine _setFeaturedAsset(OrderLine root, Asset? value) =>
      root.copyWith(featuredAsset: value);

  ZorphyLens<OrderLine, List<FulfillmentLine>?> get fulfillmentLines =>
      const ZorphyLens<OrderLine, List<FulfillmentLine>?>(
        path: OrderLine.fulfillmentLinesPointer,
        get: _getFulfillmentLines,
        set: _setFulfillmentLines,
      );

  static List<FulfillmentLine>? _getFulfillmentLines(OrderLine root) =>
      root.fulfillmentLines;

  static OrderLine _setFulfillmentLines(
    OrderLine root,
    List<FulfillmentLine>? value,
  ) => root.copyWith(fulfillmentLines: value);

  ZorphyLens<OrderLine, String> get id => const ZorphyLens<OrderLine, String>(
    path: OrderLine.idPointer,
    get: _getId,
    set: _setId,
  );

  static String _getId(OrderLine root) => root.id;

  static OrderLine _setId(OrderLine root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<OrderLine, ZfaMoney> get linePrice =>
      const ZorphyLens<OrderLine, ZfaMoney>(
        path: OrderLine.linePricePointer,
        get: _getLinePrice,
        set: _setLinePrice,
      );

  static ZfaMoney _getLinePrice(OrderLine root) => root.linePrice;

  static OrderLine _setLinePrice(OrderLine root, ZfaMoney value) =>
      root.copyWith(linePrice: value);

  ZorphyLens<OrderLine, ZfaMoney> get linePriceWithTax =>
      const ZorphyLens<OrderLine, ZfaMoney>(
        path: OrderLine.linePriceWithTaxPointer,
        get: _getLinePriceWithTax,
        set: _setLinePriceWithTax,
      );

  static ZfaMoney _getLinePriceWithTax(OrderLine root) => root.linePriceWithTax;

  static OrderLine _setLinePriceWithTax(OrderLine root, ZfaMoney value) =>
      root.copyWith(linePriceWithTax: value);

  ZorphyLens<OrderLine, ZfaMoney> get lineTax =>
      const ZorphyLens<OrderLine, ZfaMoney>(
        path: OrderLine.lineTaxPointer,
        get: _getLineTax,
        set: _setLineTax,
      );

  static ZfaMoney _getLineTax(OrderLine root) => root.lineTax;

  static OrderLine _setLineTax(OrderLine root, ZfaMoney value) =>
      root.copyWith(lineTax: value);

  ZorphyLens<OrderLine, Order> get order => const ZorphyLens<OrderLine, Order>(
    path: OrderLine.orderPointer,
    get: _getOrder,
    set: _setOrder,
  );

  static Order _getOrder(OrderLine root) => root.order;

  static OrderLine _setOrder(OrderLine root, Order value) =>
      root.copyWith(order: value);

  ZorphyLens<OrderLine, int> get orderPlacedQuantity =>
      const ZorphyLens<OrderLine, int>(
        path: OrderLine.orderPlacedQuantityPointer,
        get: _getOrderPlacedQuantity,
        set: _setOrderPlacedQuantity,
      );

  static int _getOrderPlacedQuantity(OrderLine root) =>
      root.orderPlacedQuantity;

  static OrderLine _setOrderPlacedQuantity(OrderLine root, int value) =>
      root.copyWith(orderPlacedQuantity: value);

  ZorphyLens<OrderLine, ProductVariant> get productVariant =>
      const ZorphyLens<OrderLine, ProductVariant>(
        path: OrderLine.productVariantPointer,
        get: _getProductVariant,
        set: _setProductVariant,
      );

  static ProductVariant _getProductVariant(OrderLine root) =>
      root.productVariant;

  static OrderLine _setProductVariant(OrderLine root, ProductVariant value) =>
      root.copyWith(productVariant: value);

  ZorphyLens<OrderLine, ZfaMoney> get proratedLinePrice =>
      const ZorphyLens<OrderLine, ZfaMoney>(
        path: OrderLine.proratedLinePricePointer,
        get: _getProratedLinePrice,
        set: _setProratedLinePrice,
      );

  static ZfaMoney _getProratedLinePrice(OrderLine root) =>
      root.proratedLinePrice;

  static OrderLine _setProratedLinePrice(OrderLine root, ZfaMoney value) =>
      root.copyWith(proratedLinePrice: value);

  ZorphyLens<OrderLine, ZfaMoney> get proratedLinePriceWithTax =>
      const ZorphyLens<OrderLine, ZfaMoney>(
        path: OrderLine.proratedLinePriceWithTaxPointer,
        get: _getProratedLinePriceWithTax,
        set: _setProratedLinePriceWithTax,
      );

  static ZfaMoney _getProratedLinePriceWithTax(OrderLine root) =>
      root.proratedLinePriceWithTax;

  static OrderLine _setProratedLinePriceWithTax(
    OrderLine root,
    ZfaMoney value,
  ) => root.copyWith(proratedLinePriceWithTax: value);

  ZorphyLens<OrderLine, ZfaMoney> get proratedUnitPrice =>
      const ZorphyLens<OrderLine, ZfaMoney>(
        path: OrderLine.proratedUnitPricePointer,
        get: _getProratedUnitPrice,
        set: _setProratedUnitPrice,
      );

  static ZfaMoney _getProratedUnitPrice(OrderLine root) =>
      root.proratedUnitPrice;

  static OrderLine _setProratedUnitPrice(OrderLine root, ZfaMoney value) =>
      root.copyWith(proratedUnitPrice: value);

  ZorphyLens<OrderLine, ZfaMoney> get proratedUnitPriceWithTax =>
      const ZorphyLens<OrderLine, ZfaMoney>(
        path: OrderLine.proratedUnitPriceWithTaxPointer,
        get: _getProratedUnitPriceWithTax,
        set: _setProratedUnitPriceWithTax,
      );

  static ZfaMoney _getProratedUnitPriceWithTax(OrderLine root) =>
      root.proratedUnitPriceWithTax;

  static OrderLine _setProratedUnitPriceWithTax(
    OrderLine root,
    ZfaMoney value,
  ) => root.copyWith(proratedUnitPriceWithTax: value);

  ZorphyLens<OrderLine, int> get quantity => const ZorphyLens<OrderLine, int>(
    path: OrderLine.quantityPointer,
    get: _getQuantity,
    set: _setQuantity,
  );

  static int _getQuantity(OrderLine root) => root.quantity;

  static OrderLine _setQuantity(OrderLine root, int value) =>
      root.copyWith(quantity: value);

  ZorphyLens<OrderLine, List<TaxLine>> get taxLines =>
      const ZorphyLens<OrderLine, List<TaxLine>>(
        path: OrderLine.taxLinesPointer,
        get: _getTaxLines,
        set: _setTaxLines,
      );

  static List<TaxLine> _getTaxLines(OrderLine root) => root.taxLines;

  static OrderLine _setTaxLines(OrderLine root, List<TaxLine> value) =>
      root.copyWith(taxLines: value);

  ZorphyLens<OrderLine, double> get taxRate =>
      const ZorphyLens<OrderLine, double>(
        path: OrderLine.taxRatePointer,
        get: _getTaxRate,
        set: _setTaxRate,
      );

  static double _getTaxRate(OrderLine root) => root.taxRate;

  static OrderLine _setTaxRate(OrderLine root, double value) =>
      root.copyWith(taxRate: value);

  ZorphyLens<OrderLine, ZfaMoney> get unitPrice =>
      const ZorphyLens<OrderLine, ZfaMoney>(
        path: OrderLine.unitPricePointer,
        get: _getUnitPrice,
        set: _setUnitPrice,
      );

  static ZfaMoney _getUnitPrice(OrderLine root) => root.unitPrice;

  static OrderLine _setUnitPrice(OrderLine root, ZfaMoney value) =>
      root.copyWith(unitPrice: value);

  ZorphyLens<OrderLine, ZfaMoney> get unitPriceChangeSinceAdded =>
      const ZorphyLens<OrderLine, ZfaMoney>(
        path: OrderLine.unitPriceChangeSinceAddedPointer,
        get: _getUnitPriceChangeSinceAdded,
        set: _setUnitPriceChangeSinceAdded,
      );

  static ZfaMoney _getUnitPriceChangeSinceAdded(OrderLine root) =>
      root.unitPriceChangeSinceAdded;

  static OrderLine _setUnitPriceChangeSinceAdded(
    OrderLine root,
    ZfaMoney value,
  ) => root.copyWith(unitPriceChangeSinceAdded: value);

  ZorphyLens<OrderLine, ZfaMoney> get unitPriceWithTax =>
      const ZorphyLens<OrderLine, ZfaMoney>(
        path: OrderLine.unitPriceWithTaxPointer,
        get: _getUnitPriceWithTax,
        set: _setUnitPriceWithTax,
      );

  static ZfaMoney _getUnitPriceWithTax(OrderLine root) => root.unitPriceWithTax;

  static OrderLine _setUnitPriceWithTax(OrderLine root, ZfaMoney value) =>
      root.copyWith(unitPriceWithTax: value);

  ZorphyLens<OrderLine, ZfaMoney> get unitPriceWithTaxChangeSinceAdded =>
      const ZorphyLens<OrderLine, ZfaMoney>(
        path: OrderLine.unitPriceWithTaxChangeSinceAddedPointer,
        get: _getUnitPriceWithTaxChangeSinceAdded,
        set: _setUnitPriceWithTaxChangeSinceAdded,
      );

  static ZfaMoney _getUnitPriceWithTaxChangeSinceAdded(OrderLine root) =>
      root.unitPriceWithTaxChangeSinceAdded;

  static OrderLine _setUnitPriceWithTaxChangeSinceAdded(
    OrderLine root,
    ZfaMoney value,
  ) => root.copyWith(unitPriceWithTaxChangeSinceAdded: value);

  ZorphyLens<OrderLine, DateTime> get updatedAt =>
      const ZorphyLens<OrderLine, DateTime>(
        path: OrderLine.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(OrderLine root) => root.updatedAt;

  static OrderLine _setUpdatedAt(OrderLine root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [OrderLine] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `OrderLineFields.all`.
abstract final class OrderLineFields {
  static const ZorphyField<OrderLine, DateTime> createdAt =
      ZorphyField<OrderLine, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: OrderLine.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<OrderLine, Object?> customFields =
      ZorphyField<OrderLine, Object?>(
        name: 'customFields',
        jsonKey: 'customFields',
        pointer: OrderLine.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static const ZorphyField<OrderLine, ZfaMoney> discountedLinePrice =
      ZorphyField<OrderLine, ZfaMoney>(
        name: 'discountedLinePrice',
        jsonKey: 'discountedLinePrice',
        pointer: OrderLine.discountedLinePricePointer,
        get: _getDiscountedLinePrice,
        set: _setDiscountedLinePrice,
      );

  static const ZorphyField<OrderLine, ZfaMoney> discountedLinePriceWithTax =
      ZorphyField<OrderLine, ZfaMoney>(
        name: 'discountedLinePriceWithTax',
        jsonKey: 'discountedLinePriceWithTax',
        pointer: OrderLine.discountedLinePriceWithTaxPointer,
        get: _getDiscountedLinePriceWithTax,
        set: _setDiscountedLinePriceWithTax,
      );

  static const ZorphyField<OrderLine, ZfaMoney> discountedUnitPrice =
      ZorphyField<OrderLine, ZfaMoney>(
        name: 'discountedUnitPrice',
        jsonKey: 'discountedUnitPrice',
        pointer: OrderLine.discountedUnitPricePointer,
        get: _getDiscountedUnitPrice,
        set: _setDiscountedUnitPrice,
      );

  static const ZorphyField<OrderLine, ZfaMoney> discountedUnitPriceWithTax =
      ZorphyField<OrderLine, ZfaMoney>(
        name: 'discountedUnitPriceWithTax',
        jsonKey: 'discountedUnitPriceWithTax',
        pointer: OrderLine.discountedUnitPriceWithTaxPointer,
        get: _getDiscountedUnitPriceWithTax,
        set: _setDiscountedUnitPriceWithTax,
      );

  static const ZorphyField<OrderLine, List<Discount>> discounts =
      ZorphyField<OrderLine, List<Discount>>(
        name: 'discounts',
        jsonKey: 'discounts',
        pointer: OrderLine.discountsPointer,
        get: _getDiscounts,
        set: _setDiscounts,
      );

  static const ZorphyField<OrderLine, Asset?> featuredAsset =
      ZorphyField<OrderLine, Asset?>(
        name: 'featuredAsset',
        jsonKey: 'featuredAsset',
        pointer: OrderLine.featuredAssetPointer,
        get: _getFeaturedAsset,
        set: _setFeaturedAsset,
      );

  static const ZorphyField<OrderLine, List<FulfillmentLine>?> fulfillmentLines =
      ZorphyField<OrderLine, List<FulfillmentLine>?>(
        name: 'fulfillmentLines',
        jsonKey: 'fulfillmentLines',
        pointer: OrderLine.fulfillmentLinesPointer,
        get: _getFulfillmentLines,
        set: _setFulfillmentLines,
      );

  static const ZorphyField<OrderLine, String> id =
      ZorphyField<OrderLine, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: OrderLine.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<OrderLine, ZfaMoney> linePrice =
      ZorphyField<OrderLine, ZfaMoney>(
        name: 'linePrice',
        jsonKey: 'linePrice',
        pointer: OrderLine.linePricePointer,
        get: _getLinePrice,
        set: _setLinePrice,
      );

  static const ZorphyField<OrderLine, ZfaMoney> linePriceWithTax =
      ZorphyField<OrderLine, ZfaMoney>(
        name: 'linePriceWithTax',
        jsonKey: 'linePriceWithTax',
        pointer: OrderLine.linePriceWithTaxPointer,
        get: _getLinePriceWithTax,
        set: _setLinePriceWithTax,
      );

  static const ZorphyField<OrderLine, ZfaMoney> lineTax =
      ZorphyField<OrderLine, ZfaMoney>(
        name: 'lineTax',
        jsonKey: 'lineTax',
        pointer: OrderLine.lineTaxPointer,
        get: _getLineTax,
        set: _setLineTax,
      );

  static const ZorphyField<OrderLine, Order> order =
      ZorphyField<OrderLine, Order>(
        name: 'order',
        jsonKey: 'order',
        pointer: OrderLine.orderPointer,
        get: _getOrder,
        set: _setOrder,
      );

  static const ZorphyField<OrderLine, int> orderPlacedQuantity =
      ZorphyField<OrderLine, int>(
        name: 'orderPlacedQuantity',
        jsonKey: 'orderPlacedQuantity',
        pointer: OrderLine.orderPlacedQuantityPointer,
        get: _getOrderPlacedQuantity,
        set: _setOrderPlacedQuantity,
      );

  static const ZorphyField<OrderLine, ProductVariant> productVariant =
      ZorphyField<OrderLine, ProductVariant>(
        name: 'productVariant',
        jsonKey: 'productVariant',
        pointer: OrderLine.productVariantPointer,
        get: _getProductVariant,
        set: _setProductVariant,
      );

  static const ZorphyField<OrderLine, ZfaMoney> proratedLinePrice =
      ZorphyField<OrderLine, ZfaMoney>(
        name: 'proratedLinePrice',
        jsonKey: 'proratedLinePrice',
        pointer: OrderLine.proratedLinePricePointer,
        get: _getProratedLinePrice,
        set: _setProratedLinePrice,
      );

  static const ZorphyField<OrderLine, ZfaMoney> proratedLinePriceWithTax =
      ZorphyField<OrderLine, ZfaMoney>(
        name: 'proratedLinePriceWithTax',
        jsonKey: 'proratedLinePriceWithTax',
        pointer: OrderLine.proratedLinePriceWithTaxPointer,
        get: _getProratedLinePriceWithTax,
        set: _setProratedLinePriceWithTax,
      );

  static const ZorphyField<OrderLine, ZfaMoney> proratedUnitPrice =
      ZorphyField<OrderLine, ZfaMoney>(
        name: 'proratedUnitPrice',
        jsonKey: 'proratedUnitPrice',
        pointer: OrderLine.proratedUnitPricePointer,
        get: _getProratedUnitPrice,
        set: _setProratedUnitPrice,
      );

  static const ZorphyField<OrderLine, ZfaMoney> proratedUnitPriceWithTax =
      ZorphyField<OrderLine, ZfaMoney>(
        name: 'proratedUnitPriceWithTax',
        jsonKey: 'proratedUnitPriceWithTax',
        pointer: OrderLine.proratedUnitPriceWithTaxPointer,
        get: _getProratedUnitPriceWithTax,
        set: _setProratedUnitPriceWithTax,
      );

  static const ZorphyField<OrderLine, int> quantity =
      ZorphyField<OrderLine, int>(
        name: 'quantity',
        jsonKey: 'quantity',
        pointer: OrderLine.quantityPointer,
        get: _getQuantity,
        set: _setQuantity,
      );

  static const ZorphyField<OrderLine, List<TaxLine>> taxLines =
      ZorphyField<OrderLine, List<TaxLine>>(
        name: 'taxLines',
        jsonKey: 'taxLines',
        pointer: OrderLine.taxLinesPointer,
        get: _getTaxLines,
        set: _setTaxLines,
      );

  static const ZorphyField<OrderLine, double> taxRate =
      ZorphyField<OrderLine, double>(
        name: 'taxRate',
        jsonKey: 'taxRate',
        pointer: OrderLine.taxRatePointer,
        get: _getTaxRate,
        set: _setTaxRate,
      );

  static const ZorphyField<OrderLine, ZfaMoney> unitPrice =
      ZorphyField<OrderLine, ZfaMoney>(
        name: 'unitPrice',
        jsonKey: 'unitPrice',
        pointer: OrderLine.unitPricePointer,
        get: _getUnitPrice,
        set: _setUnitPrice,
      );

  static const ZorphyField<OrderLine, ZfaMoney> unitPriceChangeSinceAdded =
      ZorphyField<OrderLine, ZfaMoney>(
        name: 'unitPriceChangeSinceAdded',
        jsonKey: 'unitPriceChangeSinceAdded',
        pointer: OrderLine.unitPriceChangeSinceAddedPointer,
        get: _getUnitPriceChangeSinceAdded,
        set: _setUnitPriceChangeSinceAdded,
      );

  static const ZorphyField<OrderLine, ZfaMoney> unitPriceWithTax =
      ZorphyField<OrderLine, ZfaMoney>(
        name: 'unitPriceWithTax',
        jsonKey: 'unitPriceWithTax',
        pointer: OrderLine.unitPriceWithTaxPointer,
        get: _getUnitPriceWithTax,
        set: _setUnitPriceWithTax,
      );

  static const ZorphyField<OrderLine, ZfaMoney>
  unitPriceWithTaxChangeSinceAdded = ZorphyField<OrderLine, ZfaMoney>(
    name: 'unitPriceWithTaxChangeSinceAdded',
    jsonKey: 'unitPriceWithTaxChangeSinceAdded',
    pointer: OrderLine.unitPriceWithTaxChangeSinceAddedPointer,
    get: _getUnitPriceWithTaxChangeSinceAdded,
    set: _setUnitPriceWithTaxChangeSinceAdded,
  );

  static const ZorphyField<OrderLine, DateTime> updatedAt =
      ZorphyField<OrderLine, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: OrderLine.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<OrderLine, Object?>> all = List.unmodifiable([
    createdAt.asObject,
    customFields.asObject,
    discountedLinePrice.asObject,
    discountedLinePriceWithTax.asObject,
    discountedUnitPrice.asObject,
    discountedUnitPriceWithTax.asObject,
    discounts.asObject,
    featuredAsset.asObject,
    fulfillmentLines.asObject,
    id.asObject,
    linePrice.asObject,
    linePriceWithTax.asObject,
    lineTax.asObject,
    order.asObject,
    orderPlacedQuantity.asObject,
    productVariant.asObject,
    proratedLinePrice.asObject,
    proratedLinePriceWithTax.asObject,
    proratedUnitPrice.asObject,
    proratedUnitPriceWithTax.asObject,
    quantity.asObject,
    taxLines.asObject,
    taxRate.asObject,
    unitPrice.asObject,
    unitPriceChangeSinceAdded.asObject,
    unitPriceWithTax.asObject,
    unitPriceWithTaxChangeSinceAdded.asObject,
    updatedAt.asObject,
  ]);

  static DateTime _getCreatedAt(OrderLine root) => root.createdAt;

  static OrderLine _setCreatedAt(OrderLine root, DateTime value) =>
      root.copyWith(createdAt: value);

  static Object? _getCustomFields(OrderLine root) => root.customFields;

  static OrderLine _setCustomFields(OrderLine root, Object? value) =>
      root.copyWith(customFields: value);

  static ZfaMoney _getDiscountedLinePrice(OrderLine root) =>
      root.discountedLinePrice;

  static OrderLine _setDiscountedLinePrice(OrderLine root, ZfaMoney value) =>
      root.copyWith(discountedLinePrice: value);

  static ZfaMoney _getDiscountedLinePriceWithTax(OrderLine root) =>
      root.discountedLinePriceWithTax;

  static OrderLine _setDiscountedLinePriceWithTax(
    OrderLine root,
    ZfaMoney value,
  ) => root.copyWith(discountedLinePriceWithTax: value);

  static ZfaMoney _getDiscountedUnitPrice(OrderLine root) =>
      root.discountedUnitPrice;

  static OrderLine _setDiscountedUnitPrice(OrderLine root, ZfaMoney value) =>
      root.copyWith(discountedUnitPrice: value);

  static ZfaMoney _getDiscountedUnitPriceWithTax(OrderLine root) =>
      root.discountedUnitPriceWithTax;

  static OrderLine _setDiscountedUnitPriceWithTax(
    OrderLine root,
    ZfaMoney value,
  ) => root.copyWith(discountedUnitPriceWithTax: value);

  static List<Discount> _getDiscounts(OrderLine root) => root.discounts;

  static OrderLine _setDiscounts(OrderLine root, List<Discount> value) =>
      root.copyWith(discounts: value);

  static Asset? _getFeaturedAsset(OrderLine root) => root.featuredAsset;

  static OrderLine _setFeaturedAsset(OrderLine root, Asset? value) =>
      root.copyWith(featuredAsset: value);

  static List<FulfillmentLine>? _getFulfillmentLines(OrderLine root) =>
      root.fulfillmentLines;

  static OrderLine _setFulfillmentLines(
    OrderLine root,
    List<FulfillmentLine>? value,
  ) => root.copyWith(fulfillmentLines: value);

  static String _getId(OrderLine root) => root.id;

  static OrderLine _setId(OrderLine root, String value) =>
      root.copyWith(id: value);

  static ZfaMoney _getLinePrice(OrderLine root) => root.linePrice;

  static OrderLine _setLinePrice(OrderLine root, ZfaMoney value) =>
      root.copyWith(linePrice: value);

  static ZfaMoney _getLinePriceWithTax(OrderLine root) => root.linePriceWithTax;

  static OrderLine _setLinePriceWithTax(OrderLine root, ZfaMoney value) =>
      root.copyWith(linePriceWithTax: value);

  static ZfaMoney _getLineTax(OrderLine root) => root.lineTax;

  static OrderLine _setLineTax(OrderLine root, ZfaMoney value) =>
      root.copyWith(lineTax: value);

  static Order _getOrder(OrderLine root) => root.order;

  static OrderLine _setOrder(OrderLine root, Order value) =>
      root.copyWith(order: value);

  static int _getOrderPlacedQuantity(OrderLine root) =>
      root.orderPlacedQuantity;

  static OrderLine _setOrderPlacedQuantity(OrderLine root, int value) =>
      root.copyWith(orderPlacedQuantity: value);

  static ProductVariant _getProductVariant(OrderLine root) =>
      root.productVariant;

  static OrderLine _setProductVariant(OrderLine root, ProductVariant value) =>
      root.copyWith(productVariant: value);

  static ZfaMoney _getProratedLinePrice(OrderLine root) =>
      root.proratedLinePrice;

  static OrderLine _setProratedLinePrice(OrderLine root, ZfaMoney value) =>
      root.copyWith(proratedLinePrice: value);

  static ZfaMoney _getProratedLinePriceWithTax(OrderLine root) =>
      root.proratedLinePriceWithTax;

  static OrderLine _setProratedLinePriceWithTax(
    OrderLine root,
    ZfaMoney value,
  ) => root.copyWith(proratedLinePriceWithTax: value);

  static ZfaMoney _getProratedUnitPrice(OrderLine root) =>
      root.proratedUnitPrice;

  static OrderLine _setProratedUnitPrice(OrderLine root, ZfaMoney value) =>
      root.copyWith(proratedUnitPrice: value);

  static ZfaMoney _getProratedUnitPriceWithTax(OrderLine root) =>
      root.proratedUnitPriceWithTax;

  static OrderLine _setProratedUnitPriceWithTax(
    OrderLine root,
    ZfaMoney value,
  ) => root.copyWith(proratedUnitPriceWithTax: value);

  static int _getQuantity(OrderLine root) => root.quantity;

  static OrderLine _setQuantity(OrderLine root, int value) =>
      root.copyWith(quantity: value);

  static List<TaxLine> _getTaxLines(OrderLine root) => root.taxLines;

  static OrderLine _setTaxLines(OrderLine root, List<TaxLine> value) =>
      root.copyWith(taxLines: value);

  static double _getTaxRate(OrderLine root) => root.taxRate;

  static OrderLine _setTaxRate(OrderLine root, double value) =>
      root.copyWith(taxRate: value);

  static ZfaMoney _getUnitPrice(OrderLine root) => root.unitPrice;

  static OrderLine _setUnitPrice(OrderLine root, ZfaMoney value) =>
      root.copyWith(unitPrice: value);

  static ZfaMoney _getUnitPriceChangeSinceAdded(OrderLine root) =>
      root.unitPriceChangeSinceAdded;

  static OrderLine _setUnitPriceChangeSinceAdded(
    OrderLine root,
    ZfaMoney value,
  ) => root.copyWith(unitPriceChangeSinceAdded: value);

  static ZfaMoney _getUnitPriceWithTax(OrderLine root) => root.unitPriceWithTax;

  static OrderLine _setUnitPriceWithTax(OrderLine root, ZfaMoney value) =>
      root.copyWith(unitPriceWithTax: value);

  static ZfaMoney _getUnitPriceWithTaxChangeSinceAdded(OrderLine root) =>
      root.unitPriceWithTaxChangeSinceAdded;

  static OrderLine _setUnitPriceWithTaxChangeSinceAdded(
    OrderLine root,
    ZfaMoney value,
  ) => root.copyWith(unitPriceWithTaxChangeSinceAdded: value);

  static DateTime _getUpdatedAt(OrderLine root) => root.updatedAt;

  static OrderLine _setUpdatedAt(OrderLine root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// The reflection-free descriptor for [OrderLine] (issue #251).
final class _OrderLineDescriptor
    implements
        ZorphySingleKeyDescriptor<OrderLine>,
        ZorphyPatchWireDecodable<OrderLine>,
        ZorphyKeyMapDigestible<OrderLine>,
        ZorphySingleKeyDigestible<OrderLine> {
  const _OrderLineDescriptor._();

  static final List<ZorphyDescriptorField<OrderLine, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<OrderLine, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<OrderLine, Object?>(
      'customFields',
      (entity) => entity.customFields,
      (entity, value) => entity.copyWith(customFields: value),
    )),
    (ZorphyDescriptorField<OrderLine, Object?>(
      'discountedLinePrice',
      (entity) => entity.discountedLinePrice,
      (entity, value) =>
          entity.copyWith(discountedLinePrice: value as ZfaMoney),
    )),
    (ZorphyDescriptorField<OrderLine, Object?>(
      'discountedLinePriceWithTax',
      (entity) => entity.discountedLinePriceWithTax,
      (entity, value) =>
          entity.copyWith(discountedLinePriceWithTax: value as ZfaMoney),
    )),
    (ZorphyDescriptorField<OrderLine, Object?>(
      'discountedUnitPrice',
      (entity) => entity.discountedUnitPrice,
      (entity, value) =>
          entity.copyWith(discountedUnitPrice: value as ZfaMoney),
    )),
    (ZorphyDescriptorField<OrderLine, Object?>(
      'discountedUnitPriceWithTax',
      (entity) => entity.discountedUnitPriceWithTax,
      (entity, value) =>
          entity.copyWith(discountedUnitPriceWithTax: value as ZfaMoney),
    )),
    (ZorphyDescriptorField<OrderLine, Object?>(
      'discounts',
      (entity) => entity.discounts,
      (entity, value) => entity.copyWith(discounts: value as List<Discount>),
    )),
    (ZorphyDescriptorField<OrderLine, Object?>(
      'featuredAsset',
      (entity) => entity.featuredAsset,
      (entity, value) => entity.copyWith(featuredAsset: value as Asset?),
    )),
    (ZorphyDescriptorField<OrderLine, Object?>(
      'fulfillmentLines',
      (entity) => entity.fulfillmentLines,
      (entity, value) =>
          entity.copyWith(fulfillmentLines: value as List<FulfillmentLine>?),
    )),
    (ZorphyDescriptorField<OrderLine, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<OrderLine, Object?>(
      'linePrice',
      (entity) => entity.linePrice,
      (entity, value) => entity.copyWith(linePrice: value as ZfaMoney),
    )),
    (ZorphyDescriptorField<OrderLine, Object?>(
      'linePriceWithTax',
      (entity) => entity.linePriceWithTax,
      (entity, value) => entity.copyWith(linePriceWithTax: value as ZfaMoney),
    )),
    (ZorphyDescriptorField<OrderLine, Object?>(
      'lineTax',
      (entity) => entity.lineTax,
      (entity, value) => entity.copyWith(lineTax: value as ZfaMoney),
    )),
    (ZorphyDescriptorField<OrderLine, Object?>(
      'order',
      (entity) => entity.order,
      (entity, value) => entity.copyWith(order: value as Order),
    )),
    (ZorphyDescriptorField<OrderLine, Object?>(
      'orderPlacedQuantity',
      (entity) => entity.orderPlacedQuantity,
      (entity, value) => entity.copyWith(orderPlacedQuantity: value as int),
    )),
    (ZorphyDescriptorField<OrderLine, Object?>(
      'productVariant',
      (entity) => entity.productVariant,
      (entity, value) =>
          entity.copyWith(productVariant: value as ProductVariant),
    )),
    (ZorphyDescriptorField<OrderLine, Object?>(
      'proratedLinePrice',
      (entity) => entity.proratedLinePrice,
      (entity, value) => entity.copyWith(proratedLinePrice: value as ZfaMoney),
    )),
    (ZorphyDescriptorField<OrderLine, Object?>(
      'proratedLinePriceWithTax',
      (entity) => entity.proratedLinePriceWithTax,
      (entity, value) =>
          entity.copyWith(proratedLinePriceWithTax: value as ZfaMoney),
    )),
    (ZorphyDescriptorField<OrderLine, Object?>(
      'proratedUnitPrice',
      (entity) => entity.proratedUnitPrice,
      (entity, value) => entity.copyWith(proratedUnitPrice: value as ZfaMoney),
    )),
    (ZorphyDescriptorField<OrderLine, Object?>(
      'proratedUnitPriceWithTax',
      (entity) => entity.proratedUnitPriceWithTax,
      (entity, value) =>
          entity.copyWith(proratedUnitPriceWithTax: value as ZfaMoney),
    )),
    (ZorphyDescriptorField<OrderLine, Object?>(
      'quantity',
      (entity) => entity.quantity,
      (entity, value) => entity.copyWith(quantity: value as int),
    )),
    (ZorphyDescriptorField<OrderLine, Object?>(
      'taxLines',
      (entity) => entity.taxLines,
      (entity, value) => entity.copyWith(taxLines: value as List<TaxLine>),
    )),
    (ZorphyDescriptorField<OrderLine, Object?>(
      'taxRate',
      (entity) => entity.taxRate,
      (entity, value) => entity.copyWith(taxRate: value as double),
    )),
    (ZorphyDescriptorField<OrderLine, Object?>(
      'unitPrice',
      (entity) => entity.unitPrice,
      (entity, value) => entity.copyWith(unitPrice: value as ZfaMoney),
    )),
    (ZorphyDescriptorField<OrderLine, Object?>(
      'unitPriceChangeSinceAdded',
      (entity) => entity.unitPriceChangeSinceAdded,
      (entity, value) =>
          entity.copyWith(unitPriceChangeSinceAdded: value as ZfaMoney),
    )),
    (ZorphyDescriptorField<OrderLine, Object?>(
      'unitPriceWithTax',
      (entity) => entity.unitPriceWithTax,
      (entity, value) => entity.copyWith(unitPriceWithTax: value as ZfaMoney),
    )),
    (ZorphyDescriptorField<OrderLine, Object?>(
      'unitPriceWithTaxChangeSinceAdded',
      (entity) => entity.unitPriceWithTaxChangeSinceAdded,
      (entity, value) =>
          entity.copyWith(unitPriceWithTaxChangeSinceAdded: value as ZfaMoney),
    )),
    (ZorphyDescriptorField<OrderLine, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    OrderLine.createdAtPointer,
    OrderLine.customFieldsPointer,
    OrderLine.discountedLinePricePointer,
    OrderLine.discountedLinePriceWithTaxPointer,
    OrderLine.discountedUnitPricePointer,
    OrderLine.discountedUnitPriceWithTaxPointer,
    OrderLine.discountsPointer,
    OrderLine.featuredAssetPointer,
    OrderLine.fulfillmentLinesPointer,
    OrderLine.idPointer,
    OrderLine.linePricePointer,
    OrderLine.linePriceWithTaxPointer,
    OrderLine.lineTaxPointer,
    OrderLine.orderPointer,
    OrderLine.orderPlacedQuantityPointer,
    OrderLine.productVariantPointer,
    OrderLine.proratedLinePricePointer,
    OrderLine.proratedLinePriceWithTaxPointer,
    OrderLine.proratedUnitPricePointer,
    OrderLine.proratedUnitPriceWithTaxPointer,
    OrderLine.quantityPointer,
    OrderLine.taxLinesPointer,
    OrderLine.taxRatePointer,
    OrderLine.unitPricePointer,
    OrderLine.unitPriceChangeSinceAddedPointer,
    OrderLine.unitPriceWithTaxPointer,
    OrderLine.unitPriceWithTaxChangeSinceAddedPointer,
    OrderLine.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    OrderLine.createdAtPointer,
    OrderLine.customFieldsPointer,
    OrderLine.discountedLinePricePointer,
    OrderLine.discountedLinePriceWithTaxPointer,
    OrderLine.discountedUnitPricePointer,
    OrderLine.discountedUnitPriceWithTaxPointer,
    OrderLine.discountsPointer,
    OrderLine.featuredAssetPointer,
    OrderLine.fulfillmentLinesPointer,
    OrderLine.idPointer,
    OrderLine.linePricePointer,
    OrderLine.linePriceWithTaxPointer,
    OrderLine.lineTaxPointer,
    OrderLine.orderPointer,
    OrderLine.orderPlacedQuantityPointer,
    OrderLine.productVariantPointer,
    OrderLine.proratedLinePricePointer,
    OrderLine.proratedLinePriceWithTaxPointer,
    OrderLine.proratedUnitPricePointer,
    OrderLine.proratedUnitPriceWithTaxPointer,
    OrderLine.quantityPointer,
    OrderLine.taxLinesPointer,
    OrderLine.taxRatePointer,
    OrderLine.unitPricePointer,
    OrderLine.unitPriceChangeSinceAddedPointer,
    OrderLine.unitPriceWithTaxPointer,
    OrderLine.unitPriceWithTaxChangeSinceAddedPointer,
    OrderLine.updatedAtPointer,
  ];

  String get typeName {
    return 'OrderLine';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<OrderLine, Object?>> get principalKeyFields {
    return [
      ZorphyDescriptorField<OrderLine, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<OrderLine, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(OrderLine entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(OrderLine entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'OrderLine',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(OrderLine entity) {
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

  Object? keyComponent(OrderLine entity, String field) {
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
          path: OrderLine.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'OrderLine',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<OrderLine, Object?>> get fields {
    return [
      ZorphyDescriptorField<OrderLine, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<OrderLine, Object?>(
        'customFields',
        (entity) => entity.customFields,
        (entity, value) => entity.copyWith(customFields: value),
      ),
      ZorphyDescriptorField<OrderLine, Object?>(
        'discountedLinePrice',
        (entity) => entity.discountedLinePrice,
        (entity, value) =>
            entity.copyWith(discountedLinePrice: value as ZfaMoney),
      ),
      ZorphyDescriptorField<OrderLine, Object?>(
        'discountedLinePriceWithTax',
        (entity) => entity.discountedLinePriceWithTax,
        (entity, value) =>
            entity.copyWith(discountedLinePriceWithTax: value as ZfaMoney),
      ),
      ZorphyDescriptorField<OrderLine, Object?>(
        'discountedUnitPrice',
        (entity) => entity.discountedUnitPrice,
        (entity, value) =>
            entity.copyWith(discountedUnitPrice: value as ZfaMoney),
      ),
      ZorphyDescriptorField<OrderLine, Object?>(
        'discountedUnitPriceWithTax',
        (entity) => entity.discountedUnitPriceWithTax,
        (entity, value) =>
            entity.copyWith(discountedUnitPriceWithTax: value as ZfaMoney),
      ),
      ZorphyDescriptorField<OrderLine, Object?>(
        'discounts',
        (entity) => entity.discounts,
        (entity, value) => entity.copyWith(discounts: value as List<Discount>),
      ),
      ZorphyDescriptorField<OrderLine, Object?>(
        'featuredAsset',
        (entity) => entity.featuredAsset,
        (entity, value) => entity.copyWith(featuredAsset: value as Asset?),
      ),
      ZorphyDescriptorField<OrderLine, Object?>(
        'fulfillmentLines',
        (entity) => entity.fulfillmentLines,
        (entity, value) =>
            entity.copyWith(fulfillmentLines: value as List<FulfillmentLine>?),
      ),
      ZorphyDescriptorField<OrderLine, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<OrderLine, Object?>(
        'linePrice',
        (entity) => entity.linePrice,
        (entity, value) => entity.copyWith(linePrice: value as ZfaMoney),
      ),
      ZorphyDescriptorField<OrderLine, Object?>(
        'linePriceWithTax',
        (entity) => entity.linePriceWithTax,
        (entity, value) => entity.copyWith(linePriceWithTax: value as ZfaMoney),
      ),
      ZorphyDescriptorField<OrderLine, Object?>(
        'lineTax',
        (entity) => entity.lineTax,
        (entity, value) => entity.copyWith(lineTax: value as ZfaMoney),
      ),
      ZorphyDescriptorField<OrderLine, Object?>(
        'order',
        (entity) => entity.order,
        (entity, value) => entity.copyWith(order: value as Order),
      ),
      ZorphyDescriptorField<OrderLine, Object?>(
        'orderPlacedQuantity',
        (entity) => entity.orderPlacedQuantity,
        (entity, value) => entity.copyWith(orderPlacedQuantity: value as int),
      ),
      ZorphyDescriptorField<OrderLine, Object?>(
        'productVariant',
        (entity) => entity.productVariant,
        (entity, value) =>
            entity.copyWith(productVariant: value as ProductVariant),
      ),
      ZorphyDescriptorField<OrderLine, Object?>(
        'proratedLinePrice',
        (entity) => entity.proratedLinePrice,
        (entity, value) =>
            entity.copyWith(proratedLinePrice: value as ZfaMoney),
      ),
      ZorphyDescriptorField<OrderLine, Object?>(
        'proratedLinePriceWithTax',
        (entity) => entity.proratedLinePriceWithTax,
        (entity, value) =>
            entity.copyWith(proratedLinePriceWithTax: value as ZfaMoney),
      ),
      ZorphyDescriptorField<OrderLine, Object?>(
        'proratedUnitPrice',
        (entity) => entity.proratedUnitPrice,
        (entity, value) =>
            entity.copyWith(proratedUnitPrice: value as ZfaMoney),
      ),
      ZorphyDescriptorField<OrderLine, Object?>(
        'proratedUnitPriceWithTax',
        (entity) => entity.proratedUnitPriceWithTax,
        (entity, value) =>
            entity.copyWith(proratedUnitPriceWithTax: value as ZfaMoney),
      ),
      ZorphyDescriptorField<OrderLine, Object?>(
        'quantity',
        (entity) => entity.quantity,
        (entity, value) => entity.copyWith(quantity: value as int),
      ),
      ZorphyDescriptorField<OrderLine, Object?>(
        'taxLines',
        (entity) => entity.taxLines,
        (entity, value) => entity.copyWith(taxLines: value as List<TaxLine>),
      ),
      ZorphyDescriptorField<OrderLine, Object?>(
        'taxRate',
        (entity) => entity.taxRate,
        (entity, value) => entity.copyWith(taxRate: value as double),
      ),
      ZorphyDescriptorField<OrderLine, Object?>(
        'unitPrice',
        (entity) => entity.unitPrice,
        (entity, value) => entity.copyWith(unitPrice: value as ZfaMoney),
      ),
      ZorphyDescriptorField<OrderLine, Object?>(
        'unitPriceChangeSinceAdded',
        (entity) => entity.unitPriceChangeSinceAdded,
        (entity, value) =>
            entity.copyWith(unitPriceChangeSinceAdded: value as ZfaMoney),
      ),
      ZorphyDescriptorField<OrderLine, Object?>(
        'unitPriceWithTax',
        (entity) => entity.unitPriceWithTax,
        (entity, value) => entity.copyWith(unitPriceWithTax: value as ZfaMoney),
      ),
      ZorphyDescriptorField<OrderLine, Object?>(
        'unitPriceWithTaxChangeSinceAdded',
        (entity) => entity.unitPriceWithTaxChangeSinceAdded,
        (entity, value) => entity.copyWith(
          unitPriceWithTaxChangeSinceAdded: value as ZfaMoney,
        ),
      ),
      ZorphyDescriptorField<OrderLine, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  List<ZorphyIndex<OrderLine>> get indexes {
    return const <ZorphyIndex<OrderLine>>[];
  }

  ZorphyPatch<OrderLine> diff(OrderLine previous, OrderLine next) {
    return OrderLinePatch.diff(previous, next);
  }

  OrderLine applyPatch(OrderLine entity, ZorphyPatch<OrderLine> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(OrderLine entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<OrderLine> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return OrderLine.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<OrderLine>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return OrderLinePatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<OrderLine>>>(
          (value) => BoundaryOk<ZorphyPatch<OrderLine>>(value),
          (error) => BoundaryErr<ZorphyPatch<OrderLine>>(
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

  Object principalKeyOf(OrderLine entity) {
    return entity.id;
  }

  ZorphyDescriptorField<OrderLine, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(
    ZorphyPatch<OrderLine> a,
    ZorphyPatch<OrderLine> b,
  ) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<OrderLine> composePatches(
    ZorphyPatch<OrderLine> base,
    ZorphyPatch<OrderLine> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<OrderLine, Object?>? _descriptorByPointer(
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
