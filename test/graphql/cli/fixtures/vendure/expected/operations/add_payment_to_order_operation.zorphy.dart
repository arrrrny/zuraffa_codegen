// dart format width=80
part of 'add_payment_to_order_operation.dart';

// ignore_for_file: type=lint
final class AddPaymentToOrderVariables
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const AddPaymentToOrderVariables.fromTrusted({required this.input});

  final PaymentInput input;

  static const AddPaymentToOrderVariablesLenses lenses =
      AddPaymentToOrderVariablesLenses();

  static const ZorphyValueDescriptor<AddPaymentToOrderVariables> descriptor =
      _AddPaymentToOrderVariablesDescriptor._();

  static const String inputPointer = '/input';

  AddPaymentToOrderVariablesCopyWith get copyWith =>
      _AddPaymentToOrderVariablesCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AddPaymentToOrderVariables && this.input == other.input;
  }

  @override
  int get hashCode => Object.hashAll([input]);

  @override
  String toString() => 'AddPaymentToOrderVariables(input: ${input})';

  static ZorphyBoundaryResult<AddPaymentToOrderVariables> fromWire(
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
      return BoundaryErr<AddPaymentToOrderVariables>(
        targetType: 'AddPaymentToOrderVariables',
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
        if (!<String>{'input'}.contains(key)) {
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
    final Object? raw_input = rawMap['input'];
    PaymentInput? _input;
    final map_input = _boundaryObject(raw_input, inputPointer, violations);
    if (map_input != null) {
      PaymentInput.fromWire(
        map_input,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _input = value;
        },
        (error) =>
            violations.addAll(_boundaryPrefix(error.violations, inputPointer)),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<AddPaymentToOrderVariables>(
        targetType: 'AddPaymentToOrderVariables',
        violations: violations,
      );
    }
    return BoundaryOk<AddPaymentToOrderVariables>(
      AddPaymentToOrderVariables.fromTrusted(input: _input!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding AddPaymentToOrderVariables',
      );
    }
    final map = <String, Object?>{};
    map['input'] = this.input.toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<AddPaymentToOrderVariables> fromJson(
    Map<String, dynamic> json,
  ) {
    return AddPaymentToOrderVariables.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [AddPaymentToOrderVariables].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<AddPaymentToOrderVariables, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      inputPointer => ZorphyLens<AddPaymentToOrderVariables, Object?>(
        path: inputPointer,
        get: (root) => root.input,
        set: (root, value) => root.copyWith(input: value as PaymentInput),
      ),
      _ => null,
    };
  }
}

abstract interface class AddPaymentToOrderVariablesCopyWith {
  AddPaymentToOrderVariables call({PaymentInput? input});
}

final class _AddPaymentToOrderVariablesCopyWith
    implements AddPaymentToOrderVariablesCopyWith {
  const _AddPaymentToOrderVariablesCopyWith(this._value);

  final AddPaymentToOrderVariables _value;

  @override
  AddPaymentToOrderVariables call({Object? input}) {
    _value;
    return AddPaymentToOrderVariables.fromTrusted(
      input: input == null ? _value.input : input as PaymentInput,
    );
  }
}

class AddPaymentToOrderVariablesMockData {
  AddPaymentToOrderVariablesMockData._();

  static AddPaymentToOrderVariables single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'AddPaymentToOrderVariablesMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return AddPaymentToOrderVariables.fromTrusted(
      input: PaymentInputMockData.single(seed: seed, depth: depth + 1),
    );
  }

  static AddPaymentToOrderVariables? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<AddPaymentToOrderVariables> list({int count = 10}) {
    return List<AddPaymentToOrderVariables>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class AddPaymentToOrderVariablesWireFixtures {
  AddPaymentToOrderVariablesWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return AddPaymentToOrderVariablesMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('input'));
    return maps;
  }
}

