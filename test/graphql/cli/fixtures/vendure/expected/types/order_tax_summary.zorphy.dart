// dart format width=80
part of 'order_tax_summary.dart';

// ignore_for_file: type=lint
final class OrderTaxSummary
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const OrderTaxSummary.fromTrusted({
    required this.description,
    required this.taxBase,
    required this.taxRate,
    required this.taxTotal,
  });

  final String description;

  final double taxBase;

  final double taxRate;

  final double taxTotal;

  static const OrderTaxSummaryLenses lenses = OrderTaxSummaryLenses();

  static const ZorphyValueDescriptor<OrderTaxSummary> descriptor =
      _OrderTaxSummaryDescriptor._();

  static const String descriptionPointer = '/description';

  static const String taxBasePointer = '/taxBase';

  static const String taxRatePointer = '/taxRate';

  static const String taxTotalPointer = '/taxTotal';

  OrderTaxSummaryCopyWith get copyWith => _OrderTaxSummaryCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is OrderTaxSummary &&
        this.description == other.description &&
        this.taxBase == other.taxBase &&
        this.taxRate == other.taxRate &&
        this.taxTotal == other.taxTotal;
  }

  @override
  int get hashCode => Object.hashAll([description, taxBase, taxRate, taxTotal]);

  @override
  String toString() =>
      'OrderTaxSummary(description: ${description}, taxBase: ${taxBase}, taxRate: ${taxRate}, taxTotal: ${taxTotal})';

  static ZorphyBoundaryResult<OrderTaxSummary> fromWire(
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
      return BoundaryErr<OrderTaxSummary>(
        targetType: 'OrderTaxSummary',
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
          'description',
          'taxBase',
          'taxRate',
          'taxTotal',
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
    final Object? raw_description = rawMap['description'];
    final String? _description = _boundaryAs<String>(
      raw_description,
      descriptionPointer,
      violations,
    );
    final Object? raw_taxBase = rawMap['taxBase'];
    final double? _taxBase = _boundaryDouble(
      raw_taxBase,
      taxBasePointer,
      violations,
    );
    final Object? raw_taxRate = rawMap['taxRate'];
    final double? _taxRate = _boundaryDouble(
      raw_taxRate,
      taxRatePointer,
      violations,
    );
    final Object? raw_taxTotal = rawMap['taxTotal'];
    final double? _taxTotal = _boundaryDouble(
      raw_taxTotal,
      taxTotalPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<OrderTaxSummary>(
        targetType: 'OrderTaxSummary',
        violations: violations,
      );
    }
    return BoundaryOk<OrderTaxSummary>(
      OrderTaxSummary.fromTrusted(
        description: _description!,
        taxBase: _taxBase!,
        taxRate: _taxRate!,
        taxTotal: _taxTotal!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding OrderTaxSummary',
      );
    }
    final map = <String, Object?>{};
    map['description'] = this.description;
    map['taxBase'] = this.taxBase;
    map['taxRate'] = this.taxRate;
    map['taxTotal'] = this.taxTotal;
    return map;
  }

  static ZorphyBoundaryResult<OrderTaxSummary> fromJson(
    Map<String, dynamic> json,
  ) {
    return OrderTaxSummary.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [OrderTaxSummary].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<OrderTaxSummary, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      descriptionPointer => ZorphyLens<OrderTaxSummary, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) => root.copyWith(description: value as String),
      ),
      taxBasePointer => ZorphyLens<OrderTaxSummary, Object?>(
        path: taxBasePointer,
        get: (root) => root.taxBase,
        set: (root, value) => root.copyWith(taxBase: value as double),
      ),
      taxRatePointer => ZorphyLens<OrderTaxSummary, Object?>(
        path: taxRatePointer,
        get: (root) => root.taxRate,
        set: (root, value) => root.copyWith(taxRate: value as double),
      ),
      taxTotalPointer => ZorphyLens<OrderTaxSummary, Object?>(
        path: taxTotalPointer,
        get: (root) => root.taxTotal,
        set: (root, value) => root.copyWith(taxTotal: value as double),
      ),
      _ => null,
    };
  }
}

abstract interface class OrderTaxSummaryCopyWith {
  OrderTaxSummary call({
    String? description,
    double? taxBase,
    double? taxRate,
    double? taxTotal,
  });
}

final class _OrderTaxSummaryCopyWith implements OrderTaxSummaryCopyWith {
  const _OrderTaxSummaryCopyWith(this._value);

