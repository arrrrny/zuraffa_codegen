// dart format width=80
part of 'adjust_order_line_operation.dart';

// ignore_for_file: type=lint
final class AdjustOrderLineVariables
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const AdjustOrderLineVariables.fromTrusted({
    required this.orderLineId,
    required this.quantity,
  });

  final String orderLineId;

  final int quantity;

  static const AdjustOrderLineVariablesLenses lenses =
      AdjustOrderLineVariablesLenses();

  static const ZorphyValueDescriptor<AdjustOrderLineVariables> descriptor =
      _AdjustOrderLineVariablesDescriptor._();

  static const String orderLineIdPointer = '/orderLineId';

  static const String quantityPointer = '/quantity';

  AdjustOrderLineVariablesCopyWith get copyWith =>
      _AdjustOrderLineVariablesCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AdjustOrderLineVariables &&
        this.orderLineId == other.orderLineId &&
        this.quantity == other.quantity;
  }

  @override
  int get hashCode => Object.hashAll([orderLineId, quantity]);

  @override
  String toString() =>
      'AdjustOrderLineVariables(orderLineId: ${orderLineId}, quantity: ${quantity})';

  static ZorphyBoundaryResult<AdjustOrderLineVariables> fromWire(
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
      return BoundaryErr<AdjustOrderLineVariables>(
        targetType: 'AdjustOrderLineVariables',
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
        if (!<String>{'orderLineId', 'quantity'}.contains(key)) {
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
      return BoundaryErr<AdjustOrderLineVariables>(
        targetType: 'AdjustOrderLineVariables',
        violations: violations,
      );
    }
    return BoundaryOk<AdjustOrderLineVariables>(
      AdjustOrderLineVariables.fromTrusted(
        orderLineId: _orderLineId!,
        quantity: _quantity!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding AdjustOrderLineVariables',
      );
    }
    final map = <String, Object?>{};
    map['orderLineId'] = this.orderLineId;
    map['quantity'] = this.quantity;
    return map;
  }

  static ZorphyBoundaryResult<AdjustOrderLineVariables> fromJson(
    Map<String, dynamic> json,
  ) {
    return AdjustOrderLineVariables.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [AdjustOrderLineVariables].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<AdjustOrderLineVariables, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      orderLineIdPointer => ZorphyLens<AdjustOrderLineVariables, Object?>(
        path: orderLineIdPointer,
        get: (root) => root.orderLineId,
        set: (root, value) => root.copyWith(orderLineId: value as String),
      ),
      quantityPointer => ZorphyLens<AdjustOrderLineVariables, Object?>(
        path: quantityPointer,
        get: (root) => root.quantity,
        set: (root, value) => root.copyWith(quantity: value as int),
      ),
      _ => null,
    };
  }
}

abstract interface class AdjustOrderLineVariablesCopyWith {
  AdjustOrderLineVariables call({String? orderLineId, int? quantity});
}

final class _AdjustOrderLineVariablesCopyWith
    implements AdjustOrderLineVariablesCopyWith {
  const _AdjustOrderLineVariablesCopyWith(this._value);

  final AdjustOrderLineVariables _value;

  @override
  AdjustOrderLineVariables call({Object? orderLineId, Object? quantity}) {
    _value;
    return AdjustOrderLineVariables.fromTrusted(
      orderLineId: orderLineId == null
          ? _value.orderLineId
          : orderLineId as String,
      quantity: quantity == null ? _value.quantity : quantity as int,
    );
  }
}

class AdjustOrderLineVariablesMockData {
  AdjustOrderLineVariablesMockData._();

  static AdjustOrderLineVariables single({int seed = 0, int depth = 0}) {
    return AdjustOrderLineVariables.fromTrusted(
      orderLineId: 'orderlineid-${seed}',
      quantity: seed % 97 + 555,
    );
  }

