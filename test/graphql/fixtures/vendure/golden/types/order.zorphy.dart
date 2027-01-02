// dart format width=80
part of 'order.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class Order
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  Order.fromTrusted({
    required this.active,
    this.billingAddress,
    required this.code,
    required List<String> couponCodes,
    required this.createdAt,
    required this.currencyCode,
    this.customFields,
    this.customer,
    required List<Discount> discounts,
    List<Fulfillment>? fulfillments,
    required this.history,
    required this.id,
    required List<OrderLine> lines,
    this.orderPlacedAt,
    List<Payment>? payments,
    required List<Promotion> promotions,
    required this.shipping,
    this.shippingAddress,
    required List<ShippingLine> shippingLines,
    required this.shippingWithTax,
    required this.state,
    required this.subTotal,
    required this.subTotalWithTax,
    required List<Surcharge> surcharges,
    required List<OrderTaxSummary> taxSummary,
    required this.total,
    required this.totalQuantity,
    required this.totalWithTax,
    required this.type,
    required this.updatedAt,
  }) : couponCodes = List<String>.unmodifiable(couponCodes),
       discounts = List<Discount>.unmodifiable(discounts),
       fulfillments = fulfillments == null
           ? null
           : List<Fulfillment>.unmodifiable(fulfillments),
       lines = List<OrderLine>.unmodifiable(lines),
       payments = payments == null
           ? null
           : List<Payment>.unmodifiable(payments),
       promotions = List<Promotion>.unmodifiable(promotions),
       shippingLines = List<ShippingLine>.unmodifiable(shippingLines),
       surcharges = List<Surcharge>.unmodifiable(surcharges),
       taxSummary = List<OrderTaxSummary>.unmodifiable(taxSummary);

  final bool active;

  final OrderAddress? billingAddress;

  final String code;

  final List<String> couponCodes;

  final DateTime createdAt;

  final CurrencyCode currencyCode;

  final Object? customFields;

  final Customer? customer;

  final List<Discount> discounts;

  final List<Fulfillment>? fulfillments;

  final HistoryEntryList history;

  final String id;

  final List<OrderLine> lines;

  final DateTime? orderPlacedAt;

  final List<Payment>? payments;

  final List<Promotion> promotions;

  final ZfaMoney shipping;

  final OrderAddress? shippingAddress;

  final List<ShippingLine> shippingLines;

  final ZfaMoney shippingWithTax;

  final String state;

  final ZfaMoney subTotal;

  final ZfaMoney subTotalWithTax;

  final List<Surcharge> surcharges;

  final List<OrderTaxSummary> taxSummary;

  final ZfaMoney total;

  final int totalQuantity;

  final ZfaMoney totalWithTax;

  final OrderType type;

  final DateTime updatedAt;

  static const OrderLenses lenses = OrderLenses();

  static const ZorphySingleKeyDescriptor<Order> descriptor =
      _OrderDescriptor._();

  static const String activePointer = '/active';

  static const String billingAddressPointer = '/billingAddress';

  static const String codePointer = '/code';

  static const String couponCodesPointer = '/couponCodes';

  static const String createdAtPointer = '/createdAt';

  static const String currencyCodePointer = '/currencyCode';

  static const String customFieldsPointer = '/customFields';

  static const String customerPointer = '/customer';

  static const String discountsPointer = '/discounts';

  static const String fulfillmentsPointer = '/fulfillments';

  static const String historyPointer = '/history';

  static const String idPointer = '/id';

  static const String linesPointer = '/lines';

  static const String orderPlacedAtPointer = '/orderPlacedAt';

  static const String paymentsPointer = '/payments';

  static const String promotionsPointer = '/promotions';

  static const String shippingPointer = '/shipping';

  static const String shippingAddressPointer = '/shippingAddress';

  static const String shippingLinesPointer = '/shippingLines';

  static const String shippingWithTaxPointer = '/shippingWithTax';

  static const String statePointer = '/state';

  static const String subTotalPointer = '/subTotal';

  static const String subTotalWithTaxPointer = '/subTotalWithTax';

  static const String surchargesPointer = '/surcharges';

  static const String taxSummaryPointer = '/taxSummary';

  static const String totalPointer = '/total';

  static const String totalQuantityPointer = '/totalQuantity';

  static const String totalWithTaxPointer = '/totalWithTax';

  static const String typePointer = '/type';

  static const String updatedAtPointer = '/updatedAt';

  OrderCopyWith get copyWith => _OrderCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Order &&
        this.active == other.active &&
        this.billingAddress == other.billingAddress &&
        this.code == other.code &&
        ZorphyCollections.equals(this.couponCodes, other.couponCodes) &&
        this.createdAt == other.createdAt &&
        this.currencyCode == other.currencyCode &&
        this.customFields == other.customFields &&
        this.customer == other.customer &&
        ZorphyCollections.equals(this.discounts, other.discounts) &&
        ZorphyCollections.equals(this.fulfillments, other.fulfillments) &&
        this.history == other.history &&
        this.id == other.id &&
        ZorphyCollections.equals(this.lines, other.lines) &&
        this.orderPlacedAt == other.orderPlacedAt &&
        ZorphyCollections.equals(this.payments, other.payments) &&
        ZorphyCollections.equals(this.promotions, other.promotions) &&
        this.shipping == other.shipping &&
        this.shippingAddress == other.shippingAddress &&
        ZorphyCollections.equals(this.shippingLines, other.shippingLines) &&
        this.shippingWithTax == other.shippingWithTax &&
        this.state == other.state &&
        this.subTotal == other.subTotal &&
        this.subTotalWithTax == other.subTotalWithTax &&
        ZorphyCollections.equals(this.surcharges, other.surcharges) &&
        ZorphyCollections.equals(this.taxSummary, other.taxSummary) &&
        this.total == other.total &&
        this.totalQuantity == other.totalQuantity &&
        this.totalWithTax == other.totalWithTax &&
        this.type == other.type &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([
    active,
    billingAddress,
    code,
    ZorphyCollections.hash(couponCodes),
    createdAt,
    currencyCode,
    customFields,
    customer,
    ZorphyCollections.hash(discounts),
    ZorphyCollections.hash(fulfillments),
    history,
    id,
    ZorphyCollections.hash(lines),
    orderPlacedAt,
    ZorphyCollections.hash(payments),
    ZorphyCollections.hash(promotions),
    shipping,
    shippingAddress,
    ZorphyCollections.hash(shippingLines),
    shippingWithTax,
    state,
    subTotal,
    subTotalWithTax,
    ZorphyCollections.hash(surcharges),
    ZorphyCollections.hash(taxSummary),
    total,
    totalQuantity,
    totalWithTax,
    type,
    updatedAt,
  ]);

  @override
  String toString() =>
      'Order(active: ${active}, billingAddress: ${billingAddress}, code: ${code}, couponCodes: ${couponCodes}, createdAt: ${createdAt}, currencyCode: ${currencyCode}, customFields: ${customFields}, customer: ${customer}, discounts: ${discounts}, fulfillments: ${fulfillments}, history: ${history}, id: ${id}, lines: ${lines}, orderPlacedAt: ${orderPlacedAt}, payments: ${payments}, promotions: ${promotions}, shipping: ${shipping}, shippingAddress: ${shippingAddress}, shippingLines: ${shippingLines}, shippingWithTax: ${shippingWithTax}, state: ${state}, subTotal: ${subTotal}, subTotalWithTax: ${subTotalWithTax}, surcharges: ${surcharges}, taxSummary: ${taxSummary}, total: ${total}, totalQuantity: ${totalQuantity}, totalWithTax: ${totalWithTax}, type: ${type}, updatedAt: ${updatedAt})';

  String get principalKey => id;

  static ZorphyBoundaryResult<Order> fromWire(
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
      return BoundaryErr<Order>(
        targetType: 'Order',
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
          'billingAddress',
          'code',
          'couponCodes',
          'createdAt',
          'currencyCode',
          'customFields',
          'customer',
          'discounts',
          'fulfillments',
          'history',
          'id',
          'lines',
          'orderPlacedAt',
          'payments',
          'promotions',
          'shipping',
          'shippingAddress',
          'shippingLines',
          'shippingWithTax',
          'state',
          'subTotal',
          'subTotalWithTax',
          'surcharges',
          'taxSummary',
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
    final bool? _active = _boundaryAs<bool>(
      raw_active,
      activePointer,
      violations,
    );
    final Object? raw_billingAddress = rawMap['billingAddress'];
    OrderAddress? _billingAddress;
    if (raw_billingAddress != null) {
      final map_billingAddress = _boundaryObject(
        raw_billingAddress,
        billingAddressPointer,
        violations,
      );
      if (map_billingAddress != null) {
        OrderAddress.fromWire(
          map_billingAddress,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _billingAddress = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, billingAddressPointer),
          ),
        );
      }
    }
    final Object? raw_code = rawMap['code'];
    final String? _code = _boundaryAs<String>(
      raw_code,
      codePointer,
      violations,
    );
    final Object? raw_couponCodes = rawMap['couponCodes'];
    List<String>? _couponCodes;
    final list_couponCodes = _boundaryList(
      raw_couponCodes,
      couponCodesPointer,
      violations,
    );
    if (list_couponCodes != null) {
      final decoded_couponCodes = <String>[];
      for (var i = 0; i < list_couponCodes.length; i++) {
        final path_couponCodes = couponCodesPointer + '[$i]';
        final element_couponCodes = _boundaryAs<String>(
          list_couponCodes[i],
          path_couponCodes,
          violations,
        );
        if (element_couponCodes != null) {
          decoded_couponCodes.add(element_couponCodes);
        }
      }
      _couponCodes = decoded_couponCodes;
    }
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_currencyCode = rawMap['currencyCode'];
    final CurrencyCode? _currencyCode = _boundaryEnumFromWire<CurrencyCode>(
      CurrencyCode.values,
      raw_currencyCode,
      (v) => CurrencyCode.fromWire(v),
      currencyCodePointer,
      violations,
      mode: mode,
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
    final Object? raw_customer = rawMap['customer'];
    Customer? _customer;
    if (raw_customer != null) {
      final map_customer = _boundaryObject(
        raw_customer,
        customerPointer,
        violations,
      );
      if (map_customer != null) {
        Customer.fromWire(
          map_customer,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _customer = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, customerPointer),
          ),
        );
      }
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
    final Object? raw_fulfillments = rawMap['fulfillments'];
    List<Fulfillment>? _fulfillments;
    if (raw_fulfillments != null) {
      final list_fulfillments = _boundaryList(
        raw_fulfillments,
        fulfillmentsPointer,
        violations,
      );
      if (list_fulfillments != null) {
        final decoded_fulfillments = <Fulfillment>[];
        for (var i = 0; i < list_fulfillments.length; i++) {
          final path_fulfillments = fulfillmentsPointer + '[$i]';
          final element_fulfillments = _boundaryObject(
            list_fulfillments[i],
            path_fulfillments,
            violations,
          );
          if (element_fulfillments != null) {
            Fulfillment.fromWire(
              element_fulfillments,
              mode: mode,
              depth: depth + 1,
              maxDepth: maxDepth,
            ).fold(
              (value) => decoded_fulfillments.add(value),
              (error) => violations.addAll(
                _boundaryPrefix(error.violations, path_fulfillments),
              ),
            );
          }
        }
        _fulfillments = decoded_fulfillments;
      }
    }
    final Object? raw_history = rawMap['history'];
    HistoryEntryList? _history;
    final map_history = _boundaryObject(
      raw_history,
      historyPointer,
      violations,
    );
    if (map_history != null) {
      HistoryEntryList.fromWire(
        map_history,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _history = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, historyPointer),
        ),
      );
    }
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_lines = rawMap['lines'];
    List<OrderLine>? _lines;
    final list_lines = _boundaryList(raw_lines, linesPointer, violations);
    if (list_lines != null) {
      final decoded_lines = <OrderLine>[];
      for (var i = 0; i < list_lines.length; i++) {
        final path_lines = linesPointer + '[$i]';
        final element_lines = _boundaryObject(
          list_lines[i],
          path_lines,
          violations,
        );
        if (element_lines != null) {
          OrderLine.fromWire(
            element_lines,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_lines.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_lines),
            ),
          );
        }
      }
      _lines = decoded_lines;
    }
    final Object? raw_orderPlacedAt = rawMap['orderPlacedAt'];
    DateTime? _orderPlacedAt;
    if (raw_orderPlacedAt != null) {
      _orderPlacedAt = _boundaryDateTime(
        raw_orderPlacedAt,
        orderPlacedAtPointer,
        violations,
      );
    }
    final Object? raw_payments = rawMap['payments'];
    List<Payment>? _payments;
    if (raw_payments != null) {
      final list_payments = _boundaryList(
        raw_payments,
        paymentsPointer,
        violations,
      );
      if (list_payments != null) {
        final decoded_payments = <Payment>[];
        for (var i = 0; i < list_payments.length; i++) {
          final path_payments = paymentsPointer + '[$i]';
          final element_payments = _boundaryObject(
            list_payments[i],
            path_payments,
            violations,
          );
          if (element_payments != null) {
            Payment.fromWire(
              element_payments,
              mode: mode,
              depth: depth + 1,
              maxDepth: maxDepth,
            ).fold(
              (value) => decoded_payments.add(value),
              (error) => violations.addAll(
                _boundaryPrefix(error.violations, path_payments),
              ),
            );
          }
        }
        _payments = decoded_payments;
      }
    }
    final Object? raw_promotions = rawMap['promotions'];
    List<Promotion>? _promotions;
    final list_promotions = _boundaryList(
      raw_promotions,
      promotionsPointer,
      violations,
    );
    if (list_promotions != null) {
      final decoded_promotions = <Promotion>[];
      for (var i = 0; i < list_promotions.length; i++) {
        final path_promotions = promotionsPointer + '[$i]';
        final element_promotions = _boundaryObject(
          list_promotions[i],
          path_promotions,
          violations,
        );
        if (element_promotions != null) {
          Promotion.fromWire(
            element_promotions,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_promotions.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_promotions),
            ),
          );
        }
      }
      _promotions = decoded_promotions;
    }
    final Object? raw_shipping = rawMap['shipping'];
    ZfaMoney? _shipping;
    final map_shipping = _boundaryObject(
      raw_shipping,
      shippingPointer,
      violations,
    );
    if (map_shipping != null) {
      ZfaMoney.fromWire(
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
    final Object? raw_shippingAddress = rawMap['shippingAddress'];
    OrderAddress? _shippingAddress;
    if (raw_shippingAddress != null) {
      final map_shippingAddress = _boundaryObject(
        raw_shippingAddress,
        shippingAddressPointer,
        violations,
      );
      if (map_shippingAddress != null) {
        OrderAddress.fromWire(
          map_shippingAddress,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _shippingAddress = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, shippingAddressPointer),
          ),
        );
      }
    }
    final Object? raw_shippingLines = rawMap['shippingLines'];
    List<ShippingLine>? _shippingLines;
    final list_shippingLines = _boundaryList(
      raw_shippingLines,
      shippingLinesPointer,
      violations,
    );
    if (list_shippingLines != null) {
      final decoded_shippingLines = <ShippingLine>[];
      for (var i = 0; i < list_shippingLines.length; i++) {
        final path_shippingLines = shippingLinesPointer + '[$i]';
        final element_shippingLines = _boundaryObject(
          list_shippingLines[i],
          path_shippingLines,
          violations,
        );
        if (element_shippingLines != null) {
          ShippingLine.fromWire(
            element_shippingLines,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_shippingLines.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_shippingLines),
            ),
          );
        }
      }
      _shippingLines = decoded_shippingLines;
    }
    final Object? raw_shippingWithTax = rawMap['shippingWithTax'];
    ZfaMoney? _shippingWithTax;
    final map_shippingWithTax = _boundaryObject(
      raw_shippingWithTax,
      shippingWithTaxPointer,
      violations,
    );
    if (map_shippingWithTax != null) {
      ZfaMoney.fromWire(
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
    final Object? raw_state = rawMap['state'];
    final String? _state = _boundaryAs<String>(
      raw_state,
      statePointer,
      violations,
    );
    final Object? raw_subTotal = rawMap['subTotal'];
    ZfaMoney? _subTotal;
    final map_subTotal = _boundaryObject(
      raw_subTotal,
      subTotalPointer,
      violations,
    );
    if (map_subTotal != null) {
      ZfaMoney.fromWire(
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
    final Object? raw_subTotalWithTax = rawMap['subTotalWithTax'];
    ZfaMoney? _subTotalWithTax;
    final map_subTotalWithTax = _boundaryObject(
      raw_subTotalWithTax,
      subTotalWithTaxPointer,
      violations,
    );
    if (map_subTotalWithTax != null) {
      ZfaMoney.fromWire(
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
    final Object? raw_surcharges = rawMap['surcharges'];
    List<Surcharge>? _surcharges;
    final list_surcharges = _boundaryList(
      raw_surcharges,
      surchargesPointer,
      violations,
    );
    if (list_surcharges != null) {
      final decoded_surcharges = <Surcharge>[];
      for (var i = 0; i < list_surcharges.length; i++) {
        final path_surcharges = surchargesPointer + '[$i]';
        final element_surcharges = _boundaryObject(
          list_surcharges[i],
          path_surcharges,
          violations,
        );
        if (element_surcharges != null) {
          Surcharge.fromWire(
            element_surcharges,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_surcharges.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_surcharges),
            ),
          );
        }
      }
      _surcharges = decoded_surcharges;
    }
    final Object? raw_taxSummary = rawMap['taxSummary'];
    List<OrderTaxSummary>? _taxSummary;
    final list_taxSummary = _boundaryList(
      raw_taxSummary,
      taxSummaryPointer,
      violations,
    );
    if (list_taxSummary != null) {
      final decoded_taxSummary = <OrderTaxSummary>[];
      for (var i = 0; i < list_taxSummary.length; i++) {
        final path_taxSummary = taxSummaryPointer + '[$i]';
        final element_taxSummary = _boundaryObject(
          list_taxSummary[i],
          path_taxSummary,
          violations,
        );
        if (element_taxSummary != null) {
          OrderTaxSummary.fromWire(
            element_taxSummary,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_taxSummary.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_taxSummary),
            ),
          );
        }
      }
      _taxSummary = decoded_taxSummary;
    }
    final Object? raw_total = rawMap['total'];
    ZfaMoney? _total;
    final map_total = _boundaryObject(raw_total, totalPointer, violations);
    if (map_total != null) {
      ZfaMoney.fromWire(
        map_total,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _total = value;
        },
        (error) =>
            violations.addAll(_boundaryPrefix(error.violations, totalPointer)),
      );
    }
    final Object? raw_totalQuantity = rawMap['totalQuantity'];
    final int? _totalQuantity = _boundaryAs<int>(
      raw_totalQuantity,
      totalQuantityPointer,
      violations,
    );
    final Object? raw_totalWithTax = rawMap['totalWithTax'];
    ZfaMoney? _totalWithTax;
    final map_totalWithTax = _boundaryObject(
      raw_totalWithTax,
      totalWithTaxPointer,
      violations,
    );
    if (map_totalWithTax != null) {
      ZfaMoney.fromWire(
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
    final Object? raw_type = rawMap['type'];
    final OrderType? _type = _boundaryEnumFromWire<OrderType>(
      OrderType.values,
      raw_type,
      (v) => OrderType.fromWire(v),
      typePointer,
      violations,
      mode: mode,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<Order>(targetType: 'Order', violations: violations);
    }
    return BoundaryOk<Order>(
      Order.fromTrusted(
        active: _active!,
        billingAddress: _billingAddress,
        code: _code!,
        couponCodes: _couponCodes!,
        createdAt: _createdAt!,
        currencyCode: _currencyCode!,
        customFields: _customFields,
        customer: _customer,
        discounts: _discounts!,
        fulfillments: _fulfillments,
        history: _history!,
        id: _id!,
        lines: _lines!,
        orderPlacedAt: _orderPlacedAt,
        payments: _payments,
        promotions: _promotions!,
        shipping: _shipping!,
        shippingAddress: _shippingAddress,
        shippingLines: _shippingLines!,
        shippingWithTax: _shippingWithTax!,
        state: _state!,
        subTotal: _subTotal!,
        subTotalWithTax: _subTotalWithTax!,
        surcharges: _surcharges!,
        taxSummary: _taxSummary!,
        total: _total!,
        totalQuantity: _totalQuantity!,
        totalWithTax: _totalWithTax!,
        type: _type!,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding Order',
      );
    }
    final map = <String, Object?>{};
    map['active'] = this.active;
    final _billingAddress = this.billingAddress;
    if (_billingAddress != null) {
      map['billingAddress'] = _billingAddress.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    map['code'] = this.code;
    map['couponCodes'] = this.couponCodes;
    map['createdAt'] = this.createdAt.toIso8601String();
    map['currencyCode'] = this.currencyCode.toWire();
    final _customFields = this.customFields;
    if (_customFields != null) {
      map['customFields'] = _customFields;
    }
    final _customer = this.customer;
    if (_customer != null) {
      map['customer'] = _customer.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    map['discounts'] = this.discounts
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    final _fulfillments = this.fulfillments;
    if (_fulfillments != null) {
      map['fulfillments'] = _fulfillments
          .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
          .toList();
    }
    map['history'] = this.history.toWire(depth: depth + 1, maxDepth: maxDepth);
    map['id'] = this.id;
    map['lines'] = this.lines
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    final _orderPlacedAt = this.orderPlacedAt;
    if (_orderPlacedAt != null) {
      map['orderPlacedAt'] = _orderPlacedAt.toIso8601String();
    }
    final _payments = this.payments;
    if (_payments != null) {
      map['payments'] = _payments
          .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
          .toList();
    }
    map['promotions'] = this.promotions
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['shipping'] = this.shipping.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    final _shippingAddress = this.shippingAddress;
    if (_shippingAddress != null) {
      map['shippingAddress'] = _shippingAddress.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    map['shippingLines'] = this.shippingLines
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['shippingWithTax'] = this.shippingWithTax.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    map['state'] = this.state;
    map['subTotal'] = this.subTotal.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    map['subTotalWithTax'] = this.subTotalWithTax.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    map['surcharges'] = this.surcharges
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['taxSummary'] = this.taxSummary
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['total'] = this.total.toWire(depth: depth + 1, maxDepth: maxDepth);
    map['totalQuantity'] = this.totalQuantity;
    map['totalWithTax'] = this.totalWithTax.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    map['type'] = this.type.toWire();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<Order> fromJson(Map<String, dynamic> json) {
    return Order.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [Order].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<Order, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      activePointer => ZorphyLens<Order, Object?>(
        path: activePointer,
        get: (root) => root.active,
        set: (root, value) => root.copyWith(active: value as bool),
      ),
      billingAddressPointer => ZorphyLens<Order, Object?>(
        path: billingAddressPointer,
        get: (root) => root.billingAddress,
        set: (root, value) =>
            root.copyWith(billingAddress: value as OrderAddress?),
      ),
      codePointer => ZorphyLens<Order, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as String),
      ),
      couponCodesPointer => ZorphyLens<Order, Object?>(
        path: couponCodesPointer,
        get: (root) => root.couponCodes,
        set: (root, value) => root.copyWith(couponCodes: value as List<String>),
      ),
      createdAtPointer => ZorphyLens<Order, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      currencyCodePointer => ZorphyLens<Order, Object?>(
        path: currencyCodePointer,
        get: (root) => root.currencyCode,
        set: (root, value) =>
            root.copyWith(currencyCode: value as CurrencyCode),
      ),
      customFieldsPointer => ZorphyLens<Order, Object?>(
        path: customFieldsPointer,
        get: (root) => root.customFields,
        set: (root, value) => root.copyWith(customFields: value),
      ),
      customerPointer => ZorphyLens<Order, Object?>(
        path: customerPointer,
        get: (root) => root.customer,
        set: (root, value) => root.copyWith(customer: value as Customer?),
      ),
      discountsPointer => ZorphyLens<Order, Object?>(
        path: discountsPointer,
        get: (root) => root.discounts,
        set: (root, value) => root.copyWith(discounts: value as List<Discount>),
      ),
      fulfillmentsPointer => ZorphyLens<Order, Object?>(
        path: fulfillmentsPointer,
        get: (root) => root.fulfillments,
        set: (root, value) =>
            root.copyWith(fulfillments: value as List<Fulfillment>?),
      ),
      historyPointer => ZorphyLens<Order, Object?>(
        path: historyPointer,
        get: (root) => root.history,
        set: (root, value) => root.copyWith(history: value as HistoryEntryList),
      ),
      idPointer => ZorphyLens<Order, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      linesPointer => ZorphyLens<Order, Object?>(
        path: linesPointer,
        get: (root) => root.lines,
        set: (root, value) => root.copyWith(lines: value as List<OrderLine>),
      ),
      orderPlacedAtPointer => ZorphyLens<Order, Object?>(
        path: orderPlacedAtPointer,
        get: (root) => root.orderPlacedAt,
        set: (root, value) => root.copyWith(orderPlacedAt: value as DateTime?),
      ),
      paymentsPointer => ZorphyLens<Order, Object?>(
        path: paymentsPointer,
        get: (root) => root.payments,
        set: (root, value) => root.copyWith(payments: value as List<Payment>?),
      ),
      promotionsPointer => ZorphyLens<Order, Object?>(
        path: promotionsPointer,
        get: (root) => root.promotions,
        set: (root, value) =>
            root.copyWith(promotions: value as List<Promotion>),
      ),
      shippingPointer => ZorphyLens<Order, Object?>(
        path: shippingPointer,
        get: (root) => root.shipping,
        set: (root, value) => root.copyWith(shipping: value as ZfaMoney),
      ),
      shippingAddressPointer => ZorphyLens<Order, Object?>(
        path: shippingAddressPointer,
        get: (root) => root.shippingAddress,
        set: (root, value) =>
            root.copyWith(shippingAddress: value as OrderAddress?),
      ),
      shippingLinesPointer => ZorphyLens<Order, Object?>(
        path: shippingLinesPointer,
        get: (root) => root.shippingLines,
        set: (root, value) =>
            root.copyWith(shippingLines: value as List<ShippingLine>),
      ),
      shippingWithTaxPointer => ZorphyLens<Order, Object?>(
        path: shippingWithTaxPointer,
        get: (root) => root.shippingWithTax,
        set: (root, value) => root.copyWith(shippingWithTax: value as ZfaMoney),
      ),
      statePointer => ZorphyLens<Order, Object?>(
        path: statePointer,
        get: (root) => root.state,
        set: (root, value) => root.copyWith(state: value as String),
      ),
      subTotalPointer => ZorphyLens<Order, Object?>(
        path: subTotalPointer,
        get: (root) => root.subTotal,
        set: (root, value) => root.copyWith(subTotal: value as ZfaMoney),
      ),
      subTotalWithTaxPointer => ZorphyLens<Order, Object?>(
        path: subTotalWithTaxPointer,
        get: (root) => root.subTotalWithTax,
        set: (root, value) => root.copyWith(subTotalWithTax: value as ZfaMoney),
      ),
      surchargesPointer => ZorphyLens<Order, Object?>(
        path: surchargesPointer,
        get: (root) => root.surcharges,
        set: (root, value) =>
            root.copyWith(surcharges: value as List<Surcharge>),
      ),
      taxSummaryPointer => ZorphyLens<Order, Object?>(
        path: taxSummaryPointer,
        get: (root) => root.taxSummary,
        set: (root, value) =>
            root.copyWith(taxSummary: value as List<OrderTaxSummary>),
      ),
      totalPointer => ZorphyLens<Order, Object?>(
        path: totalPointer,
        get: (root) => root.total,
        set: (root, value) => root.copyWith(total: value as ZfaMoney),
      ),
      totalQuantityPointer => ZorphyLens<Order, Object?>(
        path: totalQuantityPointer,
        get: (root) => root.totalQuantity,
        set: (root, value) => root.copyWith(totalQuantity: value as int),
      ),
      totalWithTaxPointer => ZorphyLens<Order, Object?>(
        path: totalWithTaxPointer,
        get: (root) => root.totalWithTax,
        set: (root, value) => root.copyWith(totalWithTax: value as ZfaMoney),
      ),
      typePointer => ZorphyLens<Order, Object?>(
        path: typePointer,
        get: (root) => root.type,
        set: (root, value) => root.copyWith(type: value as OrderType),
      ),
      updatedAtPointer => ZorphyLens<Order, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class OrderCopyWith {
  Order call({
    bool? active,
    Object? billingAddress = _sentinel,
    String? code,
    List<String>? couponCodes,
    DateTime? createdAt,
    CurrencyCode? currencyCode,
    Object? customFields = _sentinel,
    Object? customer = _sentinel,
    List<Discount>? discounts,
    Object? fulfillments = _sentinel,
    HistoryEntryList? history,
    String? id,
    List<OrderLine>? lines,
    Object? orderPlacedAt = _sentinel,
    Object? payments = _sentinel,
    List<Promotion>? promotions,
    ZfaMoney? shipping,
    Object? shippingAddress = _sentinel,
    List<ShippingLine>? shippingLines,
    ZfaMoney? shippingWithTax,
    String? state,
    ZfaMoney? subTotal,
    ZfaMoney? subTotalWithTax,
    List<Surcharge>? surcharges,
    List<OrderTaxSummary>? taxSummary,
    ZfaMoney? total,
    int? totalQuantity,
    ZfaMoney? totalWithTax,
    OrderType? type,
    DateTime? updatedAt,
  });
}

final class _OrderCopyWith implements OrderCopyWith {
  const _OrderCopyWith(this._value);

  final Order _value;

  @override
  Order call({
    Object? active,
    Object? billingAddress = _sentinel,
    Object? code,
    Object? couponCodes,
    Object? createdAt,
    Object? currencyCode,
    Object? customFields = _sentinel,
    Object? customer = _sentinel,
    Object? discounts,
    Object? fulfillments = _sentinel,
    Object? history,
    Object? id,
    Object? lines,
    Object? orderPlacedAt = _sentinel,
    Object? payments = _sentinel,
    Object? promotions,
    Object? shipping,
    Object? shippingAddress = _sentinel,
    Object? shippingLines,
    Object? shippingWithTax,
    Object? state,
    Object? subTotal,
    Object? subTotalWithTax,
    Object? surcharges,
    Object? taxSummary,
    Object? total,
    Object? totalQuantity,
    Object? totalWithTax,
    Object? type,
    Object? updatedAt,
  }) {
    _value;
    return Order.fromTrusted(
      active: active == null ? _value.active : active as bool,
      billingAddress: _zorphyCopyWithIdentical(billingAddress, _sentinel)
          ? _value.billingAddress
          : billingAddress as OrderAddress?,
      code: code == null ? _value.code : code as String,
      couponCodes: couponCodes == null
          ? _value.couponCodes
          : couponCodes as List<String>,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      currencyCode: currencyCode == null
          ? _value.currencyCode
          : currencyCode as CurrencyCode,
      customFields: _zorphyCopyWithIdentical(customFields, _sentinel)
          ? _value.customFields
          : customFields,
      customer: _zorphyCopyWithIdentical(customer, _sentinel)
          ? _value.customer
          : customer as Customer?,
      discounts: discounts == null
          ? _value.discounts
          : discounts as List<Discount>,
      fulfillments: _zorphyCopyWithIdentical(fulfillments, _sentinel)
          ? _value.fulfillments
          : fulfillments as List<Fulfillment>?,
      history: history == null ? _value.history : history as HistoryEntryList,
      id: id == null ? _value.id : id as String,
      lines: lines == null ? _value.lines : lines as List<OrderLine>,
      orderPlacedAt: _zorphyCopyWithIdentical(orderPlacedAt, _sentinel)
          ? _value.orderPlacedAt
          : orderPlacedAt as DateTime?,
      payments: _zorphyCopyWithIdentical(payments, _sentinel)
          ? _value.payments
          : payments as List<Payment>?,
      promotions: promotions == null
          ? _value.promotions
          : promotions as List<Promotion>,
      shipping: shipping == null ? _value.shipping : shipping as ZfaMoney,
      shippingAddress: _zorphyCopyWithIdentical(shippingAddress, _sentinel)
          ? _value.shippingAddress
          : shippingAddress as OrderAddress?,
      shippingLines: shippingLines == null
          ? _value.shippingLines
          : shippingLines as List<ShippingLine>,
      shippingWithTax: shippingWithTax == null
          ? _value.shippingWithTax
          : shippingWithTax as ZfaMoney,
      state: state == null ? _value.state : state as String,
      subTotal: subTotal == null ? _value.subTotal : subTotal as ZfaMoney,
      subTotalWithTax: subTotalWithTax == null
          ? _value.subTotalWithTax
          : subTotalWithTax as ZfaMoney,
      surcharges: surcharges == null
          ? _value.surcharges
          : surcharges as List<Surcharge>,
      taxSummary: taxSummary == null
          ? _value.taxSummary
          : taxSummary as List<OrderTaxSummary>,
      total: total == null ? _value.total : total as ZfaMoney,
      totalQuantity: totalQuantity == null
          ? _value.totalQuantity
          : totalQuantity as int,
      totalWithTax: totalWithTax == null
          ? _value.totalWithTax
          : totalWithTax as ZfaMoney,
      type: type == null ? _value.type : type as OrderType,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

final class OrderPatch implements ZorphyPatch<Order> {
  OrderPatch({
    PatchValue<bool> active = const PatchValue.unchanged(),
    PatchValue<OrderAddress?> billingAddress = const PatchValue.unchanged(),
    PatchValue<String> code = const PatchValue.unchanged(),
    PatchValue<List<String>> couponCodes = const PatchValue.unchanged(),
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<CurrencyCode> currencyCode = const PatchValue.unchanged(),
    PatchValue<Object?> customFields = const PatchValue.unchanged(),
    PatchValue<Customer?> customer = const PatchValue.unchanged(),
    PatchValue<List<Discount>> discounts = const PatchValue.unchanged(),
    PatchValue<List<Fulfillment>?> fulfillments = const PatchValue.unchanged(),
    PatchValue<HistoryEntryList> history = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<List<OrderLine>> lines = const PatchValue.unchanged(),
    PatchValue<DateTime?> orderPlacedAt = const PatchValue.unchanged(),
    PatchValue<List<Payment>?> payments = const PatchValue.unchanged(),
    PatchValue<List<Promotion>> promotions = const PatchValue.unchanged(),
    PatchValue<ZfaMoney> shipping = const PatchValue.unchanged(),
    PatchValue<OrderAddress?> shippingAddress = const PatchValue.unchanged(),
    PatchValue<List<ShippingLine>> shippingLines = const PatchValue.unchanged(),
    PatchValue<ZfaMoney> shippingWithTax = const PatchValue.unchanged(),
    PatchValue<String> state = const PatchValue.unchanged(),
    PatchValue<ZfaMoney> subTotal = const PatchValue.unchanged(),
    PatchValue<ZfaMoney> subTotalWithTax = const PatchValue.unchanged(),
    PatchValue<List<Surcharge>> surcharges = const PatchValue.unchanged(),
    PatchValue<List<OrderTaxSummary>> taxSummary = const PatchValue.unchanged(),
    PatchValue<ZfaMoney> total = const PatchValue.unchanged(),
    PatchValue<int> totalQuantity = const PatchValue.unchanged(),
    PatchValue<ZfaMoney> totalWithTax = const PatchValue.unchanged(),
    PatchValue<OrderType> type = const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
  }) : active = active,
       billingAddress = billingAddress,
       code = code,
       couponCodes = couponCodes,
       createdAt = createdAt,
       currencyCode = currencyCode,
       customFields = customFields,
       customer = customer,
       discounts = discounts,
       fulfillments = fulfillments,
       history = history,
       id = id,
       lines = lines,
       orderPlacedAt = orderPlacedAt,
       payments = payments,
       promotions = promotions,
       shipping = shipping,
       shippingAddress = shippingAddress,
       shippingLines = shippingLines,
       shippingWithTax = shippingWithTax,
       state = state,
       subTotal = subTotal,
       subTotalWithTax = subTotalWithTax,
       surcharges = surcharges,
       taxSummary = taxSummary,
       total = total,
       totalQuantity = totalQuantity,
       totalWithTax = totalWithTax,
       type = type,
       updatedAt = updatedAt;

  final PatchValue<bool> active;

  final PatchValue<OrderAddress?> billingAddress;

  final PatchValue<String> code;

  final PatchValue<List<String>> couponCodes;

  final PatchValue<DateTime> createdAt;

  final PatchValue<CurrencyCode> currencyCode;

  final PatchValue<Object?> customFields;

  final PatchValue<Customer?> customer;

  final PatchValue<List<Discount>> discounts;

  final PatchValue<List<Fulfillment>?> fulfillments;

  final PatchValue<HistoryEntryList> history;

  final PatchValue<String> id;

  final PatchValue<List<OrderLine>> lines;

  final PatchValue<DateTime?> orderPlacedAt;

  final PatchValue<List<Payment>?> payments;

  final PatchValue<List<Promotion>> promotions;

  final PatchValue<ZfaMoney> shipping;

  final PatchValue<OrderAddress?> shippingAddress;

  final PatchValue<List<ShippingLine>> shippingLines;

  final PatchValue<ZfaMoney> shippingWithTax;

  final PatchValue<String> state;

  final PatchValue<ZfaMoney> subTotal;

  final PatchValue<ZfaMoney> subTotalWithTax;

  final PatchValue<List<Surcharge>> surcharges;

  final PatchValue<List<OrderTaxSummary>> taxSummary;

  final PatchValue<ZfaMoney> total;

  final PatchValue<int> totalQuantity;

  final PatchValue<ZfaMoney> totalWithTax;

  final PatchValue<OrderType> type;

  final PatchValue<DateTime> updatedAt;

  OrderPatch withActive(bool value) {
    return OrderPatch(
      active: PatchValue.set(value),
      billingAddress: this.billingAddress,
      code: this.code,
      couponCodes: this.couponCodes,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      customer: this.customer,
      discounts: this.discounts,
      fulfillments: this.fulfillments,
      history: this.history,
      id: this.id,
      lines: this.lines,
      orderPlacedAt: this.orderPlacedAt,
      payments: this.payments,
      promotions: this.promotions,
      shipping: this.shipping,
      shippingAddress: this.shippingAddress,
      shippingLines: this.shippingLines,
      shippingWithTax: this.shippingWithTax,
      state: this.state,
      subTotal: this.subTotal,
      subTotalWithTax: this.subTotalWithTax,
      surcharges: this.surcharges,
      taxSummary: this.taxSummary,
      total: this.total,
      totalQuantity: this.totalQuantity,
      totalWithTax: this.totalWithTax,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  OrderPatch withBillingAddress(OrderAddress? value) {
    return OrderPatch(
      active: this.active,
      billingAddress: PatchValue.set(value),
      code: this.code,
      couponCodes: this.couponCodes,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      customer: this.customer,
      discounts: this.discounts,
      fulfillments: this.fulfillments,
      history: this.history,
      id: this.id,
      lines: this.lines,
      orderPlacedAt: this.orderPlacedAt,
      payments: this.payments,
      promotions: this.promotions,
      shipping: this.shipping,
      shippingAddress: this.shippingAddress,
      shippingLines: this.shippingLines,
      shippingWithTax: this.shippingWithTax,
      state: this.state,
      subTotal: this.subTotal,
      subTotalWithTax: this.subTotalWithTax,
      surcharges: this.surcharges,
      taxSummary: this.taxSummary,
      total: this.total,
      totalQuantity: this.totalQuantity,
      totalWithTax: this.totalWithTax,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  OrderPatch withCode(String value) {
    return OrderPatch(
      active: this.active,
      billingAddress: this.billingAddress,
      code: PatchValue.set(value),
      couponCodes: this.couponCodes,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      customer: this.customer,
      discounts: this.discounts,
      fulfillments: this.fulfillments,
      history: this.history,
      id: this.id,
      lines: this.lines,
      orderPlacedAt: this.orderPlacedAt,
      payments: this.payments,
      promotions: this.promotions,
      shipping: this.shipping,
      shippingAddress: this.shippingAddress,
      shippingLines: this.shippingLines,
      shippingWithTax: this.shippingWithTax,
      state: this.state,
      subTotal: this.subTotal,
      subTotalWithTax: this.subTotalWithTax,
      surcharges: this.surcharges,
      taxSummary: this.taxSummary,
      total: this.total,
      totalQuantity: this.totalQuantity,
      totalWithTax: this.totalWithTax,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  OrderPatch withCouponCodes(List<String> value) {
    return OrderPatch(
      active: this.active,
      billingAddress: this.billingAddress,
      code: this.code,
      couponCodes: PatchValue.set(value),
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      customer: this.customer,
      discounts: this.discounts,
      fulfillments: this.fulfillments,
      history: this.history,
      id: this.id,
      lines: this.lines,
      orderPlacedAt: this.orderPlacedAt,
      payments: this.payments,
      promotions: this.promotions,
      shipping: this.shipping,
      shippingAddress: this.shippingAddress,
      shippingLines: this.shippingLines,
      shippingWithTax: this.shippingWithTax,
      state: this.state,
      subTotal: this.subTotal,
      subTotalWithTax: this.subTotalWithTax,
      surcharges: this.surcharges,
      taxSummary: this.taxSummary,
      total: this.total,
      totalQuantity: this.totalQuantity,
      totalWithTax: this.totalWithTax,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  OrderPatch withCreatedAt(DateTime value) {
    return OrderPatch(
      active: this.active,
      billingAddress: this.billingAddress,
      code: this.code,
      couponCodes: this.couponCodes,
      createdAt: PatchValue.set(value),
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      customer: this.customer,
      discounts: this.discounts,
      fulfillments: this.fulfillments,
      history: this.history,
      id: this.id,
      lines: this.lines,
      orderPlacedAt: this.orderPlacedAt,
      payments: this.payments,
      promotions: this.promotions,
      shipping: this.shipping,
      shippingAddress: this.shippingAddress,
      shippingLines: this.shippingLines,
      shippingWithTax: this.shippingWithTax,
      state: this.state,
      subTotal: this.subTotal,
      subTotalWithTax: this.subTotalWithTax,
      surcharges: this.surcharges,
      taxSummary: this.taxSummary,
      total: this.total,
      totalQuantity: this.totalQuantity,
      totalWithTax: this.totalWithTax,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  OrderPatch withCurrencyCode(CurrencyCode value) {
    return OrderPatch(
      active: this.active,
      billingAddress: this.billingAddress,
      code: this.code,
      couponCodes: this.couponCodes,
      createdAt: this.createdAt,
      currencyCode: PatchValue.set(value),
      customFields: this.customFields,
      customer: this.customer,
      discounts: this.discounts,
      fulfillments: this.fulfillments,
      history: this.history,
      id: this.id,
      lines: this.lines,
      orderPlacedAt: this.orderPlacedAt,
      payments: this.payments,
      promotions: this.promotions,
      shipping: this.shipping,
      shippingAddress: this.shippingAddress,
      shippingLines: this.shippingLines,
      shippingWithTax: this.shippingWithTax,
      state: this.state,
      subTotal: this.subTotal,
      subTotalWithTax: this.subTotalWithTax,
      surcharges: this.surcharges,
      taxSummary: this.taxSummary,
      total: this.total,
      totalQuantity: this.totalQuantity,
      totalWithTax: this.totalWithTax,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  OrderPatch withCustomFields(Object? value) {
    return OrderPatch(
      active: this.active,
      billingAddress: this.billingAddress,
      code: this.code,
      couponCodes: this.couponCodes,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: PatchValue.set(value),
      customer: this.customer,
      discounts: this.discounts,
      fulfillments: this.fulfillments,
      history: this.history,
      id: this.id,
      lines: this.lines,
      orderPlacedAt: this.orderPlacedAt,
      payments: this.payments,
      promotions: this.promotions,
      shipping: this.shipping,
      shippingAddress: this.shippingAddress,
      shippingLines: this.shippingLines,
      shippingWithTax: this.shippingWithTax,
      state: this.state,
      subTotal: this.subTotal,
      subTotalWithTax: this.subTotalWithTax,
      surcharges: this.surcharges,
      taxSummary: this.taxSummary,
      total: this.total,
      totalQuantity: this.totalQuantity,
      totalWithTax: this.totalWithTax,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  OrderPatch withCustomer(Customer? value) {
    return OrderPatch(
      active: this.active,
      billingAddress: this.billingAddress,
      code: this.code,
      couponCodes: this.couponCodes,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      customer: PatchValue.set(value),
      discounts: this.discounts,
      fulfillments: this.fulfillments,
      history: this.history,
      id: this.id,
      lines: this.lines,
      orderPlacedAt: this.orderPlacedAt,
      payments: this.payments,
      promotions: this.promotions,
      shipping: this.shipping,
      shippingAddress: this.shippingAddress,
      shippingLines: this.shippingLines,
      shippingWithTax: this.shippingWithTax,
      state: this.state,
      subTotal: this.subTotal,
      subTotalWithTax: this.subTotalWithTax,
      surcharges: this.surcharges,
      taxSummary: this.taxSummary,
      total: this.total,
      totalQuantity: this.totalQuantity,
      totalWithTax: this.totalWithTax,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  OrderPatch withDiscounts(List<Discount> value) {
    return OrderPatch(
      active: this.active,
      billingAddress: this.billingAddress,
      code: this.code,
      couponCodes: this.couponCodes,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      customer: this.customer,
      discounts: PatchValue.set(value),
      fulfillments: this.fulfillments,
      history: this.history,
      id: this.id,
      lines: this.lines,
      orderPlacedAt: this.orderPlacedAt,
      payments: this.payments,
      promotions: this.promotions,
      shipping: this.shipping,
      shippingAddress: this.shippingAddress,
      shippingLines: this.shippingLines,
      shippingWithTax: this.shippingWithTax,
      state: this.state,
      subTotal: this.subTotal,
      subTotalWithTax: this.subTotalWithTax,
      surcharges: this.surcharges,
      taxSummary: this.taxSummary,
      total: this.total,
      totalQuantity: this.totalQuantity,
      totalWithTax: this.totalWithTax,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  OrderPatch withFulfillments(List<Fulfillment>? value) {
    return OrderPatch(
      active: this.active,
      billingAddress: this.billingAddress,
      code: this.code,
      couponCodes: this.couponCodes,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      customer: this.customer,
      discounts: this.discounts,
      fulfillments: PatchValue.set(value),
      history: this.history,
      id: this.id,
      lines: this.lines,
      orderPlacedAt: this.orderPlacedAt,
      payments: this.payments,
      promotions: this.promotions,
      shipping: this.shipping,
      shippingAddress: this.shippingAddress,
      shippingLines: this.shippingLines,
      shippingWithTax: this.shippingWithTax,
      state: this.state,
      subTotal: this.subTotal,
      subTotalWithTax: this.subTotalWithTax,
      surcharges: this.surcharges,
      taxSummary: this.taxSummary,
      total: this.total,
      totalQuantity: this.totalQuantity,
      totalWithTax: this.totalWithTax,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  OrderPatch withHistory(HistoryEntryList value) {
    return OrderPatch(
      active: this.active,
      billingAddress: this.billingAddress,
      code: this.code,
      couponCodes: this.couponCodes,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      customer: this.customer,
      discounts: this.discounts,
      fulfillments: this.fulfillments,
      history: PatchValue.set(value),
      id: this.id,
      lines: this.lines,
      orderPlacedAt: this.orderPlacedAt,
      payments: this.payments,
      promotions: this.promotions,
      shipping: this.shipping,
      shippingAddress: this.shippingAddress,
      shippingLines: this.shippingLines,
      shippingWithTax: this.shippingWithTax,
      state: this.state,
      subTotal: this.subTotal,
      subTotalWithTax: this.subTotalWithTax,
      surcharges: this.surcharges,
      taxSummary: this.taxSummary,
      total: this.total,
      totalQuantity: this.totalQuantity,
      totalWithTax: this.totalWithTax,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  OrderPatch withId(String value) {
    return OrderPatch(
      active: this.active,
      billingAddress: this.billingAddress,
      code: this.code,
      couponCodes: this.couponCodes,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      customer: this.customer,
      discounts: this.discounts,
      fulfillments: this.fulfillments,
      history: this.history,
      id: PatchValue.set(value),
      lines: this.lines,
      orderPlacedAt: this.orderPlacedAt,
      payments: this.payments,
      promotions: this.promotions,
      shipping: this.shipping,
      shippingAddress: this.shippingAddress,
      shippingLines: this.shippingLines,
      shippingWithTax: this.shippingWithTax,
      state: this.state,
      subTotal: this.subTotal,
      subTotalWithTax: this.subTotalWithTax,
      surcharges: this.surcharges,
      taxSummary: this.taxSummary,
      total: this.total,
      totalQuantity: this.totalQuantity,
      totalWithTax: this.totalWithTax,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  OrderPatch withLines(List<OrderLine> value) {
    return OrderPatch(
      active: this.active,
      billingAddress: this.billingAddress,
      code: this.code,
      couponCodes: this.couponCodes,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      customer: this.customer,
      discounts: this.discounts,
      fulfillments: this.fulfillments,
      history: this.history,
      id: this.id,
      lines: PatchValue.set(value),
      orderPlacedAt: this.orderPlacedAt,
      payments: this.payments,
      promotions: this.promotions,
      shipping: this.shipping,
      shippingAddress: this.shippingAddress,
      shippingLines: this.shippingLines,
      shippingWithTax: this.shippingWithTax,
      state: this.state,
      subTotal: this.subTotal,
      subTotalWithTax: this.subTotalWithTax,
      surcharges: this.surcharges,
      taxSummary: this.taxSummary,
      total: this.total,
      totalQuantity: this.totalQuantity,
      totalWithTax: this.totalWithTax,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  OrderPatch withOrderPlacedAt(DateTime? value) {
    return OrderPatch(
      active: this.active,
      billingAddress: this.billingAddress,
      code: this.code,
      couponCodes: this.couponCodes,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      customer: this.customer,
      discounts: this.discounts,
      fulfillments: this.fulfillments,
      history: this.history,
      id: this.id,
      lines: this.lines,
      orderPlacedAt: PatchValue.set(value),
      payments: this.payments,
      promotions: this.promotions,
      shipping: this.shipping,
      shippingAddress: this.shippingAddress,
      shippingLines: this.shippingLines,
      shippingWithTax: this.shippingWithTax,
      state: this.state,
      subTotal: this.subTotal,
      subTotalWithTax: this.subTotalWithTax,
      surcharges: this.surcharges,
      taxSummary: this.taxSummary,
      total: this.total,
      totalQuantity: this.totalQuantity,
      totalWithTax: this.totalWithTax,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  OrderPatch withPayments(List<Payment>? value) {
    return OrderPatch(
      active: this.active,
      billingAddress: this.billingAddress,
      code: this.code,
      couponCodes: this.couponCodes,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      customer: this.customer,
      discounts: this.discounts,
      fulfillments: this.fulfillments,
      history: this.history,
      id: this.id,
      lines: this.lines,
      orderPlacedAt: this.orderPlacedAt,
      payments: PatchValue.set(value),
      promotions: this.promotions,
      shipping: this.shipping,
      shippingAddress: this.shippingAddress,
      shippingLines: this.shippingLines,
      shippingWithTax: this.shippingWithTax,
      state: this.state,
      subTotal: this.subTotal,
      subTotalWithTax: this.subTotalWithTax,
      surcharges: this.surcharges,
      taxSummary: this.taxSummary,
      total: this.total,
      totalQuantity: this.totalQuantity,
      totalWithTax: this.totalWithTax,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  OrderPatch withPromotions(List<Promotion> value) {
    return OrderPatch(
      active: this.active,
      billingAddress: this.billingAddress,
      code: this.code,
      couponCodes: this.couponCodes,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      customer: this.customer,
      discounts: this.discounts,
      fulfillments: this.fulfillments,
      history: this.history,
      id: this.id,
      lines: this.lines,
      orderPlacedAt: this.orderPlacedAt,
      payments: this.payments,
      promotions: PatchValue.set(value),
      shipping: this.shipping,
      shippingAddress: this.shippingAddress,
      shippingLines: this.shippingLines,
      shippingWithTax: this.shippingWithTax,
      state: this.state,
      subTotal: this.subTotal,
      subTotalWithTax: this.subTotalWithTax,
      surcharges: this.surcharges,
      taxSummary: this.taxSummary,
      total: this.total,
      totalQuantity: this.totalQuantity,
      totalWithTax: this.totalWithTax,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  OrderPatch withShipping(ZfaMoney value) {
    return OrderPatch(
      active: this.active,
      billingAddress: this.billingAddress,
      code: this.code,
      couponCodes: this.couponCodes,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      customer: this.customer,
      discounts: this.discounts,
      fulfillments: this.fulfillments,
      history: this.history,
      id: this.id,
      lines: this.lines,
      orderPlacedAt: this.orderPlacedAt,
      payments: this.payments,
      promotions: this.promotions,
      shipping: PatchValue.set(value),
      shippingAddress: this.shippingAddress,
      shippingLines: this.shippingLines,
      shippingWithTax: this.shippingWithTax,
      state: this.state,
      subTotal: this.subTotal,
      subTotalWithTax: this.subTotalWithTax,
      surcharges: this.surcharges,
      taxSummary: this.taxSummary,
      total: this.total,
      totalQuantity: this.totalQuantity,
      totalWithTax: this.totalWithTax,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  OrderPatch withShippingAddress(OrderAddress? value) {
    return OrderPatch(
      active: this.active,
      billingAddress: this.billingAddress,
      code: this.code,
      couponCodes: this.couponCodes,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      customer: this.customer,
      discounts: this.discounts,
      fulfillments: this.fulfillments,
      history: this.history,
      id: this.id,
      lines: this.lines,
      orderPlacedAt: this.orderPlacedAt,
      payments: this.payments,
      promotions: this.promotions,
      shipping: this.shipping,
      shippingAddress: PatchValue.set(value),
      shippingLines: this.shippingLines,
      shippingWithTax: this.shippingWithTax,
      state: this.state,
      subTotal: this.subTotal,
      subTotalWithTax: this.subTotalWithTax,
      surcharges: this.surcharges,
      taxSummary: this.taxSummary,
      total: this.total,
      totalQuantity: this.totalQuantity,
      totalWithTax: this.totalWithTax,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  OrderPatch withShippingLines(List<ShippingLine> value) {
    return OrderPatch(
      active: this.active,
      billingAddress: this.billingAddress,
      code: this.code,
      couponCodes: this.couponCodes,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      customer: this.customer,
      discounts: this.discounts,
      fulfillments: this.fulfillments,
      history: this.history,
      id: this.id,
      lines: this.lines,
      orderPlacedAt: this.orderPlacedAt,
      payments: this.payments,
      promotions: this.promotions,
      shipping: this.shipping,
      shippingAddress: this.shippingAddress,
      shippingLines: PatchValue.set(value),
      shippingWithTax: this.shippingWithTax,
      state: this.state,
      subTotal: this.subTotal,
      subTotalWithTax: this.subTotalWithTax,
      surcharges: this.surcharges,
      taxSummary: this.taxSummary,
      total: this.total,
      totalQuantity: this.totalQuantity,
      totalWithTax: this.totalWithTax,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  OrderPatch withShippingWithTax(ZfaMoney value) {
    return OrderPatch(
      active: this.active,
      billingAddress: this.billingAddress,
      code: this.code,
      couponCodes: this.couponCodes,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      customer: this.customer,
      discounts: this.discounts,
      fulfillments: this.fulfillments,
      history: this.history,
      id: this.id,
      lines: this.lines,
      orderPlacedAt: this.orderPlacedAt,
      payments: this.payments,
      promotions: this.promotions,
      shipping: this.shipping,
      shippingAddress: this.shippingAddress,
      shippingLines: this.shippingLines,
      shippingWithTax: PatchValue.set(value),
      state: this.state,
      subTotal: this.subTotal,
      subTotalWithTax: this.subTotalWithTax,
      surcharges: this.surcharges,
      taxSummary: this.taxSummary,
      total: this.total,
      totalQuantity: this.totalQuantity,
      totalWithTax: this.totalWithTax,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  OrderPatch withState(String value) {
    return OrderPatch(
      active: this.active,
      billingAddress: this.billingAddress,
      code: this.code,
      couponCodes: this.couponCodes,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      customer: this.customer,
      discounts: this.discounts,
      fulfillments: this.fulfillments,
      history: this.history,
      id: this.id,
      lines: this.lines,
      orderPlacedAt: this.orderPlacedAt,
      payments: this.payments,
      promotions: this.promotions,
      shipping: this.shipping,
      shippingAddress: this.shippingAddress,
      shippingLines: this.shippingLines,
      shippingWithTax: this.shippingWithTax,
      state: PatchValue.set(value),
      subTotal: this.subTotal,
      subTotalWithTax: this.subTotalWithTax,
      surcharges: this.surcharges,
      taxSummary: this.taxSummary,
      total: this.total,
      totalQuantity: this.totalQuantity,
      totalWithTax: this.totalWithTax,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  OrderPatch withSubTotal(ZfaMoney value) {
    return OrderPatch(
      active: this.active,
      billingAddress: this.billingAddress,
      code: this.code,
      couponCodes: this.couponCodes,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      customer: this.customer,
      discounts: this.discounts,
      fulfillments: this.fulfillments,
      history: this.history,
      id: this.id,
      lines: this.lines,
      orderPlacedAt: this.orderPlacedAt,
      payments: this.payments,
      promotions: this.promotions,
      shipping: this.shipping,
      shippingAddress: this.shippingAddress,
      shippingLines: this.shippingLines,
      shippingWithTax: this.shippingWithTax,
      state: this.state,
      subTotal: PatchValue.set(value),
      subTotalWithTax: this.subTotalWithTax,
      surcharges: this.surcharges,
      taxSummary: this.taxSummary,
      total: this.total,
      totalQuantity: this.totalQuantity,
      totalWithTax: this.totalWithTax,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  OrderPatch withSubTotalWithTax(ZfaMoney value) {
    return OrderPatch(
      active: this.active,
      billingAddress: this.billingAddress,
      code: this.code,
      couponCodes: this.couponCodes,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      customer: this.customer,
      discounts: this.discounts,
      fulfillments: this.fulfillments,
      history: this.history,
      id: this.id,
      lines: this.lines,
      orderPlacedAt: this.orderPlacedAt,
      payments: this.payments,
      promotions: this.promotions,
      shipping: this.shipping,
      shippingAddress: this.shippingAddress,
      shippingLines: this.shippingLines,
      shippingWithTax: this.shippingWithTax,
      state: this.state,
      subTotal: this.subTotal,
      subTotalWithTax: PatchValue.set(value),
      surcharges: this.surcharges,
      taxSummary: this.taxSummary,
      total: this.total,
      totalQuantity: this.totalQuantity,
      totalWithTax: this.totalWithTax,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  OrderPatch withSurcharges(List<Surcharge> value) {
    return OrderPatch(
      active: this.active,
      billingAddress: this.billingAddress,
      code: this.code,
      couponCodes: this.couponCodes,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      customer: this.customer,
      discounts: this.discounts,
      fulfillments: this.fulfillments,
      history: this.history,
      id: this.id,
      lines: this.lines,
      orderPlacedAt: this.orderPlacedAt,
      payments: this.payments,
      promotions: this.promotions,
      shipping: this.shipping,
      shippingAddress: this.shippingAddress,
      shippingLines: this.shippingLines,
      shippingWithTax: this.shippingWithTax,
      state: this.state,
      subTotal: this.subTotal,
      subTotalWithTax: this.subTotalWithTax,
      surcharges: PatchValue.set(value),
      taxSummary: this.taxSummary,
      total: this.total,
      totalQuantity: this.totalQuantity,
      totalWithTax: this.totalWithTax,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  OrderPatch withTaxSummary(List<OrderTaxSummary> value) {
    return OrderPatch(
      active: this.active,
      billingAddress: this.billingAddress,
      code: this.code,
      couponCodes: this.couponCodes,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      customer: this.customer,
      discounts: this.discounts,
      fulfillments: this.fulfillments,
      history: this.history,
      id: this.id,
      lines: this.lines,
      orderPlacedAt: this.orderPlacedAt,
      payments: this.payments,
      promotions: this.promotions,
      shipping: this.shipping,
      shippingAddress: this.shippingAddress,
      shippingLines: this.shippingLines,
      shippingWithTax: this.shippingWithTax,
      state: this.state,
      subTotal: this.subTotal,
      subTotalWithTax: this.subTotalWithTax,
      surcharges: this.surcharges,
      taxSummary: PatchValue.set(value),
      total: this.total,
      totalQuantity: this.totalQuantity,
      totalWithTax: this.totalWithTax,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  OrderPatch withTotal(ZfaMoney value) {
    return OrderPatch(
      active: this.active,
      billingAddress: this.billingAddress,
      code: this.code,
      couponCodes: this.couponCodes,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      customer: this.customer,
      discounts: this.discounts,
      fulfillments: this.fulfillments,
      history: this.history,
      id: this.id,
      lines: this.lines,
      orderPlacedAt: this.orderPlacedAt,
      payments: this.payments,
      promotions: this.promotions,
      shipping: this.shipping,
      shippingAddress: this.shippingAddress,
      shippingLines: this.shippingLines,
      shippingWithTax: this.shippingWithTax,
      state: this.state,
      subTotal: this.subTotal,
      subTotalWithTax: this.subTotalWithTax,
      surcharges: this.surcharges,
      taxSummary: this.taxSummary,
      total: PatchValue.set(value),
      totalQuantity: this.totalQuantity,
      totalWithTax: this.totalWithTax,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  OrderPatch withTotalQuantity(int value) {
    return OrderPatch(
      active: this.active,
      billingAddress: this.billingAddress,
      code: this.code,
      couponCodes: this.couponCodes,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      customer: this.customer,
      discounts: this.discounts,
      fulfillments: this.fulfillments,
      history: this.history,
      id: this.id,
      lines: this.lines,
      orderPlacedAt: this.orderPlacedAt,
      payments: this.payments,
      promotions: this.promotions,
      shipping: this.shipping,
      shippingAddress: this.shippingAddress,
      shippingLines: this.shippingLines,
      shippingWithTax: this.shippingWithTax,
      state: this.state,
      subTotal: this.subTotal,
      subTotalWithTax: this.subTotalWithTax,
      surcharges: this.surcharges,
      taxSummary: this.taxSummary,
      total: this.total,
      totalQuantity: PatchValue.set(value),
      totalWithTax: this.totalWithTax,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  OrderPatch withTotalWithTax(ZfaMoney value) {
    return OrderPatch(
      active: this.active,
      billingAddress: this.billingAddress,
      code: this.code,
      couponCodes: this.couponCodes,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      customer: this.customer,
      discounts: this.discounts,
      fulfillments: this.fulfillments,
      history: this.history,
      id: this.id,
      lines: this.lines,
      orderPlacedAt: this.orderPlacedAt,
      payments: this.payments,
      promotions: this.promotions,
      shipping: this.shipping,
      shippingAddress: this.shippingAddress,
      shippingLines: this.shippingLines,
      shippingWithTax: this.shippingWithTax,
      state: this.state,
      subTotal: this.subTotal,
      subTotalWithTax: this.subTotalWithTax,
      surcharges: this.surcharges,
      taxSummary: this.taxSummary,
      total: this.total,
      totalQuantity: this.totalQuantity,
      totalWithTax: PatchValue.set(value),
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  OrderPatch withType(OrderType value) {
    return OrderPatch(
      active: this.active,
      billingAddress: this.billingAddress,
      code: this.code,
      couponCodes: this.couponCodes,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      customer: this.customer,
      discounts: this.discounts,
      fulfillments: this.fulfillments,
      history: this.history,
      id: this.id,
      lines: this.lines,
      orderPlacedAt: this.orderPlacedAt,
      payments: this.payments,
      promotions: this.promotions,
      shipping: this.shipping,
      shippingAddress: this.shippingAddress,
      shippingLines: this.shippingLines,
      shippingWithTax: this.shippingWithTax,
      state: this.state,
      subTotal: this.subTotal,
      subTotalWithTax: this.subTotalWithTax,
      surcharges: this.surcharges,
      taxSummary: this.taxSummary,
      total: this.total,
      totalQuantity: this.totalQuantity,
      totalWithTax: this.totalWithTax,
      type: PatchValue.set(value),
      updatedAt: this.updatedAt,
    );
  }

  OrderPatch withUpdatedAt(DateTime value) {
    return OrderPatch(
      active: this.active,
      billingAddress: this.billingAddress,
      code: this.code,
      couponCodes: this.couponCodes,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      customer: this.customer,
      discounts: this.discounts,
      fulfillments: this.fulfillments,
      history: this.history,
      id: this.id,
      lines: this.lines,
      orderPlacedAt: this.orderPlacedAt,
      payments: this.payments,
      promotions: this.promotions,
      shipping: this.shipping,
      shippingAddress: this.shippingAddress,
      shippingLines: this.shippingLines,
      shippingWithTax: this.shippingWithTax,
      state: this.state,
      subTotal: this.subTotal,
      subTotalWithTax: this.subTotalWithTax,
      surcharges: this.surcharges,
      taxSummary: this.taxSummary,
      total: this.total,
      totalQuantity: this.totalQuantity,
      totalWithTax: this.totalWithTax,
      type: this.type,
      updatedAt: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return active.isUnchanged &&
        billingAddress.isUnchanged &&
        code.isUnchanged &&
        couponCodes.isUnchanged &&
        createdAt.isUnchanged &&
        currencyCode.isUnchanged &&
        customFields.isUnchanged &&
        customer.isUnchanged &&
        discounts.isUnchanged &&
        fulfillments.isUnchanged &&
        history.isUnchanged &&
        id.isUnchanged &&
        lines.isUnchanged &&
        orderPlacedAt.isUnchanged &&
        payments.isUnchanged &&
        promotions.isUnchanged &&
        shipping.isUnchanged &&
        shippingAddress.isUnchanged &&
        shippingLines.isUnchanged &&
        shippingWithTax.isUnchanged &&
        state.isUnchanged &&
        subTotal.isUnchanged &&
        subTotalWithTax.isUnchanged &&
        surcharges.isUnchanged &&
        taxSummary.isUnchanged &&
        total.isUnchanged &&
        totalQuantity.isUnchanged &&
        totalWithTax.isUnchanged &&
        type.isUnchanged &&
        updatedAt.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.active.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Order.activePointer
            : '${Order.activePointer}$pointer',
      );
    }
    for (final pointer in this.billingAddress.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Order.billingAddressPointer
            : '${Order.billingAddressPointer}$pointer',
      );
    }
    for (final pointer in this.code.changedPaths) {
      paths.add(
        pointer.isEmpty ? Order.codePointer : '${Order.codePointer}$pointer',
      );
    }
    for (final pointer in this.couponCodes.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Order.couponCodesPointer
            : '${Order.couponCodesPointer}$pointer',
      );
    }
    for (final pointer in this.createdAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Order.createdAtPointer
            : '${Order.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.currencyCode.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Order.currencyCodePointer
            : '${Order.currencyCodePointer}$pointer',
      );
    }
    for (final pointer in this.customFields.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Order.customFieldsPointer
            : '${Order.customFieldsPointer}$pointer',
      );
    }
    for (final pointer in this.customer.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Order.customerPointer
            : '${Order.customerPointer}$pointer',
      );
    }
    for (final pointer in this.discounts.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Order.discountsPointer
            : '${Order.discountsPointer}$pointer',
      );
    }
    for (final pointer in this.fulfillments.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Order.fulfillmentsPointer
            : '${Order.fulfillmentsPointer}$pointer',
      );
    }
    for (final pointer in this.history.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Order.historyPointer
            : '${Order.historyPointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty ? Order.idPointer : '${Order.idPointer}$pointer',
      );
    }
    for (final pointer in this.lines.changedPaths) {
      paths.add(
        pointer.isEmpty ? Order.linesPointer : '${Order.linesPointer}$pointer',
      );
    }
    for (final pointer in this.orderPlacedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Order.orderPlacedAtPointer
            : '${Order.orderPlacedAtPointer}$pointer',
      );
    }
    for (final pointer in this.payments.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Order.paymentsPointer
            : '${Order.paymentsPointer}$pointer',
      );
    }
    for (final pointer in this.promotions.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Order.promotionsPointer
            : '${Order.promotionsPointer}$pointer',
      );
    }
    for (final pointer in this.shipping.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Order.shippingPointer
            : '${Order.shippingPointer}$pointer',
      );
    }
    for (final pointer in this.shippingAddress.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Order.shippingAddressPointer
            : '${Order.shippingAddressPointer}$pointer',
      );
    }
    for (final pointer in this.shippingLines.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Order.shippingLinesPointer
            : '${Order.shippingLinesPointer}$pointer',
      );
    }
    for (final pointer in this.shippingWithTax.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Order.shippingWithTaxPointer
            : '${Order.shippingWithTaxPointer}$pointer',
      );
    }
    for (final pointer in this.state.changedPaths) {
      paths.add(
        pointer.isEmpty ? Order.statePointer : '${Order.statePointer}$pointer',
      );
    }
    for (final pointer in this.subTotal.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Order.subTotalPointer
            : '${Order.subTotalPointer}$pointer',
      );
    }
    for (final pointer in this.subTotalWithTax.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Order.subTotalWithTaxPointer
            : '${Order.subTotalWithTaxPointer}$pointer',
      );
    }
    for (final pointer in this.surcharges.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Order.surchargesPointer
            : '${Order.surchargesPointer}$pointer',
      );
    }
    for (final pointer in this.taxSummary.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Order.taxSummaryPointer
            : '${Order.taxSummaryPointer}$pointer',
      );
    }
    for (final pointer in this.total.changedPaths) {
      paths.add(
        pointer.isEmpty ? Order.totalPointer : '${Order.totalPointer}$pointer',
      );
    }
    for (final pointer in this.totalQuantity.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Order.totalQuantityPointer
            : '${Order.totalQuantityPointer}$pointer',
      );
    }
    for (final pointer in this.totalWithTax.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Order.totalWithTaxPointer
            : '${Order.totalWithTaxPointer}$pointer',
      );
    }
    for (final pointer in this.type.changedPaths) {
      paths.add(
        pointer.isEmpty ? Order.typePointer : '${Order.typePointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Order.updatedAtPointer
            : '${Order.updatedAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  Order apply(covariant Order target) {
    if (isEmpty) return target;
    return target.copyWith(
      active: this.active.isUnchanged ? target.active : this.active.valueOrNull,
      billingAddress: this.billingAddress.isUnchanged
          ? target.billingAddress
          : this.billingAddress.valueOrNull,
      code: this.code.isUnchanged ? target.code : this.code.valueOrNull,
      couponCodes: this.couponCodes.isUnchanged
          ? target.couponCodes
          : this.couponCodes.valueOrNull,
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
      currencyCode: this.currencyCode.isUnchanged
          ? target.currencyCode
          : this.currencyCode.valueOrNull,
      customFields: this.customFields.isUnchanged
          ? target.customFields
          : this.customFields.valueOrNull,
      customer: this.customer.isUnchanged
          ? target.customer
          : this.customer.valueOrNull,
      discounts: this.discounts.isUnchanged
          ? target.discounts
          : this.discounts.valueOrNull,
      fulfillments: this.fulfillments.isUnchanged
          ? target.fulfillments
          : this.fulfillments.valueOrNull,
      history: this.history.isUnchanged
          ? target.history
          : this.history.valueOrNull,
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      lines: this.lines.isUnchanged ? target.lines : this.lines.valueOrNull,
      orderPlacedAt: this.orderPlacedAt.isUnchanged
          ? target.orderPlacedAt
          : this.orderPlacedAt.valueOrNull,
      payments: this.payments.isUnchanged
          ? target.payments
          : this.payments.valueOrNull,
      promotions: this.promotions.isUnchanged
          ? target.promotions
          : this.promotions.valueOrNull,
      shipping: this.shipping.isUnchanged
          ? target.shipping
          : this.shipping.valueOrNull,
      shippingAddress: this.shippingAddress.isUnchanged
          ? target.shippingAddress
          : this.shippingAddress.valueOrNull,
      shippingLines: this.shippingLines.isUnchanged
          ? target.shippingLines
          : this.shippingLines.valueOrNull,
      shippingWithTax: this.shippingWithTax.isUnchanged
          ? target.shippingWithTax
          : this.shippingWithTax.valueOrNull,
      state: this.state.isUnchanged ? target.state : this.state.valueOrNull,
      subTotal: this.subTotal.isUnchanged
          ? target.subTotal
          : this.subTotal.valueOrNull,
      subTotalWithTax: this.subTotalWithTax.isUnchanged
          ? target.subTotalWithTax
          : this.subTotalWithTax.valueOrNull,
      surcharges: this.surcharges.isUnchanged
          ? target.surcharges
          : this.surcharges.valueOrNull,
      taxSummary: this.taxSummary.isUnchanged
          ? target.taxSummary
          : this.taxSummary.valueOrNull,
      total: this.total.isUnchanged ? target.total : this.total.valueOrNull,
      totalQuantity: this.totalQuantity.isUnchanged
          ? target.totalQuantity
          : this.totalQuantity.valueOrNull,
      totalWithTax: this.totalWithTax.isUnchanged
          ? target.totalWithTax
          : this.totalWithTax.valueOrNull,
      type: this.type.isUnchanged ? target.type : this.type.valueOrNull,
      updatedAt: this.updatedAt.isUnchanged
          ? target.updatedAt
          : this.updatedAt.valueOrNull,
    );
  }

  @override
  OrderPatch compose(ZorphyPatch<Order> next) {
    if (next.isEmpty) return this;
    if (next is! OrderPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'OrderPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return OrderPatch(
      active: next.active.isUnchanged ? this.active : next.active,
      billingAddress: next.billingAddress.isUnchanged
          ? this.billingAddress
          : next.billingAddress,
      code: next.code.isUnchanged ? this.code : next.code,
      couponCodes: next.couponCodes.isUnchanged
          ? this.couponCodes
          : next.couponCodes,
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      currencyCode: next.currencyCode.isUnchanged
          ? this.currencyCode
          : next.currencyCode,
      customFields: next.customFields.isUnchanged
          ? this.customFields
          : next.customFields,
      customer: next.customer.isUnchanged ? this.customer : next.customer,
      discounts: next.discounts.isUnchanged ? this.discounts : next.discounts,
      fulfillments: next.fulfillments.isUnchanged
          ? this.fulfillments
          : next.fulfillments,
      history: next.history.isUnchanged ? this.history : next.history,
      id: next.id.isUnchanged ? this.id : next.id,
      lines: next.lines.isUnchanged ? this.lines : next.lines,
      orderPlacedAt: next.orderPlacedAt.isUnchanged
          ? this.orderPlacedAt
          : next.orderPlacedAt,
      payments: next.payments.isUnchanged ? this.payments : next.payments,
      promotions: next.promotions.isUnchanged
          ? this.promotions
          : next.promotions,
      shipping: next.shipping.isUnchanged ? this.shipping : next.shipping,
      shippingAddress: next.shippingAddress.isUnchanged
          ? this.shippingAddress
          : next.shippingAddress,
      shippingLines: next.shippingLines.isUnchanged
          ? this.shippingLines
          : next.shippingLines,
      shippingWithTax: next.shippingWithTax.isUnchanged
          ? this.shippingWithTax
          : next.shippingWithTax,
      state: next.state.isUnchanged ? this.state : next.state,
      subTotal: next.subTotal.isUnchanged ? this.subTotal : next.subTotal,
      subTotalWithTax: next.subTotalWithTax.isUnchanged
          ? this.subTotalWithTax
          : next.subTotalWithTax,
      surcharges: next.surcharges.isUnchanged
          ? this.surcharges
          : next.surcharges,
      taxSummary: next.taxSummary.isUnchanged
          ? this.taxSummary
          : next.taxSummary,
      total: next.total.isUnchanged ? this.total : next.total,
      totalQuantity: next.totalQuantity.isUnchanged
          ? this.totalQuantity
          : next.totalQuantity,
      totalWithTax: next.totalWithTax.isUnchanged
          ? this.totalWithTax
          : next.totalWithTax,
      type: next.type.isUnchanged ? this.type : next.type,
      updatedAt: next.updatedAt.isUnchanged ? this.updatedAt : next.updatedAt,
    );
  }

  @override
  OrderPatch invert(Order before) {
    return OrderPatch(
      active: this.active.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.active),
      billingAddress: this.billingAddress.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.billingAddress),
      code: this.code.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.code),
      couponCodes: this.couponCodes.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.couponCodes),
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
      currencyCode: this.currencyCode.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.currencyCode),
      customFields: this.customFields.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.customFields),
      customer: this.customer.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.customer),
      discounts: this.discounts.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.discounts),
      fulfillments: this.fulfillments.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.fulfillments),
      history: this.history.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.history),
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      lines: this.lines.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.lines),
      orderPlacedAt: this.orderPlacedAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.orderPlacedAt),
      payments: this.payments.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.payments),
      promotions: this.promotions.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.promotions),
      shipping: this.shipping.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.shipping),
      shippingAddress: this.shippingAddress.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.shippingAddress),
      shippingLines: this.shippingLines.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.shippingLines),
      shippingWithTax: this.shippingWithTax.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.shippingWithTax),
      state: this.state.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.state),
      subTotal: this.subTotal.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.subTotal),
      subTotalWithTax: this.subTotalWithTax.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.subTotalWithTax),
      surcharges: this.surcharges.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.surcharges),
      taxSummary: this.taxSummary.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.taxSummary),
      total: this.total.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.total),
      totalQuantity: this.totalQuantity.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.totalQuantity),
      totalWithTax: this.totalWithTax.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.totalWithTax),
      type: this.type.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.type),
      updatedAt: this.updatedAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.updatedAt),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.active.isSet) wire['active'] = this.active.valueOrNull;
    if (this.billingAddress.isSet)
      wire['billingAddress'] = this.billingAddress.valueOrNull?.toWire();
    if (this.code.isSet) wire['code'] = this.code.valueOrNull;
    if (this.couponCodes.isSet)
      wire['couponCodes'] = this.couponCodes.valueOrNull
          ?.map((element) => element)
          .toList();
    if (this.createdAt.isSet)
      wire['createdAt'] = this.createdAt.valueOrNull?.toIso8601String();
    if (this.currencyCode.isSet)
      wire['currencyCode'] = this.currencyCode.valueOrNull == null
          ? null
          : EnumName(this.currencyCode.valueOrNull!).name;
    if (this.customFields.isSet)
      wire['customFields'] = this.customFields.valueOrNull;
    if (this.customer.isSet)
      wire['customer'] = this.customer.valueOrNull?.toWire();
    if (this.discounts.isSet)
      wire['discounts'] = this.discounts.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.fulfillments.isSet)
      wire['fulfillments'] = this.fulfillments.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.history.isSet)
      wire['history'] = this.history.valueOrNull?.toWire();
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.lines.isSet)
      wire['lines'] = this.lines.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.orderPlacedAt.isSet)
      wire['orderPlacedAt'] = this.orderPlacedAt.valueOrNull?.toIso8601String();
    if (this.payments.isSet)
      wire['payments'] = this.payments.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.promotions.isSet)
      wire['promotions'] = this.promotions.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.shipping.isSet)
      wire['shipping'] = this.shipping.valueOrNull?.toWire();
    if (this.shippingAddress.isSet)
      wire['shippingAddress'] = this.shippingAddress.valueOrNull?.toWire();
    if (this.shippingLines.isSet)
      wire['shippingLines'] = this.shippingLines.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.shippingWithTax.isSet)
      wire['shippingWithTax'] = this.shippingWithTax.valueOrNull?.toWire();
    if (this.state.isSet) wire['state'] = this.state.valueOrNull;
    if (this.subTotal.isSet)
      wire['subTotal'] = this.subTotal.valueOrNull?.toWire();
    if (this.subTotalWithTax.isSet)
      wire['subTotalWithTax'] = this.subTotalWithTax.valueOrNull?.toWire();
    if (this.surcharges.isSet)
      wire['surcharges'] = this.surcharges.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.taxSummary.isSet)
      wire['taxSummary'] = this.taxSummary.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.total.isSet) wire['total'] = this.total.valueOrNull?.toWire();
    if (this.totalQuantity.isSet)
      wire['totalQuantity'] = this.totalQuantity.valueOrNull;
    if (this.totalWithTax.isSet)
      wire['totalWithTax'] = this.totalWithTax.valueOrNull?.toWire();
    if (this.type.isSet)
      wire['type'] = this.type.valueOrNull == null
          ? null
          : EnumName(this.type.valueOrNull!).name;
    if (this.updatedAt.isSet)
      wire['updatedAt'] = this.updatedAt.valueOrNull?.toIso8601String();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'Order',
      'patchKind': 'Order',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static OrderPatch diff(Order previous, Order next) {
    if (identical(previous, next)) return OrderPatch();
    final patch_active = previous.active != next.active
        ? PatchValue<bool>.set(next.active)
        : const PatchValue<bool>.unchanged();
    final patch_billingAddress = previous.billingAddress != next.billingAddress
        ? PatchValue<OrderAddress?>.set(next.billingAddress)
        : const PatchValue<OrderAddress?>.unchanged();
    final patch_code = previous.code != next.code
        ? PatchValue<String>.set(next.code)
        : const PatchValue<String>.unchanged();
    final patch_couponCodes =
        !zorphyCollectionEquals(previous.couponCodes, next.couponCodes)
        ? PatchValue<List<String>>.set(next.couponCodes)
        : const PatchValue<List<String>>.unchanged();
    final patch_createdAt = previous.createdAt != next.createdAt
        ? PatchValue<DateTime>.set(next.createdAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_currencyCode = previous.currencyCode != next.currencyCode
        ? PatchValue<CurrencyCode>.set(next.currencyCode)
        : const PatchValue<CurrencyCode>.unchanged();
    final patch_customFields = previous.customFields != next.customFields
        ? PatchValue<Object?>.set(next.customFields)
        : const PatchValue<Object?>.unchanged();
    final patch_customer = previous.customer != next.customer
        ? PatchValue<Customer?>.set(next.customer)
        : const PatchValue<Customer?>.unchanged();
    final patch_discounts =
        !zorphyCollectionEquals(previous.discounts, next.discounts)
        ? PatchValue<List<Discount>>.set(next.discounts)
        : const PatchValue<List<Discount>>.unchanged();
    final patch_fulfillments =
        !zorphyCollectionEquals(previous.fulfillments, next.fulfillments)
        ? PatchValue<List<Fulfillment>?>.set(next.fulfillments)
        : const PatchValue<List<Fulfillment>?>.unchanged();
    final patch_history = previous.history != next.history
        ? PatchValue<HistoryEntryList>.set(next.history)
        : const PatchValue<HistoryEntryList>.unchanged();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_lines = !zorphyCollectionEquals(previous.lines, next.lines)
        ? PatchValue<List<OrderLine>>.set(next.lines)
        : const PatchValue<List<OrderLine>>.unchanged();
    final patch_orderPlacedAt = previous.orderPlacedAt != next.orderPlacedAt
        ? PatchValue<DateTime?>.set(next.orderPlacedAt)
        : const PatchValue<DateTime?>.unchanged();
    final patch_payments =
        !zorphyCollectionEquals(previous.payments, next.payments)
        ? PatchValue<List<Payment>?>.set(next.payments)
        : const PatchValue<List<Payment>?>.unchanged();
    final patch_promotions =
        !zorphyCollectionEquals(previous.promotions, next.promotions)
        ? PatchValue<List<Promotion>>.set(next.promotions)
        : const PatchValue<List<Promotion>>.unchanged();
    final patch_shipping = previous.shipping != next.shipping
        ? PatchValue<ZfaMoney>.set(next.shipping)
        : const PatchValue<ZfaMoney>.unchanged();
    final patch_shippingAddress =
        previous.shippingAddress != next.shippingAddress
        ? PatchValue<OrderAddress?>.set(next.shippingAddress)
        : const PatchValue<OrderAddress?>.unchanged();
    final patch_shippingLines =
        !zorphyCollectionEquals(previous.shippingLines, next.shippingLines)
        ? PatchValue<List<ShippingLine>>.set(next.shippingLines)
        : const PatchValue<List<ShippingLine>>.unchanged();
    final patch_shippingWithTax =
        previous.shippingWithTax != next.shippingWithTax
        ? PatchValue<ZfaMoney>.set(next.shippingWithTax)
        : const PatchValue<ZfaMoney>.unchanged();
    final patch_state = previous.state != next.state
        ? PatchValue<String>.set(next.state)
        : const PatchValue<String>.unchanged();
    final patch_subTotal = previous.subTotal != next.subTotal
        ? PatchValue<ZfaMoney>.set(next.subTotal)
        : const PatchValue<ZfaMoney>.unchanged();
    final patch_subTotalWithTax =
        previous.subTotalWithTax != next.subTotalWithTax
        ? PatchValue<ZfaMoney>.set(next.subTotalWithTax)
        : const PatchValue<ZfaMoney>.unchanged();
    final patch_surcharges =
        !zorphyCollectionEquals(previous.surcharges, next.surcharges)
        ? PatchValue<List<Surcharge>>.set(next.surcharges)
        : const PatchValue<List<Surcharge>>.unchanged();
    final patch_taxSummary =
        !zorphyCollectionEquals(previous.taxSummary, next.taxSummary)
        ? PatchValue<List<OrderTaxSummary>>.set(next.taxSummary)
        : const PatchValue<List<OrderTaxSummary>>.unchanged();
    final patch_total = previous.total != next.total
        ? PatchValue<ZfaMoney>.set(next.total)
        : const PatchValue<ZfaMoney>.unchanged();
    final patch_totalQuantity = previous.totalQuantity != next.totalQuantity
        ? PatchValue<int>.set(next.totalQuantity)
        : const PatchValue<int>.unchanged();
    final patch_totalWithTax = previous.totalWithTax != next.totalWithTax
        ? PatchValue<ZfaMoney>.set(next.totalWithTax)
        : const PatchValue<ZfaMoney>.unchanged();
    final patch_type = previous.type != next.type
        ? PatchValue<OrderType>.set(next.type)
        : const PatchValue<OrderType>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    return OrderPatch(
      active: patch_active,
      billingAddress: patch_billingAddress,
      code: patch_code,
      couponCodes: patch_couponCodes,
      createdAt: patch_createdAt,
      currencyCode: patch_currencyCode,
      customFields: patch_customFields,
      customer: patch_customer,
      discounts: patch_discounts,
      fulfillments: patch_fulfillments,
      history: patch_history,
      id: patch_id,
      lines: patch_lines,
      orderPlacedAt: patch_orderPlacedAt,
      payments: patch_payments,
      promotions: patch_promotions,
      shipping: patch_shipping,
      shippingAddress: patch_shippingAddress,
      shippingLines: patch_shippingLines,
      shippingWithTax: patch_shippingWithTax,
      state: patch_state,
      subTotal: patch_subTotal,
      subTotalWithTax: patch_subTotalWithTax,
      surcharges: patch_surcharges,
      taxSummary: patch_taxSummary,
      total: patch_total,
      totalQuantity: patch_totalQuantity,
      totalWithTax: patch_totalWithTax,
      type: patch_type,
      updatedAt: patch_updatedAt,
    );
  }

  static ZorphyBoundaryResult<OrderPatch> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<bool>? activeValue;
    if (ops != null && ops.containsKey('active')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['active'],
        '$prefix/active',
        violations,
      );
      activeValue = (() {
        final activeDecoded = ZorphyPatchWire.as<bool>(
          rawValue,
          '$prefix/active',
          violations,
        );
        return activeDecoded == null
            ? null
            : PatchValue<bool>.set(activeDecoded);
      })();
    }
    PatchValue<OrderAddress?>? billingAddressValue;
    if (ops != null && ops.containsKey('billingAddress')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['billingAddress'],
        '$prefix/billingAddress',
        violations,
      );
      billingAddressValue = (() {
        if (rawValue == null) return PatchValue<OrderAddress?>.set(null);
        final billingAddressDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/billingAddress',
            violations,
          );
          return map == null
              ? null
              : OrderAddress.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<OrderAddress?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(
                      error.violations,
                      '$prefix/billingAddress',
                    ),
                  );
                  return null;
                });
        })();
        return billingAddressDecoded == null
            ? null
            : PatchValue<OrderAddress?>.set(billingAddressDecoded);
      })();
    }
    PatchValue<String>? codeValue;
    if (ops != null && ops.containsKey('code')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['code'],
        '$prefix/code',
        violations,
      );
      codeValue = (() {
        final codeDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/code',
          violations,
        );
        return codeDecoded == null ? null : PatchValue<String>.set(codeDecoded);
      })();
    }
    PatchValue<List<String>>? couponCodesValue;
    if (ops != null && ops.containsKey('couponCodes')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['couponCodes'],
        '$prefix/couponCodes',
        violations,
      );
      couponCodesValue = (() {
        final couponCodesDecoded = ZorphyPatchWire.listValue<String>(
          rawValue,
          '$prefix/couponCodes',
          violations,
          (element, elementPath, violations) =>
              ZorphyPatchWire.as<String>(element, elementPath, violations),
        );
        return couponCodesDecoded == null
            ? null
            : PatchValue<List<String>>.set(couponCodesDecoded);
      })();
    }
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
    PatchValue<CurrencyCode>? currencyCodeValue;
    if (ops != null && ops.containsKey('currencyCode')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['currencyCode'],
        '$prefix/currencyCode',
        violations,
      );
      currencyCodeValue = (() {
        final currencyCodeDecoded = ZorphyPatchWire.enumByName<CurrencyCode>(
          CurrencyCode.values,
          rawValue,
          '$prefix/currencyCode',
          violations,
          mode: mode,
        );
        return currencyCodeDecoded == null
            ? null
            : PatchValue<CurrencyCode>.set(currencyCodeDecoded);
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
    PatchValue<Customer?>? customerValue;
    if (ops != null && ops.containsKey('customer')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['customer'],
        '$prefix/customer',
        violations,
      );
      customerValue = (() {
        if (rawValue == null) return PatchValue<Customer?>.set(null);
        final customerDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/customer',
            violations,
          );
          return map == null
              ? null
              : Customer.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<Customer?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(
                      error.violations,
                      '$prefix/customer',
                    ),
                  );
                  return null;
                });
        })();
        return customerDecoded == null
            ? null
            : PatchValue<Customer?>.set(customerDecoded);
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
    PatchValue<List<Fulfillment>?>? fulfillmentsValue;
    if (ops != null && ops.containsKey('fulfillments')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['fulfillments'],
        '$prefix/fulfillments',
        violations,
      );
      fulfillmentsValue = (() {
        if (rawValue == null) return PatchValue<List<Fulfillment>?>.set(null);
        final fulfillmentsDecoded = ZorphyPatchWire.listValue<Fulfillment>(
          rawValue,
          '$prefix/fulfillments',
          violations,
          (element, elementPath, violations) => (() {
            final map = ZorphyPatchWire.asObject(
              element,
              elementPath,
              violations,
            );
            return map == null
                ? null
                : Fulfillment.fromWire(
                    map,
                    mode: mode,
                    maxDepth: maxDepth,
                    depth: (depth) + 1,
                  ).fold<Fulfillment?>((decoded) => decoded, (error) {
                    violations.addAll(
                      ZorphyPatchWire.prefix(error.violations, elementPath),
                    );
                    return null;
                  });
          })(),
        );
        return fulfillmentsDecoded == null
            ? null
            : PatchValue<List<Fulfillment>?>.set(fulfillmentsDecoded);
      })();
    }
    PatchValue<HistoryEntryList>? historyValue;
    if (ops != null && ops.containsKey('history')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['history'],
        '$prefix/history',
        violations,
      );
      historyValue = (() {
        final historyDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/history',
            violations,
          );
          return map == null
              ? null
              : HistoryEntryList.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<HistoryEntryList?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(error.violations, '$prefix/history'),
                  );
                  return null;
                });
        })();
        return historyDecoded == null
            ? null
            : PatchValue<HistoryEntryList>.set(historyDecoded);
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
    PatchValue<List<OrderLine>>? linesValue;
    if (ops != null && ops.containsKey('lines')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['lines'],
        '$prefix/lines',
        violations,
      );
      linesValue = (() {
        final linesDecoded = ZorphyPatchWire.listValue<OrderLine>(
          rawValue,
          '$prefix/lines',
          violations,
          (element, elementPath, violations) => (() {
            final map = ZorphyPatchWire.asObject(
              element,
              elementPath,
              violations,
            );
            return map == null
                ? null
                : OrderLine.fromWire(
                    map,
                    mode: mode,
                    maxDepth: maxDepth,
                    depth: (depth) + 1,
                  ).fold<OrderLine?>((decoded) => decoded, (error) {
                    violations.addAll(
                      ZorphyPatchWire.prefix(error.violations, elementPath),
                    );
                    return null;
                  });
          })(),
        );
        return linesDecoded == null
            ? null
            : PatchValue<List<OrderLine>>.set(linesDecoded);
      })();
    }
    PatchValue<DateTime?>? orderPlacedAtValue;
    if (ops != null && ops.containsKey('orderPlacedAt')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['orderPlacedAt'],
        '$prefix/orderPlacedAt',
        violations,
      );
      orderPlacedAtValue = (() {
        if (rawValue == null) return PatchValue<DateTime?>.set(null);
        final orderPlacedAtDecoded = ZorphyPatchWire.asDateTime(
          rawValue,
          '$prefix/orderPlacedAt',
          violations,
        );
        return orderPlacedAtDecoded == null
            ? null
            : PatchValue<DateTime?>.set(orderPlacedAtDecoded);
      })();
    }
    PatchValue<List<Payment>?>? paymentsValue;
    if (ops != null && ops.containsKey('payments')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['payments'],
        '$prefix/payments',
        violations,
      );
      paymentsValue = (() {
        if (rawValue == null) return PatchValue<List<Payment>?>.set(null);
        final paymentsDecoded = ZorphyPatchWire.listValue<Payment>(
          rawValue,
          '$prefix/payments',
          violations,
          (element, elementPath, violations) => (() {
            final map = ZorphyPatchWire.asObject(
              element,
              elementPath,
              violations,
            );
            return map == null
                ? null
                : Payment.fromWire(
                    map,
                    mode: mode,
                    maxDepth: maxDepth,
                    depth: (depth) + 1,
                  ).fold<Payment?>((decoded) => decoded, (error) {
                    violations.addAll(
                      ZorphyPatchWire.prefix(error.violations, elementPath),
                    );
                    return null;
                  });
          })(),
        );
        return paymentsDecoded == null
            ? null
            : PatchValue<List<Payment>?>.set(paymentsDecoded);
      })();
    }
    PatchValue<List<Promotion>>? promotionsValue;
    if (ops != null && ops.containsKey('promotions')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['promotions'],
        '$prefix/promotions',
        violations,
      );
      promotionsValue = (() {
        final promotionsDecoded = ZorphyPatchWire.listValue<Promotion>(
          rawValue,
          '$prefix/promotions',
          violations,
          (element, elementPath, violations) => (() {
            final map = ZorphyPatchWire.asObject(
              element,
              elementPath,
              violations,
            );
            return map == null
                ? null
                : Promotion.fromWire(
                    map,
                    mode: mode,
                    maxDepth: maxDepth,
                    depth: (depth) + 1,
                  ).fold<Promotion?>((decoded) => decoded, (error) {
                    violations.addAll(
                      ZorphyPatchWire.prefix(error.violations, elementPath),
                    );
                    return null;
                  });
          })(),
        );
        return promotionsDecoded == null
            ? null
            : PatchValue<List<Promotion>>.set(promotionsDecoded);
      })();
    }
    PatchValue<ZfaMoney>? shippingValue;
    if (ops != null && ops.containsKey('shipping')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['shipping'],
        '$prefix/shipping',
        violations,
      );
      shippingValue = (() {
        final shippingDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/shipping',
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
                      '$prefix/shipping',
                    ),
                  );
                  return null;
                });
        })();
        return shippingDecoded == null
            ? null
            : PatchValue<ZfaMoney>.set(shippingDecoded);
      })();
    }
    PatchValue<OrderAddress?>? shippingAddressValue;
    if (ops != null && ops.containsKey('shippingAddress')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['shippingAddress'],
        '$prefix/shippingAddress',
        violations,
      );
      shippingAddressValue = (() {
        if (rawValue == null) return PatchValue<OrderAddress?>.set(null);
        final shippingAddressDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/shippingAddress',
            violations,
          );
          return map == null
              ? null
              : OrderAddress.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<OrderAddress?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(
                      error.violations,
                      '$prefix/shippingAddress',
                    ),
                  );
                  return null;
                });
        })();
        return shippingAddressDecoded == null
            ? null
            : PatchValue<OrderAddress?>.set(shippingAddressDecoded);
      })();
    }
    PatchValue<List<ShippingLine>>? shippingLinesValue;
    if (ops != null && ops.containsKey('shippingLines')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['shippingLines'],
        '$prefix/shippingLines',
        violations,
      );
      shippingLinesValue = (() {
        final shippingLinesDecoded = ZorphyPatchWire.listValue<ShippingLine>(
          rawValue,
          '$prefix/shippingLines',
          violations,
          (element, elementPath, violations) => (() {
            final map = ZorphyPatchWire.asObject(
              element,
              elementPath,
              violations,
            );
            return map == null
                ? null
                : ShippingLine.fromWire(
                    map,
                    mode: mode,
                    maxDepth: maxDepth,
                    depth: (depth) + 1,
                  ).fold<ShippingLine?>((decoded) => decoded, (error) {
                    violations.addAll(
                      ZorphyPatchWire.prefix(error.violations, elementPath),
                    );
                    return null;
                  });
          })(),
        );
        return shippingLinesDecoded == null
            ? null
            : PatchValue<List<ShippingLine>>.set(shippingLinesDecoded);
      })();
    }
    PatchValue<ZfaMoney>? shippingWithTaxValue;
    if (ops != null && ops.containsKey('shippingWithTax')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['shippingWithTax'],
        '$prefix/shippingWithTax',
        violations,
      );
      shippingWithTaxValue = (() {
        final shippingWithTaxDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/shippingWithTax',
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
                      '$prefix/shippingWithTax',
                    ),
                  );
                  return null;
                });
        })();
        return shippingWithTaxDecoded == null
            ? null
            : PatchValue<ZfaMoney>.set(shippingWithTaxDecoded);
      })();
    }
    PatchValue<String>? stateValue;
    if (ops != null && ops.containsKey('state')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['state'],
        '$prefix/state',
        violations,
      );
      stateValue = (() {
        final stateDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/state',
          violations,
        );
        return stateDecoded == null
            ? null
            : PatchValue<String>.set(stateDecoded);
      })();
    }
    PatchValue<ZfaMoney>? subTotalValue;
    if (ops != null && ops.containsKey('subTotal')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['subTotal'],
        '$prefix/subTotal',
        violations,
      );
      subTotalValue = (() {
        final subTotalDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/subTotal',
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
                      '$prefix/subTotal',
                    ),
                  );
                  return null;
                });
        })();
        return subTotalDecoded == null
            ? null
            : PatchValue<ZfaMoney>.set(subTotalDecoded);
      })();
    }
    PatchValue<ZfaMoney>? subTotalWithTaxValue;
    if (ops != null && ops.containsKey('subTotalWithTax')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['subTotalWithTax'],
        '$prefix/subTotalWithTax',
        violations,
      );
      subTotalWithTaxValue = (() {
        final subTotalWithTaxDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/subTotalWithTax',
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
                      '$prefix/subTotalWithTax',
                    ),
                  );
                  return null;
                });
        })();
        return subTotalWithTaxDecoded == null
            ? null
            : PatchValue<ZfaMoney>.set(subTotalWithTaxDecoded);
      })();
    }
    PatchValue<List<Surcharge>>? surchargesValue;
    if (ops != null && ops.containsKey('surcharges')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['surcharges'],
        '$prefix/surcharges',
        violations,
      );
      surchargesValue = (() {
        final surchargesDecoded = ZorphyPatchWire.listValue<Surcharge>(
          rawValue,
          '$prefix/surcharges',
          violations,
          (element, elementPath, violations) => (() {
            final map = ZorphyPatchWire.asObject(
              element,
              elementPath,
              violations,
            );
            return map == null
                ? null
                : Surcharge.fromWire(
                    map,
                    mode: mode,
                    maxDepth: maxDepth,
                    depth: (depth) + 1,
                  ).fold<Surcharge?>((decoded) => decoded, (error) {
                    violations.addAll(
                      ZorphyPatchWire.prefix(error.violations, elementPath),
                    );
                    return null;
                  });
          })(),
        );
        return surchargesDecoded == null
            ? null
            : PatchValue<List<Surcharge>>.set(surchargesDecoded);
      })();
    }
    PatchValue<List<OrderTaxSummary>>? taxSummaryValue;
    if (ops != null && ops.containsKey('taxSummary')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['taxSummary'],
        '$prefix/taxSummary',
        violations,
      );
      taxSummaryValue = (() {
        final taxSummaryDecoded = ZorphyPatchWire.listValue<OrderTaxSummary>(
          rawValue,
          '$prefix/taxSummary',
          violations,
          (element, elementPath, violations) => (() {
            final map = ZorphyPatchWire.asObject(
              element,
              elementPath,
              violations,
            );
            return map == null
                ? null
                : OrderTaxSummary.fromWire(
                    map,
                    mode: mode,
                    maxDepth: maxDepth,
                    depth: (depth) + 1,
                  ).fold<OrderTaxSummary?>((decoded) => decoded, (error) {
                    violations.addAll(
                      ZorphyPatchWire.prefix(error.violations, elementPath),
                    );
                    return null;
                  });
          })(),
        );
        return taxSummaryDecoded == null
            ? null
            : PatchValue<List<OrderTaxSummary>>.set(taxSummaryDecoded);
      })();
    }
    PatchValue<ZfaMoney>? totalValue;
    if (ops != null && ops.containsKey('total')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['total'],
        '$prefix/total',
        violations,
      );
      totalValue = (() {
        final totalDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/total',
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
                    ZorphyPatchWire.prefix(error.violations, '$prefix/total'),
                  );
                  return null;
                });
        })();
        return totalDecoded == null
            ? null
            : PatchValue<ZfaMoney>.set(totalDecoded);
      })();
    }
    PatchValue<int>? totalQuantityValue;
    if (ops != null && ops.containsKey('totalQuantity')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['totalQuantity'],
        '$prefix/totalQuantity',
        violations,
      );
      totalQuantityValue = (() {
        final totalQuantityDecoded = ZorphyPatchWire.as<int>(
          rawValue,
          '$prefix/totalQuantity',
          violations,
        );
        return totalQuantityDecoded == null
            ? null
            : PatchValue<int>.set(totalQuantityDecoded);
      })();
    }
    PatchValue<ZfaMoney>? totalWithTaxValue;
    if (ops != null && ops.containsKey('totalWithTax')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['totalWithTax'],
        '$prefix/totalWithTax',
        violations,
      );
      totalWithTaxValue = (() {
        final totalWithTaxDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/totalWithTax',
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
                      '$prefix/totalWithTax',
                    ),
                  );
                  return null;
                });
        })();
        return totalWithTaxDecoded == null
            ? null
            : PatchValue<ZfaMoney>.set(totalWithTaxDecoded);
      })();
    }
    PatchValue<OrderType>? typeValue;
    if (ops != null && ops.containsKey('type')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['type'],
        '$prefix/type',
        violations,
      );
      typeValue = (() {
        final typeDecoded = ZorphyPatchWire.enumByName<OrderType>(
          OrderType.values,
          rawValue,
          '$prefix/type',
          violations,
          mode: mode,
        );
        return typeDecoded == null
            ? null
            : PatchValue<OrderType>.set(typeDecoded);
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
      return BoundaryErr<OrderPatch>(
        targetType: 'OrderPatch',
        violations: violations,
      );
    }
    return BoundaryOk<OrderPatch>(
      OrderPatch(
        active: activeValue ?? const PatchValue<bool>.unchanged(),
        billingAddress:
            billingAddressValue ?? const PatchValue<OrderAddress?>.unchanged(),
        code: codeValue ?? const PatchValue<String>.unchanged(),
        couponCodes:
            couponCodesValue ?? const PatchValue<List<String>>.unchanged(),
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        currencyCode:
            currencyCodeValue ?? const PatchValue<CurrencyCode>.unchanged(),
        customFields:
            customFieldsValue ?? const PatchValue<Object?>.unchanged(),
        customer: customerValue ?? const PatchValue<Customer?>.unchanged(),
        discounts:
            discountsValue ?? const PatchValue<List<Discount>>.unchanged(),
        fulfillments:
            fulfillmentsValue ??
            const PatchValue<List<Fulfillment>?>.unchanged(),
        history: historyValue ?? const PatchValue<HistoryEntryList>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        lines: linesValue ?? const PatchValue<List<OrderLine>>.unchanged(),
        orderPlacedAt:
            orderPlacedAtValue ?? const PatchValue<DateTime?>.unchanged(),
        payments: paymentsValue ?? const PatchValue<List<Payment>?>.unchanged(),
        promotions:
            promotionsValue ?? const PatchValue<List<Promotion>>.unchanged(),
        shipping: shippingValue ?? const PatchValue<ZfaMoney>.unchanged(),
        shippingAddress:
            shippingAddressValue ?? const PatchValue<OrderAddress?>.unchanged(),
        shippingLines:
            shippingLinesValue ??
            const PatchValue<List<ShippingLine>>.unchanged(),
        shippingWithTax:
            shippingWithTaxValue ?? const PatchValue<ZfaMoney>.unchanged(),
        state: stateValue ?? const PatchValue<String>.unchanged(),
        subTotal: subTotalValue ?? const PatchValue<ZfaMoney>.unchanged(),
        subTotalWithTax:
            subTotalWithTaxValue ?? const PatchValue<ZfaMoney>.unchanged(),
        surcharges:
            surchargesValue ?? const PatchValue<List<Surcharge>>.unchanged(),
        taxSummary:
            taxSummaryValue ??
            const PatchValue<List<OrderTaxSummary>>.unchanged(),
        total: totalValue ?? const PatchValue<ZfaMoney>.unchanged(),
        totalQuantity: totalQuantityValue ?? const PatchValue<int>.unchanged(),
        totalWithTax:
            totalWithTaxValue ?? const PatchValue<ZfaMoney>.unchanged(),
        type: typeValue ?? const PatchValue<OrderType>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
      ),
    );
  }
}

