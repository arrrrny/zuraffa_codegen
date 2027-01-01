// dart format width=80
part of 'add_item_to_order_operation.dart';

// ignore_for_file: type=lint
final class AddItemToOrderVariables
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const AddItemToOrderVariables.fromTrusted({
    required this.productVariantId,
    required this.quantity,
  });

  final String productVariantId;

  final int quantity;

  static const AddItemToOrderVariablesLenses lenses =
      AddItemToOrderVariablesLenses();

  static const ZorphyValueDescriptor<AddItemToOrderVariables> descriptor =
      _AddItemToOrderVariablesDescriptor._();

  static const String productVariantIdPointer = '/productVariantId';

  static const String quantityPointer = '/quantity';

  AddItemToOrderVariablesCopyWith get copyWith =>
      _AddItemToOrderVariablesCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AddItemToOrderVariables &&
        this.productVariantId == other.productVariantId &&
        this.quantity == other.quantity;
  }

  @override
  int get hashCode => Object.hashAll([productVariantId, quantity]);

  @override
  String toString() =>
      'AddItemToOrderVariables(productVariantId: ${productVariantId}, quantity: ${quantity})';

  static ZorphyBoundaryResult<AddItemToOrderVariables> fromWire(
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
      return BoundaryErr<AddItemToOrderVariables>(
        targetType: 'AddItemToOrderVariables',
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
        if (!<String>{'productVariantId', 'quantity'}.contains(key)) {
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
    final Object? raw_productVariantId = rawMap['productVariantId'];
    final String? _productVariantId = _boundaryAs<String>(
      raw_productVariantId,
      productVariantIdPointer,
      violations,
    );
    final Object? raw_quantity = rawMap['quantity'];
    final int? _quantity = _boundaryAs<int>(
      raw_quantity,
      quantityPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<AddItemToOrderVariables>(
        targetType: 'AddItemToOrderVariables',
        violations: violations,
      );
    }
    return BoundaryOk<AddItemToOrderVariables>(
      AddItemToOrderVariables.fromTrusted(
        productVariantId: _productVariantId!,
        quantity: _quantity!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding AddItemToOrderVariables',
      );
    }
    final map = <String, Object?>{};
    map['productVariantId'] = this.productVariantId;
    map['quantity'] = this.quantity;
    return map;
  }

  static ZorphyBoundaryResult<AddItemToOrderVariables> fromJson(
    Map<String, dynamic> json,
  ) {
    return AddItemToOrderVariables.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [AddItemToOrderVariables].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<AddItemToOrderVariables, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      productVariantIdPointer => ZorphyLens<AddItemToOrderVariables, Object?>(
        path: productVariantIdPointer,
        get: (root) => root.productVariantId,
        set: (root, value) => root.copyWith(productVariantId: value as String),
      ),
      quantityPointer => ZorphyLens<AddItemToOrderVariables, Object?>(
        path: quantityPointer,
        get: (root) => root.quantity,
        set: (root, value) => root.copyWith(quantity: value as int),
      ),
      _ => null,
    };
  }
}

abstract interface class AddItemToOrderVariablesCopyWith {
  AddItemToOrderVariables call({String? productVariantId, int? quantity});
}

final class _AddItemToOrderVariablesCopyWith
    implements AddItemToOrderVariablesCopyWith {
  const _AddItemToOrderVariablesCopyWith(this._value);

  final AddItemToOrderVariables _value;

  @override
  AddItemToOrderVariables call({Object? productVariantId, Object? quantity}) {
    _value;
    return AddItemToOrderVariables.fromTrusted(
      productVariantId: productVariantId == null
          ? _value.productVariantId
          : productVariantId as String,
      quantity: quantity == null ? _value.quantity : quantity as int,
    );
  }
}

class AddItemToOrderVariablesMockData {
  AddItemToOrderVariablesMockData._();

  static AddItemToOrderVariables single({int seed = 0, int depth = 0}) {
    return AddItemToOrderVariables.fromTrusted(
      productVariantId: 'productvariantid-${seed}',
      quantity: seed % 97 + 555,
    );
  }