  static AdjustOrderLineVariables? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<AdjustOrderLineVariables> list({int count = 10}) {
    return List<AdjustOrderLineVariables>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class AdjustOrderLineVariablesWireFixtures {
  AdjustOrderLineVariablesWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return AdjustOrderLineVariablesMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('orderLineId'));
    maps.add(Map<String, Object?>.of(base)..['orderLineId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('quantity'));
    maps.add(Map<String, Object?>.of(base)..['quantity'] = 'not-an-int');
    return maps;
  }
}

final class AdjustOrderLineData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const AdjustOrderLineData.fromTrusted({required this.adjustOrderLine});

  final UpdateOrderItemsResult adjustOrderLine;

  static const AdjustOrderLineDataLenses lenses = AdjustOrderLineDataLenses();

  static const ZorphyValueDescriptor<AdjustOrderLineData> descriptor =
      _AdjustOrderLineDataDescriptor._();

  static const String adjustOrderLinePointer = '/adjustOrderLine';

  AdjustOrderLineDataCopyWith get copyWith =>
      _AdjustOrderLineDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AdjustOrderLineData &&
        this.adjustOrderLine == other.adjustOrderLine;
  }

  @override
  int get hashCode => Object.hashAll([adjustOrderLine]);

  @override
  String toString() =>
      'AdjustOrderLineData(adjustOrderLine: ${adjustOrderLine})';