class OrderMockData {
  OrderMockData._();

  static Order single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'OrderMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return Order.fromTrusted(
      active: seed.isEven,
      billingAddress: OrderAddressMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      code: 'code-${seed}',
      couponCodes: ['couponcodes-${seed}'],
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      currencyCode: CurrencyCode.values[seed % CurrencyCode.values.length],
      customer: CustomerMockData.maybeSingle(seed: seed, depth: depth + 1),
      discounts: [?DiscountMockData.maybeSingle(seed: seed, depth: depth + 1)],
      fulfillments: [
        ?FulfillmentMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      history: HistoryEntryListMockData.single(seed: seed, depth: depth + 1),
      id: 'id-${seed}',
      lines: [?OrderLineMockData.maybeSingle(seed: seed, depth: depth + 1)],
      orderPlacedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 126)),
      payments: [?PaymentMockData.maybeSingle(seed: seed, depth: depth + 1)],
      promotions: [
        ?PromotionMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      shipping: ZfaMoneyMockData.single(seed: seed, depth: depth + 1),
      shippingAddress: OrderAddressMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      shippingLines: [
        ?ShippingLineMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      shippingWithTax: ZfaMoneyMockData.single(seed: seed, depth: depth + 1),
      state: 'state-${seed}',
      subTotal: ZfaMoneyMockData.single(seed: seed, depth: depth + 1),
      subTotalWithTax: ZfaMoneyMockData.single(seed: seed, depth: depth + 1),
      surcharges: [
        ?SurchargeMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      taxSummary: [
        ?OrderTaxSummaryMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      total: ZfaMoneyMockData.single(seed: seed, depth: depth + 1),
      totalQuantity: seed % 97 + 151,
      totalWithTax: ZfaMoneyMockData.single(seed: seed, depth: depth + 1),
      type: OrderType.values[seed % OrderType.values.length],
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static Order? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<Order> list({int count = 10}) {
    return List<Order>.generate(count, (index) => single(seed: index));
  }

  static OrderPatch samplePatch() {
    var patch = OrderPatch();
    patch = patch.withActive(0.isEven);
    patch = patch.withCode('code-${0}');
    patch = patch.withCouponCodes(['couponcodes-${0}']);
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withCurrencyCode(
      CurrencyCode.values[0 % CurrencyCode.values.length],
    );
    patch = patch.withId('id-${0}');
    patch = patch.withOrderPlacedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 126)),
    );
    patch = patch.withShipping(ZfaMoneyMockData.single(seed: 0, depth: 1));
    patch = patch.withShippingWithTax(
      ZfaMoneyMockData.single(seed: 0, depth: 1),
    );
    patch = patch.withState('state-${0}');
    patch = patch.withSubTotal(ZfaMoneyMockData.single(seed: 0, depth: 1));
    patch = patch.withSubTotalWithTax(
      ZfaMoneyMockData.single(seed: 0, depth: 1),
    );
    patch = patch.withTotal(ZfaMoneyMockData.single(seed: 0, depth: 1));
    patch = patch.withTotalQuantity(0 % 97 + 151);
    patch = patch.withTotalWithTax(ZfaMoneyMockData.single(seed: 0, depth: 1));
    patch = patch.withType(OrderType.values[0 % OrderType.values.length]);
    patch = patch.withUpdatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 334)),
    );
    return patch;
  }
}