  static AddItemToOrderVariables? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<AddItemToOrderVariables> list({int count = 10}) {
    return List<AddItemToOrderVariables>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class AddItemToOrderVariablesWireFixtures {
  AddItemToOrderVariablesWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return AddItemToOrderVariablesMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('productVariantId'));
    maps.add(Map<String, Object?>.of(base)..['productVariantId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('quantity'));
    maps.add(Map<String, Object?>.of(base)..['quantity'] = 'not-an-int');
    return maps;
  }
}

final class AddItemToOrderData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const AddItemToOrderData.fromTrusted({required this.addItemToOrder});

  final UpdateOrderItemsResult addItemToOrder;

  static const AddItemToOrderDataLenses lenses = AddItemToOrderDataLenses();

  static const ZorphyValueDescriptor<AddItemToOrderData> descriptor =
      _AddItemToOrderDataDescriptor._();

  static const String addItemToOrderPointer = '/addItemToOrder';

  AddItemToOrderDataCopyWith get copyWith => _AddItemToOrderDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AddItemToOrderData &&
        this.addItemToOrder == other.addItemToOrder;
  }

  @override
  int get hashCode => Object.hashAll([addItemToOrder]);

  @override
  String toString() => 'AddItemToOrderData(addItemToOrder: ${addItemToOrder})';