  static ZorphyBoundaryResult<AdjustOrderLineData> fromWire(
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
      return BoundaryErr<AdjustOrderLineData>(
        targetType: 'AdjustOrderLineData',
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
        if (!<String>{'adjustOrderLine'}.contains(key)) {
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
    final Object? raw_adjustOrderLine = rawMap['adjustOrderLine'];
    UpdateOrderItemsResult? _adjustOrderLine;
    final map_adjustOrderLine = _boundaryObject(
      raw_adjustOrderLine,
      adjustOrderLinePointer,
      violations,
    );
    if (map_adjustOrderLine != null) {
      UpdateOrderItemsResultGraphqlWire.fromWire(
        map_adjustOrderLine,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _adjustOrderLine = _boundaryAs<UpdateOrderItemsResult>(
            value,
            adjustOrderLinePointer,
            violations,
          );
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, adjustOrderLinePointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<AdjustOrderLineData>(
        targetType: 'AdjustOrderLineData',
        violations: violations,
      );
    }
    return BoundaryOk<AdjustOrderLineData>(
      AdjustOrderLineData.fromTrusted(adjustOrderLine: _adjustOrderLine!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding AdjustOrderLineData',
      );
    }
    final map = <String, Object?>{};
    map['adjustOrderLine'] = this.adjustOrderLine.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<AdjustOrderLineData> fromJson(
    Map<String, dynamic> json,
  ) {
    return AdjustOrderLineData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [AdjustOrderLineData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<AdjustOrderLineData, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      adjustOrderLinePointer => ZorphyLens<AdjustOrderLineData, Object?>(
        path: adjustOrderLinePointer,
        get: (root) => root.adjustOrderLine,
        set: (root, value) =>
            root.copyWith(adjustOrderLine: value as UpdateOrderItemsResult),
      ),
      _ => null,
    };
  }
}

abstract interface class AdjustOrderLineDataCopyWith {
  AdjustOrderLineData call({UpdateOrderItemsResult? adjustOrderLine});
}

final class _AdjustOrderLineDataCopyWith
    implements AdjustOrderLineDataCopyWith {
  const _AdjustOrderLineDataCopyWith(this._value);

  final AdjustOrderLineData _value;

  @override
  AdjustOrderLineData call({Object? adjustOrderLine}) {
    _value;
    return AdjustOrderLineData.fromTrusted(
      adjustOrderLine: adjustOrderLine == null
          ? _value.adjustOrderLine
          : adjustOrderLine as UpdateOrderItemsResult,
    );
  }
}

class AdjustOrderLineDataMockData {
  AdjustOrderLineDataMockData._();

  static AdjustOrderLineData single({int seed = 0, int depth = 0}) {
    throw UnsupportedError(
      'AdjustOrderLineDataMockData has no seedable value: adjustOrderLine is UpdateOrderItemsResult, which this emitter cannot seed',
    );
  }

  static AdjustOrderLineData? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<AdjustOrderLineData> list({int count = 10}) {
    return List<AdjustOrderLineData>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class AdjustOrderLineDataWireFixtures {
  AdjustOrderLineDataWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return AdjustOrderLineDataMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('adjustOrderLine'));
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

/// Typed lenses over [AdjustOrderLineVariables] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `AdjustOrderLineVariables.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class AdjustOrderLineVariablesLenses {
  const AdjustOrderLineVariablesLenses();

  ZorphyLens<AdjustOrderLineVariables, String> get orderLineId =>
      const ZorphyLens<AdjustOrderLineVariables, String>(
        path: AdjustOrderLineVariables.orderLineIdPointer,
        get: _getOrderLineId,
        set: _setOrderLineId,
      );

  static String _getOrderLineId(AdjustOrderLineVariables root) =>
      root.orderLineId;

  static AdjustOrderLineVariables _setOrderLineId(
    AdjustOrderLineVariables root,
    String value,
  ) => root.copyWith(orderLineId: value);

  ZorphyLens<AdjustOrderLineVariables, int> get quantity =>
      const ZorphyLens<AdjustOrderLineVariables, int>(
        path: AdjustOrderLineVariables.quantityPointer,
        get: _getQuantity,
        set: _setQuantity,
      );

  static int _getQuantity(AdjustOrderLineVariables root) => root.quantity;

  static AdjustOrderLineVariables _setQuantity(
    AdjustOrderLineVariables root,
    int value,
  ) => root.copyWith(quantity: value);
}

/// Typed lenses over [AdjustOrderLineData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `AdjustOrderLineData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class AdjustOrderLineDataLenses {
  const AdjustOrderLineDataLenses();

  ZorphyLens<AdjustOrderLineData, UpdateOrderItemsResult> get adjustOrderLine =>
      const ZorphyLens<AdjustOrderLineData, UpdateOrderItemsResult>(
        path: AdjustOrderLineData.adjustOrderLinePointer,
        get: _getAdjustOrderLine,
        set: _setAdjustOrderLine,
      );

  static UpdateOrderItemsResult _getAdjustOrderLine(AdjustOrderLineData root) =>
      root.adjustOrderLine;

  static AdjustOrderLineData _setAdjustOrderLine(
    AdjustOrderLineData root,
    UpdateOrderItemsResult value,
  ) => root.copyWith(adjustOrderLine: value);
}

/// Typed field descriptors over [AdjustOrderLineVariables] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `AdjustOrderLineVariablesFields.all`.
abstract final class AdjustOrderLineVariablesFields {
  static const ZorphyField<AdjustOrderLineVariables, String> orderLineId =
      ZorphyField<AdjustOrderLineVariables, String>(
        name: 'orderLineId',
        jsonKey: 'orderLineId',
        pointer: AdjustOrderLineVariables.orderLineIdPointer,
        get: _getOrderLineId,
        set: _setOrderLineId,
      );

  static const ZorphyField<AdjustOrderLineVariables, int> quantity =
      ZorphyField<AdjustOrderLineVariables, int>(
        name: 'quantity',
        jsonKey: 'quantity',
        pointer: AdjustOrderLineVariables.quantityPointer,
        get: _getQuantity,
        set: _setQuantity,
      );

  static final List<ZorphyField<AdjustOrderLineVariables, Object?>> all =
      List.unmodifiable([orderLineId.asObject, quantity.asObject]);

  static String _getOrderLineId(AdjustOrderLineVariables root) =>
      root.orderLineId;

  static AdjustOrderLineVariables _setOrderLineId(
    AdjustOrderLineVariables root,
    String value,
  ) => root.copyWith(orderLineId: value);

  static int _getQuantity(AdjustOrderLineVariables root) => root.quantity;

  static AdjustOrderLineVariables _setQuantity(
    AdjustOrderLineVariables root,
    int value,
  ) => root.copyWith(quantity: value);
}

/// Typed field descriptors over [AdjustOrderLineData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `AdjustOrderLineDataFields.all`.
abstract final class AdjustOrderLineDataFields {
  static const ZorphyField<AdjustOrderLineData, UpdateOrderItemsResult>
  adjustOrderLine = ZorphyField<AdjustOrderLineData, UpdateOrderItemsResult>(
    name: 'adjustOrderLine',
    jsonKey: 'adjustOrderLine',
    pointer: AdjustOrderLineData.adjustOrderLinePointer,
    get: _getAdjustOrderLine,
    set: _setAdjustOrderLine,
  );

  static final List<ZorphyField<AdjustOrderLineData, Object?>> all =
      List.unmodifiable([adjustOrderLine.asObject]);

  static UpdateOrderItemsResult _getAdjustOrderLine(AdjustOrderLineData root) =>
      root.adjustOrderLine;

  static AdjustOrderLineData _setAdjustOrderLine(
    AdjustOrderLineData root,
    UpdateOrderItemsResult value,
  ) => root.copyWith(adjustOrderLine: value);
}

/// The reflection-free value descriptor for [AdjustOrderLineVariables] (arrrrny/zorphy#1167).
final class _AdjustOrderLineVariablesDescriptor
    implements ZorphyValueDescriptor<AdjustOrderLineVariables> {
  const _AdjustOrderLineVariablesDescriptor._();

  static final List<ZorphyDescriptorField<AdjustOrderLineVariables, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<AdjustOrderLineVariables, Object?>(
      'orderLineId',
      (entity) => entity.orderLineId,
      (entity, value) => entity.copyWith(orderLineId: value as String),
    )),
    (ZorphyDescriptorField<AdjustOrderLineVariables, Object?>(
      'quantity',
      (entity) => entity.quantity,
      (entity, value) => entity.copyWith(quantity: value as int),
    )),
  ];

  static final List<String> _descriptorPointers = [
    AdjustOrderLineVariables.orderLineIdPointer,
    AdjustOrderLineVariables.quantityPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    AdjustOrderLineVariables.orderLineIdPointer,
    AdjustOrderLineVariables.quantityPointer,
  ];

  String get typeName {
    return 'AdjustOrderLineVariables';
  }

  List<ZorphyDescriptorField<AdjustOrderLineVariables, Object?>> get fields {
    return [
      ZorphyDescriptorField<AdjustOrderLineVariables, Object?>(
        'orderLineId',
        (entity) => entity.orderLineId,
        (entity, value) => entity.copyWith(orderLineId: value as String),
      ),
      ZorphyDescriptorField<AdjustOrderLineVariables, Object?>(
        'quantity',
        (entity) => entity.quantity,
        (entity, value) => entity.copyWith(quantity: value as int),
      ),
    ];
  }

  Map<String, Object?> toWire(AdjustOrderLineVariables entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<AdjustOrderLineVariables> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return AdjustOrderLineVariables.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<AdjustOrderLineVariables, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<AdjustOrderLineVariables, Object?>?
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

/// The reflection-free value descriptor for [AdjustOrderLineData] (arrrrny/zorphy#1167).
final class _AdjustOrderLineDataDescriptor
    implements ZorphyValueDescriptor<AdjustOrderLineData> {
  const _AdjustOrderLineDataDescriptor._();

  static final List<ZorphyDescriptorField<AdjustOrderLineData, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<AdjustOrderLineData, Object?>(
      'adjustOrderLine',
      (entity) => entity.adjustOrderLine,
      (entity, value) =>
          entity.copyWith(adjustOrderLine: value as UpdateOrderItemsResult),
    )),
  ];

  static final List<String> _descriptorPointers = [
    AdjustOrderLineData.adjustOrderLinePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    AdjustOrderLineData.adjustOrderLinePointer,
  ];

  String get typeName {
    return 'AdjustOrderLineData';
  }

  List<ZorphyDescriptorField<AdjustOrderLineData, Object?>> get fields {
    return [
      ZorphyDescriptorField<AdjustOrderLineData, Object?>(
        'adjustOrderLine',
        (entity) => entity.adjustOrderLine,
        (entity, value) =>
            entity.copyWith(adjustOrderLine: value as UpdateOrderItemsResult),
      ),
    ];
  }

  Map<String, Object?> toWire(AdjustOrderLineData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<AdjustOrderLineData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return AdjustOrderLineData.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<AdjustOrderLineData, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<AdjustOrderLineData, Object?>?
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