  final OrderTaxSummary _value;

  @override
  OrderTaxSummary call({
    Object? description,
    Object? taxBase,
    Object? taxRate,
    Object? taxTotal,
  }) {
    _value;
    return OrderTaxSummary.fromTrusted(
      description: description == null
          ? _value.description
          : description as String,
      taxBase: taxBase == null ? _value.taxBase : taxBase as double,
      taxRate: taxRate == null ? _value.taxRate : taxRate as double,
      taxTotal: taxTotal == null ? _value.taxTotal : taxTotal as double,
    );
  }
}

class OrderTaxSummaryMockData {
  OrderTaxSummaryMockData._();

  static OrderTaxSummary single({int seed = 0, int depth = 0}) {
    return OrderTaxSummary.fromTrusted(
      description: 'description-${seed}',
      taxBase: (seed % 97 + 252).toDouble() + 0.5,
      taxRate: (seed % 97 + 939).toDouble() + 0.5,
      taxTotal: (seed % 97 + 209).toDouble() + 0.5,
    );
  }

  static OrderTaxSummary? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<OrderTaxSummary> list({int count = 10}) {
    return List<OrderTaxSummary>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class OrderTaxSummaryWireFixtures {
  OrderTaxSummaryWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return OrderTaxSummaryMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('description'));
    maps.add(Map<String, Object?>.of(base)..['description'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('taxBase'));
    maps.add(Map<String, Object?>.of(base)..['taxBase'] = 'not-a-number');
    maps.add(Map<String, Object?>.of(base)..remove('taxRate'));
    maps.add(Map<String, Object?>.of(base)..['taxRate'] = 'not-a-number');
    maps.add(Map<String, Object?>.of(base)..remove('taxTotal'));
    maps.add(Map<String, Object?>.of(base)..['taxTotal'] = 'not-a-number');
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

/// Typed lenses over [OrderTaxSummary] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `OrderTaxSummary.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class OrderTaxSummaryLenses {
  const OrderTaxSummaryLenses();

  ZorphyLens<OrderTaxSummary, String> get description =>
      const ZorphyLens<OrderTaxSummary, String>(
        path: OrderTaxSummary.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static String _getDescription(OrderTaxSummary root) => root.description;

  static OrderTaxSummary _setDescription(OrderTaxSummary root, String value) =>
      root.copyWith(description: value);

  ZorphyLens<OrderTaxSummary, double> get taxBase =>
      const ZorphyLens<OrderTaxSummary, double>(
        path: OrderTaxSummary.taxBasePointer,
        get: _getTaxBase,
        set: _setTaxBase,
      );

  static double _getTaxBase(OrderTaxSummary root) => root.taxBase;

  static OrderTaxSummary _setTaxBase(OrderTaxSummary root, double value) =>
      root.copyWith(taxBase: value);

  ZorphyLens<OrderTaxSummary, double> get taxRate =>
      const ZorphyLens<OrderTaxSummary, double>(
        path: OrderTaxSummary.taxRatePointer,
        get: _getTaxRate,
        set: _setTaxRate,
      );

  static double _getTaxRate(OrderTaxSummary root) => root.taxRate;

  static OrderTaxSummary _setTaxRate(OrderTaxSummary root, double value) =>
      root.copyWith(taxRate: value);

  ZorphyLens<OrderTaxSummary, double> get taxTotal =>
      const ZorphyLens<OrderTaxSummary, double>(
        path: OrderTaxSummary.taxTotalPointer,
        get: _getTaxTotal,
        set: _setTaxTotal,
      );

  static double _getTaxTotal(OrderTaxSummary root) => root.taxTotal;

  static OrderTaxSummary _setTaxTotal(OrderTaxSummary root, double value) =>
      root.copyWith(taxTotal: value);
}

/// Typed field descriptors over [OrderTaxSummary] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `OrderTaxSummaryFields.all`.
abstract final class OrderTaxSummaryFields {
  static const ZorphyField<OrderTaxSummary, String> description =
      ZorphyField<OrderTaxSummary, String>(
        name: 'description',
        jsonKey: 'description',
        pointer: OrderTaxSummary.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static const ZorphyField<OrderTaxSummary, double> taxBase =
      ZorphyField<OrderTaxSummary, double>(
        name: 'taxBase',
        jsonKey: 'taxBase',
        pointer: OrderTaxSummary.taxBasePointer,
        get: _getTaxBase,
        set: _setTaxBase,
      );

  static const ZorphyField<OrderTaxSummary, double> taxRate =
      ZorphyField<OrderTaxSummary, double>(
        name: 'taxRate',
        jsonKey: 'taxRate',
        pointer: OrderTaxSummary.taxRatePointer,
        get: _getTaxRate,
        set: _setTaxRate,
      );

  static const ZorphyField<OrderTaxSummary, double> taxTotal =
      ZorphyField<OrderTaxSummary, double>(
        name: 'taxTotal',
        jsonKey: 'taxTotal',
        pointer: OrderTaxSummary.taxTotalPointer,
        get: _getTaxTotal,
        set: _setTaxTotal,
      );

  static final List<ZorphyField<OrderTaxSummary, Object?>> all =
      List.unmodifiable([
        description.asObject,
        taxBase.asObject,
        taxRate.asObject,
        taxTotal.asObject,
      ]);

  static String _getDescription(OrderTaxSummary root) => root.description;

  static OrderTaxSummary _setDescription(OrderTaxSummary root, String value) =>
      root.copyWith(description: value);

  static double _getTaxBase(OrderTaxSummary root) => root.taxBase;

  static OrderTaxSummary _setTaxBase(OrderTaxSummary root, double value) =>
      root.copyWith(taxBase: value);

  static double _getTaxRate(OrderTaxSummary root) => root.taxRate;

  static OrderTaxSummary _setTaxRate(OrderTaxSummary root, double value) =>
      root.copyWith(taxRate: value);

  static double _getTaxTotal(OrderTaxSummary root) => root.taxTotal;

  static OrderTaxSummary _setTaxTotal(OrderTaxSummary root, double value) =>
      root.copyWith(taxTotal: value);
}

/// The reflection-free value descriptor for [OrderTaxSummary] (arrrrny/zorphy#1167).
final class _OrderTaxSummaryDescriptor
    implements ZorphyValueDescriptor<OrderTaxSummary> {
  const _OrderTaxSummaryDescriptor._();

  static final List<ZorphyDescriptorField<OrderTaxSummary, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<OrderTaxSummary, Object?>(
      'description',
      (entity) => entity.description,
      (entity, value) => entity.copyWith(description: value as String),
    )),
    (ZorphyDescriptorField<OrderTaxSummary, Object?>(
      'taxBase',
      (entity) => entity.taxBase,
      (entity, value) => entity.copyWith(taxBase: value as double),
    )),
    (ZorphyDescriptorField<OrderTaxSummary, Object?>(
      'taxRate',
      (entity) => entity.taxRate,
      (entity, value) => entity.copyWith(taxRate: value as double),
    )),
    (ZorphyDescriptorField<OrderTaxSummary, Object?>(
      'taxTotal',
      (entity) => entity.taxTotal,
      (entity, value) => entity.copyWith(taxTotal: value as double),
    )),
  ];

  static final List<String> _descriptorPointers = [
    OrderTaxSummary.descriptionPointer,
    OrderTaxSummary.taxBasePointer,
    OrderTaxSummary.taxRatePointer,
    OrderTaxSummary.taxTotalPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    OrderTaxSummary.descriptionPointer,
    OrderTaxSummary.taxBasePointer,
    OrderTaxSummary.taxRatePointer,
    OrderTaxSummary.taxTotalPointer,
  ];

  String get typeName {
    return 'OrderTaxSummary';
  }

  List<ZorphyDescriptorField<OrderTaxSummary, Object?>> get fields {
    return [
      ZorphyDescriptorField<OrderTaxSummary, Object?>(
        'description',
        (entity) => entity.description,
        (entity, value) => entity.copyWith(description: value as String),
      ),
      ZorphyDescriptorField<OrderTaxSummary, Object?>(
        'taxBase',
        (entity) => entity.taxBase,
        (entity, value) => entity.copyWith(taxBase: value as double),
      ),
      ZorphyDescriptorField<OrderTaxSummary, Object?>(
        'taxRate',
        (entity) => entity.taxRate,
        (entity, value) => entity.copyWith(taxRate: value as double),
      ),
      ZorphyDescriptorField<OrderTaxSummary, Object?>(
        'taxTotal',
        (entity) => entity.taxTotal,
        (entity, value) => entity.copyWith(taxTotal: value as double),
      ),
    ];
  }

  Map<String, Object?> toWire(OrderTaxSummary entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<OrderTaxSummary> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return OrderTaxSummary.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<OrderTaxSummary, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<OrderTaxSummary, Object?>? _descriptorByPointer(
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