final class AddPaymentToOrderData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const AddPaymentToOrderData.fromTrusted({required this.addPaymentToOrder});

  final AddPaymentToOrderResult addPaymentToOrder;

  static const AddPaymentToOrderDataLenses lenses =
      AddPaymentToOrderDataLenses();

  static const ZorphyValueDescriptor<AddPaymentToOrderData> descriptor =
      _AddPaymentToOrderDataDescriptor._();

  static const String addPaymentToOrderPointer = '/addPaymentToOrder';

  AddPaymentToOrderDataCopyWith get copyWith =>
      _AddPaymentToOrderDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AddPaymentToOrderData &&
        this.addPaymentToOrder == other.addPaymentToOrder;
  }

  @override
  int get hashCode => Object.hashAll([addPaymentToOrder]);

  @override
  String toString() =>
      'AddPaymentToOrderData(addPaymentToOrder: ${addPaymentToOrder})';

  static ZorphyBoundaryResult<AddPaymentToOrderData> fromWire(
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
      return BoundaryErr<AddPaymentToOrderData>(
        targetType: 'AddPaymentToOrderData',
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
        if (!<String>{'addPaymentToOrder'}.contains(key)) {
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
    final Object? raw_addPaymentToOrder = rawMap['addPaymentToOrder'];
    AddPaymentToOrderResult? _addPaymentToOrder;
    final map_addPaymentToOrder = _boundaryObject(
      raw_addPaymentToOrder,
      addPaymentToOrderPointer,
      violations,
    );
    if (map_addPaymentToOrder != null) {
      AddPaymentToOrderResultGraphqlWire.fromWire(
        map_addPaymentToOrder,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _addPaymentToOrder = _boundaryAs<AddPaymentToOrderResult>(
            value,
            addPaymentToOrderPointer,
            violations,
          );
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, addPaymentToOrderPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<AddPaymentToOrderData>(
        targetType: 'AddPaymentToOrderData',
        violations: violations,
      );
    }
    return BoundaryOk<AddPaymentToOrderData>(
      AddPaymentToOrderData.fromTrusted(addPaymentToOrder: _addPaymentToOrder!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding AddPaymentToOrderData',
      );
    }
    final map = <String, Object?>{};
    map['addPaymentToOrder'] = this.addPaymentToOrder.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<AddPaymentToOrderData> fromJson(
    Map<String, dynamic> json,
  ) {
    return AddPaymentToOrderData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [AddPaymentToOrderData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<AddPaymentToOrderData, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      addPaymentToOrderPointer => ZorphyLens<AddPaymentToOrderData, Object?>(
        path: addPaymentToOrderPointer,
        get: (root) => root.addPaymentToOrder,
        set: (root, value) =>
            root.copyWith(addPaymentToOrder: value as AddPaymentToOrderResult),
      ),
      _ => null,
    };
  }
}

abstract interface class AddPaymentToOrderDataCopyWith {
  AddPaymentToOrderData call({AddPaymentToOrderResult? addPaymentToOrder});
}

final class _AddPaymentToOrderDataCopyWith
    implements AddPaymentToOrderDataCopyWith {
  const _AddPaymentToOrderDataCopyWith(this._value);

  final AddPaymentToOrderData _value;

  @override
  AddPaymentToOrderData call({Object? addPaymentToOrder}) {
    _value;
    return AddPaymentToOrderData.fromTrusted(
      addPaymentToOrder: addPaymentToOrder == null
          ? _value.addPaymentToOrder
          : addPaymentToOrder as AddPaymentToOrderResult,
    );
  }
}

class AddPaymentToOrderDataMockData {
  AddPaymentToOrderDataMockData._();

  static AddPaymentToOrderData single({int seed = 0, int depth = 0}) {
    throw UnsupportedError(
      'AddPaymentToOrderDataMockData has no seedable value: addPaymentToOrder is AddPaymentToOrderResult, which this emitter cannot seed',
    );
  }

  static AddPaymentToOrderData? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<AddPaymentToOrderData> list({int count = 10}) {
    return List<AddPaymentToOrderData>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class AddPaymentToOrderDataWireFixtures {
  AddPaymentToOrderDataWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return AddPaymentToOrderDataMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('addPaymentToOrder'));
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

/// Typed lenses over [AddPaymentToOrderVariables] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `AddPaymentToOrderVariables.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class AddPaymentToOrderVariablesLenses {
  const AddPaymentToOrderVariablesLenses();

  ZorphyLens<AddPaymentToOrderVariables, PaymentInput> get input =>
      const ZorphyLens<AddPaymentToOrderVariables, PaymentInput>(
        path: AddPaymentToOrderVariables.inputPointer,
        get: _getInput,
        set: _setInput,
      );

  static PaymentInput _getInput(AddPaymentToOrderVariables root) => root.input;

  static AddPaymentToOrderVariables _setInput(
    AddPaymentToOrderVariables root,
    PaymentInput value,
  ) => root.copyWith(input: value);
}

/// Typed lenses over [AddPaymentToOrderData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `AddPaymentToOrderData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class AddPaymentToOrderDataLenses {
  const AddPaymentToOrderDataLenses();

  ZorphyLens<AddPaymentToOrderData, AddPaymentToOrderResult>
  get addPaymentToOrder =>
      const ZorphyLens<AddPaymentToOrderData, AddPaymentToOrderResult>(
        path: AddPaymentToOrderData.addPaymentToOrderPointer,
        get: _getAddPaymentToOrder,
        set: _setAddPaymentToOrder,
      );

  static AddPaymentToOrderResult _getAddPaymentToOrder(
    AddPaymentToOrderData root,
  ) => root.addPaymentToOrder;

  static AddPaymentToOrderData _setAddPaymentToOrder(
    AddPaymentToOrderData root,
    AddPaymentToOrderResult value,
  ) => root.copyWith(addPaymentToOrder: value);
}

/// Typed field descriptors over [AddPaymentToOrderVariables] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `AddPaymentToOrderVariablesFields.all`.
abstract final class AddPaymentToOrderVariablesFields {
  static const ZorphyField<AddPaymentToOrderVariables, PaymentInput> input =
      ZorphyField<AddPaymentToOrderVariables, PaymentInput>(
        name: 'input',
        jsonKey: 'input',
        pointer: AddPaymentToOrderVariables.inputPointer,
        get: _getInput,
        set: _setInput,
      );

  static final List<ZorphyField<AddPaymentToOrderVariables, Object?>> all =
      List.unmodifiable([input.asObject]);

  static PaymentInput _getInput(AddPaymentToOrderVariables root) => root.input;

  static AddPaymentToOrderVariables _setInput(
    AddPaymentToOrderVariables root,
    PaymentInput value,
  ) => root.copyWith(input: value);
}

/// Typed field descriptors over [AddPaymentToOrderData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `AddPaymentToOrderDataFields.all`.
abstract final class AddPaymentToOrderDataFields {
  static const ZorphyField<AddPaymentToOrderData, AddPaymentToOrderResult>
  addPaymentToOrder =
      ZorphyField<AddPaymentToOrderData, AddPaymentToOrderResult>(
        name: 'addPaymentToOrder',
        jsonKey: 'addPaymentToOrder',
        pointer: AddPaymentToOrderData.addPaymentToOrderPointer,
        get: _getAddPaymentToOrder,
        set: _setAddPaymentToOrder,
      );

  static final List<ZorphyField<AddPaymentToOrderData, Object?>> all =
      List.unmodifiable([addPaymentToOrder.asObject]);

  static AddPaymentToOrderResult _getAddPaymentToOrder(
    AddPaymentToOrderData root,
  ) => root.addPaymentToOrder;

  static AddPaymentToOrderData _setAddPaymentToOrder(
    AddPaymentToOrderData root,
    AddPaymentToOrderResult value,
  ) => root.copyWith(addPaymentToOrder: value);
}

/// The reflection-free value descriptor for [AddPaymentToOrderVariables] (arrrrny/zorphy#1167).
final class _AddPaymentToOrderVariablesDescriptor
    implements ZorphyValueDescriptor<AddPaymentToOrderVariables> {
  const _AddPaymentToOrderVariablesDescriptor._();

  static final List<ZorphyDescriptorField<AddPaymentToOrderVariables, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<AddPaymentToOrderVariables, Object?>(
      'input',
      (entity) => entity.input,
      (entity, value) => entity.copyWith(input: value as PaymentInput),
    )),
  ];

  static final List<String> _descriptorPointers = [
    AddPaymentToOrderVariables.inputPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    AddPaymentToOrderVariables.inputPointer,
  ];

  String get typeName {
    return 'AddPaymentToOrderVariables';
  }

  List<ZorphyDescriptorField<AddPaymentToOrderVariables, Object?>> get fields {
    return [
      ZorphyDescriptorField<AddPaymentToOrderVariables, Object?>(
        'input',
        (entity) => entity.input,
        (entity, value) => entity.copyWith(input: value as PaymentInput),
      ),
    ];
  }

  Map<String, Object?> toWire(AddPaymentToOrderVariables entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<AddPaymentToOrderVariables> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return AddPaymentToOrderVariables.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<AddPaymentToOrderVariables, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<AddPaymentToOrderVariables, Object?>?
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

/// The reflection-free value descriptor for [AddPaymentToOrderData] (arrrrny/zorphy#1167).
final class _AddPaymentToOrderDataDescriptor
    implements ZorphyValueDescriptor<AddPaymentToOrderData> {
  const _AddPaymentToOrderDataDescriptor._();

  static final List<ZorphyDescriptorField<AddPaymentToOrderData, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<AddPaymentToOrderData, Object?>(
      'addPaymentToOrder',
      (entity) => entity.addPaymentToOrder,
      (entity, value) =>
          entity.copyWith(addPaymentToOrder: value as AddPaymentToOrderResult),
    )),
  ];

  static final List<String> _descriptorPointers = [
    AddPaymentToOrderData.addPaymentToOrderPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    AddPaymentToOrderData.addPaymentToOrderPointer,
  ];

  String get typeName {
    return 'AddPaymentToOrderData';
  }

  List<ZorphyDescriptorField<AddPaymentToOrderData, Object?>> get fields {
    return [
      ZorphyDescriptorField<AddPaymentToOrderData, Object?>(
        'addPaymentToOrder',
        (entity) => entity.addPaymentToOrder,
        (entity, value) => entity.copyWith(
          addPaymentToOrder: value as AddPaymentToOrderResult,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(AddPaymentToOrderData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<AddPaymentToOrderData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return AddPaymentToOrderData.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<AddPaymentToOrderData, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<AddPaymentToOrderData, Object?>?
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