  static ZorphyBoundaryResult<AddItemToOrderData> fromWire(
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
      return BoundaryErr<AddItemToOrderData>(
        targetType: 'AddItemToOrderData',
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
        if (!<String>{'addItemToOrder'}.contains(key)) {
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
    final Object? raw_addItemToOrder = rawMap['addItemToOrder'];
    UpdateOrderItemsResult? _addItemToOrder;
    final map_addItemToOrder = _boundaryObject(
      raw_addItemToOrder,
      addItemToOrderPointer,
      violations,
    );
    if (map_addItemToOrder != null) {
      UpdateOrderItemsResultGraphqlWire.fromWire(
        map_addItemToOrder,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _addItemToOrder = _boundaryAs<UpdateOrderItemsResult>(
            value,
            addItemToOrderPointer,
            violations,
          );
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, addItemToOrderPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<AddItemToOrderData>(
        targetType: 'AddItemToOrderData',
        violations: violations,
      );
    }
    return BoundaryOk<AddItemToOrderData>(
      AddItemToOrderData.fromTrusted(addItemToOrder: _addItemToOrder!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding AddItemToOrderData',
      );
    }
    final map = <String, Object?>{};
    map['addItemToOrder'] = this.addItemToOrder.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<AddItemToOrderData> fromJson(
    Map<String, dynamic> json,
  ) {
    return AddItemToOrderData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [AddItemToOrderData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<AddItemToOrderData, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      addItemToOrderPointer => ZorphyLens<AddItemToOrderData, Object?>(
        path: addItemToOrderPointer,
        get: (root) => root.addItemToOrder,
        set: (root, value) =>
            root.copyWith(addItemToOrder: value as UpdateOrderItemsResult),
      ),
      _ => null,
    };
  }
}

abstract interface class AddItemToOrderDataCopyWith {
  AddItemToOrderData call({UpdateOrderItemsResult? addItemToOrder});
}

final class _AddItemToOrderDataCopyWith implements AddItemToOrderDataCopyWith {
  const _AddItemToOrderDataCopyWith(this._value);

  final AddItemToOrderData _value;

  @override
  AddItemToOrderData call({Object? addItemToOrder}) {
    _value;
    return AddItemToOrderData.fromTrusted(
      addItemToOrder: addItemToOrder == null
          ? _value.addItemToOrder
          : addItemToOrder as UpdateOrderItemsResult,
    );
  }
}

class AddItemToOrderDataMockData {
  AddItemToOrderDataMockData._();

  static AddItemToOrderData single({int seed = 0, int depth = 0}) {
    throw UnsupportedError(
      'AddItemToOrderDataMockData has no seedable value: addItemToOrder is UpdateOrderItemsResult, which this emitter cannot seed',
    );
  }

  static AddItemToOrderData? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<AddItemToOrderData> list({int count = 10}) {
    return List<AddItemToOrderData>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class AddItemToOrderDataWireFixtures {
  AddItemToOrderDataWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return AddItemToOrderDataMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('addItemToOrder'));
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

/// Typed lenses over [AddItemToOrderVariables] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `AddItemToOrderVariables.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class AddItemToOrderVariablesLenses {
  const AddItemToOrderVariablesLenses();

  ZorphyLens<AddItemToOrderVariables, String> get productVariantId =>
      const ZorphyLens<AddItemToOrderVariables, String>(
        path: AddItemToOrderVariables.productVariantIdPointer,
        get: _getProductVariantId,
        set: _setProductVariantId,
      );

  static String _getProductVariantId(AddItemToOrderVariables root) =>
      root.productVariantId;

  static AddItemToOrderVariables _setProductVariantId(
    AddItemToOrderVariables root,
    String value,
  ) => root.copyWith(productVariantId: value);

  ZorphyLens<AddItemToOrderVariables, int> get quantity =>
      const ZorphyLens<AddItemToOrderVariables, int>(
        path: AddItemToOrderVariables.quantityPointer,
        get: _getQuantity,
        set: _setQuantity,
      );

  static int _getQuantity(AddItemToOrderVariables root) => root.quantity;

  static AddItemToOrderVariables _setQuantity(
    AddItemToOrderVariables root,
    int value,
  ) => root.copyWith(quantity: value);
}

/// Typed lenses over [AddItemToOrderData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `AddItemToOrderData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class AddItemToOrderDataLenses {
  const AddItemToOrderDataLenses();

  ZorphyLens<AddItemToOrderData, UpdateOrderItemsResult> get addItemToOrder =>
      const ZorphyLens<AddItemToOrderData, UpdateOrderItemsResult>(
        path: AddItemToOrderData.addItemToOrderPointer,
        get: _getAddItemToOrder,
        set: _setAddItemToOrder,
      );

  static UpdateOrderItemsResult _getAddItemToOrder(AddItemToOrderData root) =>
      root.addItemToOrder;

  static AddItemToOrderData _setAddItemToOrder(
    AddItemToOrderData root,
    UpdateOrderItemsResult value,
  ) => root.copyWith(addItemToOrder: value);
}

/// Typed field descriptors over [AddItemToOrderVariables] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `AddItemToOrderVariablesFields.all`.
abstract final class AddItemToOrderVariablesFields {
  static const ZorphyField<AddItemToOrderVariables, String> productVariantId =
      ZorphyField<AddItemToOrderVariables, String>(
        name: 'productVariantId',
        jsonKey: 'productVariantId',
        pointer: AddItemToOrderVariables.productVariantIdPointer,
        get: _getProductVariantId,
        set: _setProductVariantId,
      );

  static const ZorphyField<AddItemToOrderVariables, int> quantity =
      ZorphyField<AddItemToOrderVariables, int>(
        name: 'quantity',
        jsonKey: 'quantity',
        pointer: AddItemToOrderVariables.quantityPointer,
        get: _getQuantity,
        set: _setQuantity,
      );

  static final List<ZorphyField<AddItemToOrderVariables, Object?>> all =
      List.unmodifiable([productVariantId.asObject, quantity.asObject]);

  static String _getProductVariantId(AddItemToOrderVariables root) =>
      root.productVariantId;

  static AddItemToOrderVariables _setProductVariantId(
    AddItemToOrderVariables root,
    String value,
  ) => root.copyWith(productVariantId: value);

  static int _getQuantity(AddItemToOrderVariables root) => root.quantity;

  static AddItemToOrderVariables _setQuantity(
    AddItemToOrderVariables root,
    int value,
  ) => root.copyWith(quantity: value);
}

/// Typed field descriptors over [AddItemToOrderData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `AddItemToOrderDataFields.all`.
abstract final class AddItemToOrderDataFields {
  static const ZorphyField<AddItemToOrderData, UpdateOrderItemsResult>
  addItemToOrder = ZorphyField<AddItemToOrderData, UpdateOrderItemsResult>(
    name: 'addItemToOrder',
    jsonKey: 'addItemToOrder',
    pointer: AddItemToOrderData.addItemToOrderPointer,
    get: _getAddItemToOrder,
    set: _setAddItemToOrder,
  );

  static final List<ZorphyField<AddItemToOrderData, Object?>> all =
      List.unmodifiable([addItemToOrder.asObject]);

  static UpdateOrderItemsResult _getAddItemToOrder(AddItemToOrderData root) =>
      root.addItemToOrder;

  static AddItemToOrderData _setAddItemToOrder(
    AddItemToOrderData root,
    UpdateOrderItemsResult value,
  ) => root.copyWith(addItemToOrder: value);
}

/// The reflection-free value descriptor for [AddItemToOrderVariables] (arrrrny/zorphy#1167).
final class _AddItemToOrderVariablesDescriptor
    implements ZorphyValueDescriptor<AddItemToOrderVariables> {
  const _AddItemToOrderVariablesDescriptor._();

  static final List<ZorphyDescriptorField<AddItemToOrderVariables, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<AddItemToOrderVariables, Object?>(
      'productVariantId',
      (entity) => entity.productVariantId,
      (entity, value) => entity.copyWith(productVariantId: value as String),
    )),
    (ZorphyDescriptorField<AddItemToOrderVariables, Object?>(
      'quantity',
      (entity) => entity.quantity,
      (entity, value) => entity.copyWith(quantity: value as int),
    )),
  ];

  static final List<String> _descriptorPointers = [
    AddItemToOrderVariables.productVariantIdPointer,
    AddItemToOrderVariables.quantityPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    AddItemToOrderVariables.productVariantIdPointer,
    AddItemToOrderVariables.quantityPointer,
  ];

  String get typeName {
    return 'AddItemToOrderVariables';
  }

  List<ZorphyDescriptorField<AddItemToOrderVariables, Object?>> get fields {
    return [
      ZorphyDescriptorField<AddItemToOrderVariables, Object?>(
        'productVariantId',
        (entity) => entity.productVariantId,
        (entity, value) => entity.copyWith(productVariantId: value as String),
      ),
      ZorphyDescriptorField<AddItemToOrderVariables, Object?>(
        'quantity',
        (entity) => entity.quantity,
        (entity, value) => entity.copyWith(quantity: value as int),
      ),
    ];
  }

  Map<String, Object?> toWire(AddItemToOrderVariables entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<AddItemToOrderVariables> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return AddItemToOrderVariables.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<AddItemToOrderVariables, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<AddItemToOrderVariables, Object?>?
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

/// The reflection-free value descriptor for [AddItemToOrderData] (arrrrny/zorphy#1167).
final class _AddItemToOrderDataDescriptor
    implements ZorphyValueDescriptor<AddItemToOrderData> {
  const _AddItemToOrderDataDescriptor._();

  static final List<ZorphyDescriptorField<AddItemToOrderData, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<AddItemToOrderData, Object?>(
      'addItemToOrder',
      (entity) => entity.addItemToOrder,
      (entity, value) =>
          entity.copyWith(addItemToOrder: value as UpdateOrderItemsResult),
    )),
  ];

  static final List<String> _descriptorPointers = [
    AddItemToOrderData.addItemToOrderPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    AddItemToOrderData.addItemToOrderPointer,
  ];

  String get typeName {
    return 'AddItemToOrderData';
  }

  List<ZorphyDescriptorField<AddItemToOrderData, Object?>> get fields {
    return [
      ZorphyDescriptorField<AddItemToOrderData, Object?>(
        'addItemToOrder',
        (entity) => entity.addItemToOrder,
        (entity, value) =>
            entity.copyWith(addItemToOrder: value as UpdateOrderItemsResult),
      ),
    ];
  }

  Map<String, Object?> toWire(AddItemToOrderData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<AddItemToOrderData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return AddItemToOrderData.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<AddItemToOrderData, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<AddItemToOrderData, Object?>?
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