class OrderWireFixtures {
  OrderWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return OrderMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('active'));
    maps.add(Map<String, Object?>.of(base)..['active'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..remove('code'));
    maps.add(Map<String, Object?>.of(base)..['code'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('couponCodes'));
    maps.add(Map<String, Object?>.of(base)..['couponCodes'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('currencyCode'));
    maps.add(Map<String, Object?>.of(base)..remove('discounts'));
    maps.add(Map<String, Object?>.of(base)..['discounts'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..['fulfillments'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('history'));
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('lines'));
    maps.add(Map<String, Object?>.of(base)..['lines'] = 'not-a-list');
    maps.add(
      Map<String, Object?>.of(base)..['orderPlacedAt'] = 'not-a-datetime',
    );
    maps.add(Map<String, Object?>.of(base)..['payments'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('promotions'));
    maps.add(Map<String, Object?>.of(base)..['promotions'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('shipping'));
    maps.add(Map<String, Object?>.of(base)..remove('shippingLines'));
    maps.add(Map<String, Object?>.of(base)..['shippingLines'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('shippingWithTax'));
    maps.add(Map<String, Object?>.of(base)..remove('state'));
    maps.add(Map<String, Object?>.of(base)..['state'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('subTotal'));
    maps.add(Map<String, Object?>.of(base)..remove('subTotalWithTax'));
    maps.add(Map<String, Object?>.of(base)..remove('surcharges'));
    maps.add(Map<String, Object?>.of(base)..['surcharges'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('taxSummary'));
    maps.add(Map<String, Object?>.of(base)..['taxSummary'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('total'));
    maps.add(Map<String, Object?>.of(base)..remove('totalQuantity'));
    maps.add(Map<String, Object?>.of(base)..['totalQuantity'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('totalWithTax'));
    maps.add(Map<String, Object?>.of(base)..remove('type'));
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

/// Typed lenses over [Order] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `Order.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class OrderLenses {
  const OrderLenses();

  ZorphyLens<Order, bool> get active => const ZorphyLens<Order, bool>(
    path: Order.activePointer,
    get: _getActive,
    set: _setActive,
  );

  static bool _getActive(Order root) => root.active;

  static Order _setActive(Order root, bool value) =>
      root.copyWith(active: value);

  ZorphyLens<Order, OrderAddress?> get billingAddress =>
      const ZorphyLens<Order, OrderAddress?>(
        path: Order.billingAddressPointer,
        get: _getBillingAddress,
        set: _setBillingAddress,
      );

  static OrderAddress? _getBillingAddress(Order root) => root.billingAddress;

  static Order _setBillingAddress(Order root, OrderAddress? value) =>
      root.copyWith(billingAddress: value);

  ZorphyLens<Order, String> get code => const ZorphyLens<Order, String>(
    path: Order.codePointer,
    get: _getCode,
    set: _setCode,
  );

  static String _getCode(Order root) => root.code;

  static Order _setCode(Order root, String value) => root.copyWith(code: value);

  ZorphyLens<Order, List<String>> get couponCodes =>
      const ZorphyLens<Order, List<String>>(
        path: Order.couponCodesPointer,
        get: _getCouponCodes,
        set: _setCouponCodes,
      );

  static List<String> _getCouponCodes(Order root) => root.couponCodes;

  static Order _setCouponCodes(Order root, List<String> value) =>
      root.copyWith(couponCodes: value);

  ZorphyLens<Order, DateTime> get createdAt =>
      const ZorphyLens<Order, DateTime>(
        path: Order.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(Order root) => root.createdAt;

  static Order _setCreatedAt(Order root, DateTime value) =>
      root.copyWith(createdAt: value);

  ZorphyLens<Order, CurrencyCode> get currencyCode =>
      const ZorphyLens<Order, CurrencyCode>(
        path: Order.currencyCodePointer,
        get: _getCurrencyCode,
        set: _setCurrencyCode,
      );

  static CurrencyCode _getCurrencyCode(Order root) => root.currencyCode;

  static Order _setCurrencyCode(Order root, CurrencyCode value) =>
      root.copyWith(currencyCode: value);

  ZorphyLens<Order, Object?> get customFields =>
      const ZorphyLens<Order, Object?>(
        path: Order.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static Object? _getCustomFields(Order root) => root.customFields;

  static Order _setCustomFields(Order root, Object? value) =>
      root.copyWith(customFields: value);

  ZorphyLens<Order, Customer?> get customer =>
      const ZorphyLens<Order, Customer?>(
        path: Order.customerPointer,
        get: _getCustomer,
        set: _setCustomer,
      );

  static Customer? _getCustomer(Order root) => root.customer;

  static Order _setCustomer(Order root, Customer? value) =>
      root.copyWith(customer: value);

  ZorphyLens<Order, List<Discount>> get discounts =>
      const ZorphyLens<Order, List<Discount>>(
        path: Order.discountsPointer,
        get: _getDiscounts,
        set: _setDiscounts,
      );

  static List<Discount> _getDiscounts(Order root) => root.discounts;

  static Order _setDiscounts(Order root, List<Discount> value) =>
      root.copyWith(discounts: value);

  ZorphyLens<Order, List<Fulfillment>?> get fulfillments =>
      const ZorphyLens<Order, List<Fulfillment>?>(
        path: Order.fulfillmentsPointer,
        get: _getFulfillments,
        set: _setFulfillments,
      );

  static List<Fulfillment>? _getFulfillments(Order root) => root.fulfillments;

  static Order _setFulfillments(Order root, List<Fulfillment>? value) =>
      root.copyWith(fulfillments: value);

  ZorphyLens<Order, HistoryEntryList> get history =>
      const ZorphyLens<Order, HistoryEntryList>(
        path: Order.historyPointer,
        get: _getHistory,
        set: _setHistory,
      );

  static HistoryEntryList _getHistory(Order root) => root.history;

  static Order _setHistory(Order root, HistoryEntryList value) =>
      root.copyWith(history: value);

  ZorphyLens<Order, String> get id => const ZorphyLens<Order, String>(
    path: Order.idPointer,
    get: _getId,
    set: _setId,
  );

  static String _getId(Order root) => root.id;

  static Order _setId(Order root, String value) => root.copyWith(id: value);

  ZorphyLens<Order, List<OrderLine>> get lines =>
      const ZorphyLens<Order, List<OrderLine>>(
        path: Order.linesPointer,
        get: _getLines,
        set: _setLines,
      );

  static List<OrderLine> _getLines(Order root) => root.lines;

  static Order _setLines(Order root, List<OrderLine> value) =>
      root.copyWith(lines: value);

  ZorphyLens<Order, DateTime?> get orderPlacedAt =>
      const ZorphyLens<Order, DateTime?>(
        path: Order.orderPlacedAtPointer,
        get: _getOrderPlacedAt,
        set: _setOrderPlacedAt,
      );

  static DateTime? _getOrderPlacedAt(Order root) => root.orderPlacedAt;

  static Order _setOrderPlacedAt(Order root, DateTime? value) =>
      root.copyWith(orderPlacedAt: value);

  ZorphyLens<Order, List<Payment>?> get payments =>
      const ZorphyLens<Order, List<Payment>?>(
        path: Order.paymentsPointer,
        get: _getPayments,
        set: _setPayments,
      );

  static List<Payment>? _getPayments(Order root) => root.payments;

  static Order _setPayments(Order root, List<Payment>? value) =>
      root.copyWith(payments: value);

  ZorphyLens<Order, List<Promotion>> get promotions =>
      const ZorphyLens<Order, List<Promotion>>(
        path: Order.promotionsPointer,
        get: _getPromotions,
        set: _setPromotions,
      );

  static List<Promotion> _getPromotions(Order root) => root.promotions;

  static Order _setPromotions(Order root, List<Promotion> value) =>
      root.copyWith(promotions: value);

  ZorphyLens<Order, ZfaMoney> get shipping => const ZorphyLens<Order, ZfaMoney>(
    path: Order.shippingPointer,
    get: _getShipping,
    set: _setShipping,
  );

  static ZfaMoney _getShipping(Order root) => root.shipping;

  static Order _setShipping(Order root, ZfaMoney value) =>
      root.copyWith(shipping: value);

  ZorphyLens<Order, OrderAddress?> get shippingAddress =>
      const ZorphyLens<Order, OrderAddress?>(
        path: Order.shippingAddressPointer,
        get: _getShippingAddress,
        set: _setShippingAddress,
      );

  static OrderAddress? _getShippingAddress(Order root) => root.shippingAddress;

  static Order _setShippingAddress(Order root, OrderAddress? value) =>
      root.copyWith(shippingAddress: value);

  ZorphyLens<Order, List<ShippingLine>> get shippingLines =>
      const ZorphyLens<Order, List<ShippingLine>>(
        path: Order.shippingLinesPointer,
        get: _getShippingLines,
        set: _setShippingLines,
      );

  static List<ShippingLine> _getShippingLines(Order root) => root.shippingLines;

  static Order _setShippingLines(Order root, List<ShippingLine> value) =>
      root.copyWith(shippingLines: value);

  ZorphyLens<Order, ZfaMoney> get shippingWithTax =>
      const ZorphyLens<Order, ZfaMoney>(
        path: Order.shippingWithTaxPointer,
        get: _getShippingWithTax,
        set: _setShippingWithTax,
      );

  static ZfaMoney _getShippingWithTax(Order root) => root.shippingWithTax;

  static Order _setShippingWithTax(Order root, ZfaMoney value) =>
      root.copyWith(shippingWithTax: value);

  ZorphyLens<Order, String> get state => const ZorphyLens<Order, String>(
    path: Order.statePointer,
    get: _getState,
    set: _setState,
  );

  static String _getState(Order root) => root.state;

  static Order _setState(Order root, String value) =>
      root.copyWith(state: value);

  ZorphyLens<Order, ZfaMoney> get subTotal => const ZorphyLens<Order, ZfaMoney>(
    path: Order.subTotalPointer,
    get: _getSubTotal,
    set: _setSubTotal,
  );

  static ZfaMoney _getSubTotal(Order root) => root.subTotal;

  static Order _setSubTotal(Order root, ZfaMoney value) =>
      root.copyWith(subTotal: value);

  ZorphyLens<Order, ZfaMoney> get subTotalWithTax =>
      const ZorphyLens<Order, ZfaMoney>(
        path: Order.subTotalWithTaxPointer,
        get: _getSubTotalWithTax,
        set: _setSubTotalWithTax,
      );

  static ZfaMoney _getSubTotalWithTax(Order root) => root.subTotalWithTax;

  static Order _setSubTotalWithTax(Order root, ZfaMoney value) =>
      root.copyWith(subTotalWithTax: value);

  ZorphyLens<Order, List<Surcharge>> get surcharges =>
      const ZorphyLens<Order, List<Surcharge>>(
        path: Order.surchargesPointer,
        get: _getSurcharges,
        set: _setSurcharges,
      );

  static List<Surcharge> _getSurcharges(Order root) => root.surcharges;

  static Order _setSurcharges(Order root, List<Surcharge> value) =>
      root.copyWith(surcharges: value);

  ZorphyLens<Order, List<OrderTaxSummary>> get taxSummary =>
      const ZorphyLens<Order, List<OrderTaxSummary>>(
        path: Order.taxSummaryPointer,
        get: _getTaxSummary,
        set: _setTaxSummary,
      );

  static List<OrderTaxSummary> _getTaxSummary(Order root) => root.taxSummary;

  static Order _setTaxSummary(Order root, List<OrderTaxSummary> value) =>
      root.copyWith(taxSummary: value);

  ZorphyLens<Order, ZfaMoney> get total => const ZorphyLens<Order, ZfaMoney>(
    path: Order.totalPointer,
    get: _getTotal,
    set: _setTotal,
  );

  static ZfaMoney _getTotal(Order root) => root.total;

  static Order _setTotal(Order root, ZfaMoney value) =>
      root.copyWith(total: value);

  ZorphyLens<Order, int> get totalQuantity => const ZorphyLens<Order, int>(
    path: Order.totalQuantityPointer,
    get: _getTotalQuantity,
    set: _setTotalQuantity,
  );

  static int _getTotalQuantity(Order root) => root.totalQuantity;

  static Order _setTotalQuantity(Order root, int value) =>
      root.copyWith(totalQuantity: value);

  ZorphyLens<Order, ZfaMoney> get totalWithTax =>
      const ZorphyLens<Order, ZfaMoney>(
        path: Order.totalWithTaxPointer,
        get: _getTotalWithTax,
        set: _setTotalWithTax,
      );

  static ZfaMoney _getTotalWithTax(Order root) => root.totalWithTax;

  static Order _setTotalWithTax(Order root, ZfaMoney value) =>
      root.copyWith(totalWithTax: value);

  ZorphyLens<Order, OrderType> get type => const ZorphyLens<Order, OrderType>(
    path: Order.typePointer,
    get: _getType,
    set: _setType,
  );

  static OrderType _getType(Order root) => root.type;

  static Order _setType(Order root, OrderType value) =>
      root.copyWith(type: value);

  ZorphyLens<Order, DateTime> get updatedAt =>
      const ZorphyLens<Order, DateTime>(
        path: Order.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(Order root) => root.updatedAt;

  static Order _setUpdatedAt(Order root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [Order] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `OrderFields.all`.
abstract final class OrderFields {
  static const ZorphyField<Order, bool> active = ZorphyField<Order, bool>(
    name: 'active',
    jsonKey: 'active',
    pointer: Order.activePointer,
    get: _getActive,
    set: _setActive,
  );

  static const ZorphyField<Order, OrderAddress?> billingAddress =
      ZorphyField<Order, OrderAddress?>(
        name: 'billingAddress',
        jsonKey: 'billingAddress',
        pointer: Order.billingAddressPointer,
        get: _getBillingAddress,
        set: _setBillingAddress,
      );

  static const ZorphyField<Order, String> code = ZorphyField<Order, String>(
    name: 'code',
    jsonKey: 'code',
    pointer: Order.codePointer,
    get: _getCode,
    set: _setCode,
  );

  static const ZorphyField<Order, List<String>> couponCodes =
      ZorphyField<Order, List<String>>(
        name: 'couponCodes',
        jsonKey: 'couponCodes',
        pointer: Order.couponCodesPointer,
        get: _getCouponCodes,
        set: _setCouponCodes,
      );

  static const ZorphyField<Order, DateTime> createdAt =
      ZorphyField<Order, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: Order.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<Order, CurrencyCode> currencyCode =
      ZorphyField<Order, CurrencyCode>(
        name: 'currencyCode',
        jsonKey: 'currencyCode',
        pointer: Order.currencyCodePointer,
        get: _getCurrencyCode,
        set: _setCurrencyCode,
      );

  static const ZorphyField<Order, Object?> customFields =
      ZorphyField<Order, Object?>(
        name: 'customFields',
        jsonKey: 'customFields',
        pointer: Order.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static const ZorphyField<Order, Customer?> customer =
      ZorphyField<Order, Customer?>(
        name: 'customer',
        jsonKey: 'customer',
        pointer: Order.customerPointer,
        get: _getCustomer,
        set: _setCustomer,
      );

  static const ZorphyField<Order, List<Discount>> discounts =
      ZorphyField<Order, List<Discount>>(
        name: 'discounts',
        jsonKey: 'discounts',
        pointer: Order.discountsPointer,
        get: _getDiscounts,
        set: _setDiscounts,
      );

  static const ZorphyField<Order, List<Fulfillment>?> fulfillments =
      ZorphyField<Order, List<Fulfillment>?>(
        name: 'fulfillments',
        jsonKey: 'fulfillments',
        pointer: Order.fulfillmentsPointer,
        get: _getFulfillments,
        set: _setFulfillments,
      );

  static const ZorphyField<Order, HistoryEntryList> history =
      ZorphyField<Order, HistoryEntryList>(
        name: 'history',
        jsonKey: 'history',
        pointer: Order.historyPointer,
        get: _getHistory,
        set: _setHistory,
      );

  static const ZorphyField<Order, String> id = ZorphyField<Order, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: Order.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<Order, List<OrderLine>> lines =
      ZorphyField<Order, List<OrderLine>>(
        name: 'lines',
        jsonKey: 'lines',
        pointer: Order.linesPointer,
        get: _getLines,
        set: _setLines,
      );

  static const ZorphyField<Order, DateTime?> orderPlacedAt =
      ZorphyField<Order, DateTime?>(
        name: 'orderPlacedAt',
        jsonKey: 'orderPlacedAt',
        pointer: Order.orderPlacedAtPointer,
        get: _getOrderPlacedAt,
        set: _setOrderPlacedAt,
      );

  static const ZorphyField<Order, List<Payment>?> payments =
      ZorphyField<Order, List<Payment>?>(
        name: 'payments',
        jsonKey: 'payments',
        pointer: Order.paymentsPointer,
        get: _getPayments,
        set: _setPayments,
      );

  static const ZorphyField<Order, List<Promotion>> promotions =
      ZorphyField<Order, List<Promotion>>(
        name: 'promotions',
        jsonKey: 'promotions',
        pointer: Order.promotionsPointer,
        get: _getPromotions,
        set: _setPromotions,
      );

  static const ZorphyField<Order, ZfaMoney> shipping =
      ZorphyField<Order, ZfaMoney>(
        name: 'shipping',
        jsonKey: 'shipping',
        pointer: Order.shippingPointer,
        get: _getShipping,
        set: _setShipping,
      );

  static const ZorphyField<Order, OrderAddress?> shippingAddress =
      ZorphyField<Order, OrderAddress?>(
        name: 'shippingAddress',
        jsonKey: 'shippingAddress',
        pointer: Order.shippingAddressPointer,
        get: _getShippingAddress,
        set: _setShippingAddress,
      );

  static const ZorphyField<Order, List<ShippingLine>> shippingLines =
      ZorphyField<Order, List<ShippingLine>>(
        name: 'shippingLines',
        jsonKey: 'shippingLines',
        pointer: Order.shippingLinesPointer,
        get: _getShippingLines,
        set: _setShippingLines,
      );

  static const ZorphyField<Order, ZfaMoney> shippingWithTax =
      ZorphyField<Order, ZfaMoney>(
        name: 'shippingWithTax',
        jsonKey: 'shippingWithTax',
        pointer: Order.shippingWithTaxPointer,
        get: _getShippingWithTax,
        set: _setShippingWithTax,
      );

  static const ZorphyField<Order, String> state = ZorphyField<Order, String>(
    name: 'state',
    jsonKey: 'state',
    pointer: Order.statePointer,
    get: _getState,
    set: _setState,
  );

  static const ZorphyField<Order, ZfaMoney> subTotal =
      ZorphyField<Order, ZfaMoney>(
        name: 'subTotal',
        jsonKey: 'subTotal',
        pointer: Order.subTotalPointer,
        get: _getSubTotal,
        set: _setSubTotal,
      );

  static const ZorphyField<Order, ZfaMoney> subTotalWithTax =
      ZorphyField<Order, ZfaMoney>(
        name: 'subTotalWithTax',
        jsonKey: 'subTotalWithTax',
        pointer: Order.subTotalWithTaxPointer,
        get: _getSubTotalWithTax,
        set: _setSubTotalWithTax,
      );

  static const ZorphyField<Order, List<Surcharge>> surcharges =
      ZorphyField<Order, List<Surcharge>>(
        name: 'surcharges',
        jsonKey: 'surcharges',
        pointer: Order.surchargesPointer,
        get: _getSurcharges,
        set: _setSurcharges,
      );

  static const ZorphyField<Order, List<OrderTaxSummary>> taxSummary =
      ZorphyField<Order, List<OrderTaxSummary>>(
        name: 'taxSummary',
        jsonKey: 'taxSummary',
        pointer: Order.taxSummaryPointer,
        get: _getTaxSummary,
        set: _setTaxSummary,
      );

  static const ZorphyField<Order, ZfaMoney> total =
      ZorphyField<Order, ZfaMoney>(
        name: 'total',
        jsonKey: 'total',
        pointer: Order.totalPointer,
        get: _getTotal,
        set: _setTotal,
      );

  static const ZorphyField<Order, int> totalQuantity = ZorphyField<Order, int>(
    name: 'totalQuantity',
    jsonKey: 'totalQuantity',
    pointer: Order.totalQuantityPointer,
    get: _getTotalQuantity,
    set: _setTotalQuantity,
  );

  static const ZorphyField<Order, ZfaMoney> totalWithTax =
      ZorphyField<Order, ZfaMoney>(
        name: 'totalWithTax',
        jsonKey: 'totalWithTax',
        pointer: Order.totalWithTaxPointer,
        get: _getTotalWithTax,
        set: _setTotalWithTax,
      );

  static const ZorphyField<Order, OrderType> type =
      ZorphyField<Order, OrderType>(
        name: 'type',
        jsonKey: 'type',
        pointer: Order.typePointer,
        get: _getType,
        set: _setType,
      );

  static const ZorphyField<Order, DateTime> updatedAt =
      ZorphyField<Order, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: Order.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<Order, Object?>> all = List.unmodifiable([
    active.asObject,
    billingAddress.asObject,
    code.asObject,
    couponCodes.asObject,
    createdAt.asObject,
    currencyCode.asObject,
    customFields.asObject,
    customer.asObject,
    discounts.asObject,
    fulfillments.asObject,
    history.asObject,
    id.asObject,
    lines.asObject,
    orderPlacedAt.asObject,
    payments.asObject,
    promotions.asObject,
    shipping.asObject,
    shippingAddress.asObject,
    shippingLines.asObject,
    shippingWithTax.asObject,
    state.asObject,
    subTotal.asObject,
    subTotalWithTax.asObject,
    surcharges.asObject,
    taxSummary.asObject,
    total.asObject,
    totalQuantity.asObject,
    totalWithTax.asObject,
    type.asObject,
    updatedAt.asObject,
  ]);

  static bool _getActive(Order root) => root.active;

  static Order _setActive(Order root, bool value) =>
      root.copyWith(active: value);

  static OrderAddress? _getBillingAddress(Order root) => root.billingAddress;

  static Order _setBillingAddress(Order root, OrderAddress? value) =>
      root.copyWith(billingAddress: value);

  static String _getCode(Order root) => root.code;

  static Order _setCode(Order root, String value) => root.copyWith(code: value);

  static List<String> _getCouponCodes(Order root) => root.couponCodes;

  static Order _setCouponCodes(Order root, List<String> value) =>
      root.copyWith(couponCodes: value);

  static DateTime _getCreatedAt(Order root) => root.createdAt;

  static Order _setCreatedAt(Order root, DateTime value) =>
      root.copyWith(createdAt: value);

  static CurrencyCode _getCurrencyCode(Order root) => root.currencyCode;

  static Order _setCurrencyCode(Order root, CurrencyCode value) =>
      root.copyWith(currencyCode: value);

  static Object? _getCustomFields(Order root) => root.customFields;

  static Order _setCustomFields(Order root, Object? value) =>
      root.copyWith(customFields: value);

  static Customer? _getCustomer(Order root) => root.customer;

  static Order _setCustomer(Order root, Customer? value) =>
      root.copyWith(customer: value);

  static List<Discount> _getDiscounts(Order root) => root.discounts;

  static Order _setDiscounts(Order root, List<Discount> value) =>
      root.copyWith(discounts: value);

  static List<Fulfillment>? _getFulfillments(Order root) => root.fulfillments;

  static Order _setFulfillments(Order root, List<Fulfillment>? value) =>
      root.copyWith(fulfillments: value);

  static HistoryEntryList _getHistory(Order root) => root.history;

  static Order _setHistory(Order root, HistoryEntryList value) =>
      root.copyWith(history: value);

  static String _getId(Order root) => root.id;

  static Order _setId(Order root, String value) => root.copyWith(id: value);

  static List<OrderLine> _getLines(Order root) => root.lines;

  static Order _setLines(Order root, List<OrderLine> value) =>
      root.copyWith(lines: value);

  static DateTime? _getOrderPlacedAt(Order root) => root.orderPlacedAt;

  static Order _setOrderPlacedAt(Order root, DateTime? value) =>
      root.copyWith(orderPlacedAt: value);

  static List<Payment>? _getPayments(Order root) => root.payments;

  static Order _setPayments(Order root, List<Payment>? value) =>
      root.copyWith(payments: value);

  static List<Promotion> _getPromotions(Order root) => root.promotions;

  static Order _setPromotions(Order root, List<Promotion> value) =>
      root.copyWith(promotions: value);

  static ZfaMoney _getShipping(Order root) => root.shipping;

  static Order _setShipping(Order root, ZfaMoney value) =>
      root.copyWith(shipping: value);

  static OrderAddress? _getShippingAddress(Order root) => root.shippingAddress;

  static Order _setShippingAddress(Order root, OrderAddress? value) =>
      root.copyWith(shippingAddress: value);

  static List<ShippingLine> _getShippingLines(Order root) => root.shippingLines;

  static Order _setShippingLines(Order root, List<ShippingLine> value) =>
      root.copyWith(shippingLines: value);

  static ZfaMoney _getShippingWithTax(Order root) => root.shippingWithTax;

  static Order _setShippingWithTax(Order root, ZfaMoney value) =>
      root.copyWith(shippingWithTax: value);

  static String _getState(Order root) => root.state;

  static Order _setState(Order root, String value) =>
      root.copyWith(state: value);

  static ZfaMoney _getSubTotal(Order root) => root.subTotal;

  static Order _setSubTotal(Order root, ZfaMoney value) =>
      root.copyWith(subTotal: value);

  static ZfaMoney _getSubTotalWithTax(Order root) => root.subTotalWithTax;

  static Order _setSubTotalWithTax(Order root, ZfaMoney value) =>
      root.copyWith(subTotalWithTax: value);

  static List<Surcharge> _getSurcharges(Order root) => root.surcharges;

  static Order _setSurcharges(Order root, List<Surcharge> value) =>
      root.copyWith(surcharges: value);

  static List<OrderTaxSummary> _getTaxSummary(Order root) => root.taxSummary;

  static Order _setTaxSummary(Order root, List<OrderTaxSummary> value) =>
      root.copyWith(taxSummary: value);

  static ZfaMoney _getTotal(Order root) => root.total;

  static Order _setTotal(Order root, ZfaMoney value) =>
      root.copyWith(total: value);

  static int _getTotalQuantity(Order root) => root.totalQuantity;

  static Order _setTotalQuantity(Order root, int value) =>
      root.copyWith(totalQuantity: value);

  static ZfaMoney _getTotalWithTax(Order root) => root.totalWithTax;

  static Order _setTotalWithTax(Order root, ZfaMoney value) =>
      root.copyWith(totalWithTax: value);

  static OrderType _getType(Order root) => root.type;

  static Order _setType(Order root, OrderType value) =>
      root.copyWith(type: value);

  static DateTime _getUpdatedAt(Order root) => root.updatedAt;

  static Order _setUpdatedAt(Order root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// The reflection-free descriptor for [Order] (issue #251).
final class _OrderDescriptor
    implements
        ZorphySingleKeyDescriptor<Order>,
        ZorphyPatchWireDecodable<Order>,
        ZorphyKeyMapDigestible<Order>,
        ZorphySingleKeyDigestible<Order> {
  const _OrderDescriptor._();

  static final List<ZorphyDescriptorField<Order, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<Order, Object?>(
      'active',
      (entity) => entity.active,
      (entity, value) => entity.copyWith(active: value as bool),
    )),
    (ZorphyDescriptorField<Order, Object?>(
      'billingAddress',
      (entity) => entity.billingAddress,
      (entity, value) =>
          entity.copyWith(billingAddress: value as OrderAddress?),
    )),
    (ZorphyDescriptorField<Order, Object?>(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
    (ZorphyDescriptorField<Order, Object?>(
      'couponCodes',
      (entity) => entity.couponCodes,
      (entity, value) => entity.copyWith(couponCodes: value as List<String>),
    )),
    (ZorphyDescriptorField<Order, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<Order, Object?>(
      'currencyCode',
      (entity) => entity.currencyCode,
      (entity, value) => entity.copyWith(currencyCode: value as CurrencyCode),
    )),
    (ZorphyDescriptorField<Order, Object?>(
      'customFields',
      (entity) => entity.customFields,
      (entity, value) => entity.copyWith(customFields: value),
    )),
    (ZorphyDescriptorField<Order, Object?>(
      'customer',
      (entity) => entity.customer,
      (entity, value) => entity.copyWith(customer: value as Customer?),
    )),
    (ZorphyDescriptorField<Order, Object?>(
      'discounts',
      (entity) => entity.discounts,
      (entity, value) => entity.copyWith(discounts: value as List<Discount>),
    )),
    (ZorphyDescriptorField<Order, Object?>(
      'fulfillments',
      (entity) => entity.fulfillments,
      (entity, value) =>
          entity.copyWith(fulfillments: value as List<Fulfillment>?),
    )),
    (ZorphyDescriptorField<Order, Object?>(
      'history',
      (entity) => entity.history,
      (entity, value) => entity.copyWith(history: value as HistoryEntryList),
    )),
    (ZorphyDescriptorField<Order, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<Order, Object?>(
      'lines',
      (entity) => entity.lines,
      (entity, value) => entity.copyWith(lines: value as List<OrderLine>),
    )),
    (ZorphyDescriptorField<Order, Object?>(
      'orderPlacedAt',
      (entity) => entity.orderPlacedAt,
      (entity, value) => entity.copyWith(orderPlacedAt: value as DateTime?),
    )),
    (ZorphyDescriptorField<Order, Object?>(
      'payments',
      (entity) => entity.payments,
      (entity, value) => entity.copyWith(payments: value as List<Payment>?),
    )),
    (ZorphyDescriptorField<Order, Object?>(
      'promotions',
      (entity) => entity.promotions,
      (entity, value) => entity.copyWith(promotions: value as List<Promotion>),
    )),
    (ZorphyDescriptorField<Order, Object?>(
      'shipping',
      (entity) => entity.shipping,
      (entity, value) => entity.copyWith(shipping: value as ZfaMoney),
    )),
    (ZorphyDescriptorField<Order, Object?>(
      'shippingAddress',
      (entity) => entity.shippingAddress,
      (entity, value) =>
          entity.copyWith(shippingAddress: value as OrderAddress?),
    )),
    (ZorphyDescriptorField<Order, Object?>(
      'shippingLines',
      (entity) => entity.shippingLines,
      (entity, value) =>
          entity.copyWith(shippingLines: value as List<ShippingLine>),
    )),
    (ZorphyDescriptorField<Order, Object?>(
      'shippingWithTax',
      (entity) => entity.shippingWithTax,
      (entity, value) => entity.copyWith(shippingWithTax: value as ZfaMoney),
    )),
    (ZorphyDescriptorField<Order, Object?>(
      'state',
      (entity) => entity.state,
      (entity, value) => entity.copyWith(state: value as String),
    )),
    (ZorphyDescriptorField<Order, Object?>(
      'subTotal',
      (entity) => entity.subTotal,
      (entity, value) => entity.copyWith(subTotal: value as ZfaMoney),
    )),
    (ZorphyDescriptorField<Order, Object?>(
      'subTotalWithTax',
      (entity) => entity.subTotalWithTax,
      (entity, value) => entity.copyWith(subTotalWithTax: value as ZfaMoney),
    )),
    (ZorphyDescriptorField<Order, Object?>(
      'surcharges',
      (entity) => entity.surcharges,
      (entity, value) => entity.copyWith(surcharges: value as List<Surcharge>),
    )),
    (ZorphyDescriptorField<Order, Object?>(
      'taxSummary',
      (entity) => entity.taxSummary,
      (entity, value) =>
          entity.copyWith(taxSummary: value as List<OrderTaxSummary>),
    )),
    (ZorphyDescriptorField<Order, Object?>(
      'total',
      (entity) => entity.total,
      (entity, value) => entity.copyWith(total: value as ZfaMoney),
    )),
    (ZorphyDescriptorField<Order, Object?>(
      'totalQuantity',
      (entity) => entity.totalQuantity,
      (entity, value) => entity.copyWith(totalQuantity: value as int),
    )),
    (ZorphyDescriptorField<Order, Object?>(
      'totalWithTax',
      (entity) => entity.totalWithTax,
      (entity, value) => entity.copyWith(totalWithTax: value as ZfaMoney),
    )),
    (ZorphyDescriptorField<Order, Object?>(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as OrderType),
    )),
    (ZorphyDescriptorField<Order, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    Order.activePointer,
    Order.billingAddressPointer,
    Order.codePointer,
    Order.couponCodesPointer,
    Order.createdAtPointer,
    Order.currencyCodePointer,
    Order.customFieldsPointer,
    Order.customerPointer,
    Order.discountsPointer,
    Order.fulfillmentsPointer,
    Order.historyPointer,
    Order.idPointer,
    Order.linesPointer,
    Order.orderPlacedAtPointer,
    Order.paymentsPointer,
    Order.promotionsPointer,
    Order.shippingPointer,
    Order.shippingAddressPointer,
    Order.shippingLinesPointer,
    Order.shippingWithTaxPointer,
    Order.statePointer,
    Order.subTotalPointer,
    Order.subTotalWithTaxPointer,
    Order.surchargesPointer,
    Order.taxSummaryPointer,
    Order.totalPointer,
    Order.totalQuantityPointer,
    Order.totalWithTaxPointer,
    Order.typePointer,
    Order.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    Order.activePointer,
    Order.billingAddressPointer,
    Order.codePointer,
    Order.couponCodesPointer,
    Order.createdAtPointer,
    Order.currencyCodePointer,
    Order.customFieldsPointer,
    Order.customerPointer,
    Order.discountsPointer,
    Order.fulfillmentsPointer,
    Order.historyPointer,
    Order.idPointer,
    Order.linesPointer,
    Order.orderPlacedAtPointer,
    Order.paymentsPointer,
    Order.promotionsPointer,
    Order.shippingPointer,
    Order.shippingAddressPointer,
    Order.shippingLinesPointer,
    Order.shippingWithTaxPointer,
    Order.statePointer,
    Order.subTotalPointer,
    Order.subTotalWithTaxPointer,
    Order.surchargesPointer,
    Order.taxSummaryPointer,
    Order.totalPointer,
    Order.totalQuantityPointer,
    Order.totalWithTaxPointer,
    Order.typePointer,
    Order.updatedAtPointer,
  ];

  String get typeName {
    return 'Order';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<Order, Object?>> get principalKeyFields {
    return [
      ZorphyDescriptorField<Order, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<Order, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(Order entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(Order entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'Order',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(Order entity) {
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

  Object? keyComponent(Order entity, String field) {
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
          path: Order.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'Order',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<Order, Object?>> get fields {
    return [
      ZorphyDescriptorField<Order, Object?>(
        'active',
        (entity) => entity.active,
        (entity, value) => entity.copyWith(active: value as bool),
      ),
      ZorphyDescriptorField<Order, Object?>(
        'billingAddress',
        (entity) => entity.billingAddress,
        (entity, value) =>
            entity.copyWith(billingAddress: value as OrderAddress?),
      ),
      ZorphyDescriptorField<Order, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      ZorphyDescriptorField<Order, Object?>(
        'couponCodes',
        (entity) => entity.couponCodes,
        (entity, value) => entity.copyWith(couponCodes: value as List<String>),
      ),
      ZorphyDescriptorField<Order, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<Order, Object?>(
        'currencyCode',
        (entity) => entity.currencyCode,
        (entity, value) => entity.copyWith(currencyCode: value as CurrencyCode),
      ),
      ZorphyDescriptorField<Order, Object?>(
        'customFields',
        (entity) => entity.customFields,
        (entity, value) => entity.copyWith(customFields: value),
      ),
      ZorphyDescriptorField<Order, Object?>(
        'customer',
        (entity) => entity.customer,
        (entity, value) => entity.copyWith(customer: value as Customer?),
      ),
      ZorphyDescriptorField<Order, Object?>(
        'discounts',
        (entity) => entity.discounts,
        (entity, value) => entity.copyWith(discounts: value as List<Discount>),
      ),
      ZorphyDescriptorField<Order, Object?>(
        'fulfillments',
        (entity) => entity.fulfillments,
        (entity, value) =>
            entity.copyWith(fulfillments: value as List<Fulfillment>?),
      ),
      ZorphyDescriptorField<Order, Object?>(
        'history',
        (entity) => entity.history,
        (entity, value) => entity.copyWith(history: value as HistoryEntryList),
      ),
      ZorphyDescriptorField<Order, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<Order, Object?>(
        'lines',
        (entity) => entity.lines,
        (entity, value) => entity.copyWith(lines: value as List<OrderLine>),
      ),
      ZorphyDescriptorField<Order, Object?>(
        'orderPlacedAt',
        (entity) => entity.orderPlacedAt,
        (entity, value) => entity.copyWith(orderPlacedAt: value as DateTime?),
      ),
      ZorphyDescriptorField<Order, Object?>(
        'payments',
        (entity) => entity.payments,
        (entity, value) => entity.copyWith(payments: value as List<Payment>?),
      ),
      ZorphyDescriptorField<Order, Object?>(
        'promotions',
        (entity) => entity.promotions,
        (entity, value) =>
            entity.copyWith(promotions: value as List<Promotion>),
      ),
      ZorphyDescriptorField<Order, Object?>(
        'shipping',
        (entity) => entity.shipping,
        (entity, value) => entity.copyWith(shipping: value as ZfaMoney),
      ),
      ZorphyDescriptorField<Order, Object?>(
        'shippingAddress',
        (entity) => entity.shippingAddress,
        (entity, value) =>
            entity.copyWith(shippingAddress: value as OrderAddress?),
      ),
      ZorphyDescriptorField<Order, Object?>(
        'shippingLines',
        (entity) => entity.shippingLines,
        (entity, value) =>
            entity.copyWith(shippingLines: value as List<ShippingLine>),
      ),
      ZorphyDescriptorField<Order, Object?>(
        'shippingWithTax',
        (entity) => entity.shippingWithTax,
        (entity, value) => entity.copyWith(shippingWithTax: value as ZfaMoney),
      ),
      ZorphyDescriptorField<Order, Object?>(
        'state',
        (entity) => entity.state,
        (entity, value) => entity.copyWith(state: value as String),
      ),
      ZorphyDescriptorField<Order, Object?>(
        'subTotal',
        (entity) => entity.subTotal,
        (entity, value) => entity.copyWith(subTotal: value as ZfaMoney),
      ),
      ZorphyDescriptorField<Order, Object?>(
        'subTotalWithTax',
        (entity) => entity.subTotalWithTax,
        (entity, value) => entity.copyWith(subTotalWithTax: value as ZfaMoney),
      ),
      ZorphyDescriptorField<Order, Object?>(
        'surcharges',
        (entity) => entity.surcharges,
        (entity, value) =>
            entity.copyWith(surcharges: value as List<Surcharge>),
      ),
      ZorphyDescriptorField<Order, Object?>(
        'taxSummary',
        (entity) => entity.taxSummary,
        (entity, value) =>
            entity.copyWith(taxSummary: value as List<OrderTaxSummary>),
      ),
      ZorphyDescriptorField<Order, Object?>(
        'total',
        (entity) => entity.total,
        (entity, value) => entity.copyWith(total: value as ZfaMoney),
      ),
      ZorphyDescriptorField<Order, Object?>(
        'totalQuantity',
        (entity) => entity.totalQuantity,
        (entity, value) => entity.copyWith(totalQuantity: value as int),
      ),
      ZorphyDescriptorField<Order, Object?>(
        'totalWithTax',
        (entity) => entity.totalWithTax,
        (entity, value) => entity.copyWith(totalWithTax: value as ZfaMoney),
      ),
      ZorphyDescriptorField<Order, Object?>(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as OrderType),
      ),
      ZorphyDescriptorField<Order, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  List<ZorphyIndex<Order>> get indexes {
    return const <ZorphyIndex<Order>>[];
  }

  ZorphyPatch<Order> diff(Order previous, Order next) {
    return OrderPatch.diff(previous, next);
  }

  Order applyPatch(Order entity, ZorphyPatch<Order> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(Order entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<Order> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return Order.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<Order>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return OrderPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<Order>>>(
          (value) => BoundaryOk<ZorphyPatch<Order>>(value),
          (error) => BoundaryErr<ZorphyPatch<Order>>(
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

  Object principalKeyOf(Order entity) {
    return entity.id;
  }

  ZorphyDescriptorField<Order, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(ZorphyPatch<Order> a, ZorphyPatch<Order> b) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<Order> composePatches(
    ZorphyPatch<Order> base,
    ZorphyPatch<Order> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<Order, Object?>? _descriptorByPointer(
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
