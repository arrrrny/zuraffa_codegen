// dart format width=80
part of 'set_customer_for_order_operation.dart';

// ignore_for_file: type=lint
final class SetCustomerForOrderVariables
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SetCustomerForOrderVariables.fromTrusted({required this.input});

  final CreateCustomerInput input;

  static const SetCustomerForOrderVariablesLenses lenses =
      SetCustomerForOrderVariablesLenses();

  static const ZorphyValueDescriptor<SetCustomerForOrderVariables> descriptor =
      _SetCustomerForOrderVariablesDescriptor._();

  static const String inputPointer = '/input';

  SetCustomerForOrderVariablesCopyWith get copyWith =>
      _SetCustomerForOrderVariablesCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SetCustomerForOrderVariables && this.input == other.input;
  }

  @override
  int get hashCode => Object.hashAll([input]);

  @override
  String toString() => 'SetCustomerForOrderVariables(input: ${input})';

  static ZorphyBoundaryResult<SetCustomerForOrderVariables> fromWire(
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
      return BoundaryErr<SetCustomerForOrderVariables>(
        targetType: 'SetCustomerForOrderVariables',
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
    CreateCustomerInput? _input;
    final map_input = _boundaryObject(raw_input, inputPointer, violations);
    if (map_input != null) {
      CreateCustomerInput.fromWire(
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
      return BoundaryErr<SetCustomerForOrderVariables>(
        targetType: 'SetCustomerForOrderVariables',
        violations: violations,
      );
    }
    return BoundaryOk<SetCustomerForOrderVariables>(
      SetCustomerForOrderVariables.fromTrusted(input: _input!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SetCustomerForOrderVariables',
      );
    }
    final map = <String, Object?>{};
    map['input'] = this.input.toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<SetCustomerForOrderVariables> fromJson(
    Map<String, dynamic> json,
  ) {
    return SetCustomerForOrderVariables.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SetCustomerForOrderVariables].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SetCustomerForOrderVariables, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      inputPointer => ZorphyLens<SetCustomerForOrderVariables, Object?>(
        path: inputPointer,
        get: (root) => root.input,
        set: (root, value) =>
            root.copyWith(input: value as CreateCustomerInput),
      ),
      _ => null,
    };
  }
}

abstract interface class SetCustomerForOrderVariablesCopyWith {
  SetCustomerForOrderVariables call({CreateCustomerInput? input});
}

final class _SetCustomerForOrderVariablesCopyWith
    implements SetCustomerForOrderVariablesCopyWith {
  const _SetCustomerForOrderVariablesCopyWith(this._value);

  final SetCustomerForOrderVariables _value;

  @override
  SetCustomerForOrderVariables call({Object? input}) {
    _value;
    return SetCustomerForOrderVariables.fromTrusted(
      input: input == null ? _value.input : input as CreateCustomerInput,
    );
  }
}

class SetCustomerForOrderVariablesMockData {
  SetCustomerForOrderVariablesMockData._();

  static SetCustomerForOrderVariables single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'SetCustomerForOrderVariablesMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return SetCustomerForOrderVariables.fromTrusted(
      input: CreateCustomerInputMockData.single(seed: seed, depth: depth + 1),
    );
  }

  static SetCustomerForOrderVariables? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SetCustomerForOrderVariables> list({int count = 10}) {
    return List<SetCustomerForOrderVariables>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SetCustomerForOrderVariablesWireFixtures {
  SetCustomerForOrderVariablesWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SetCustomerForOrderVariablesMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('input'));
    return maps;
  }
}

final class SetCustomerForOrderData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SetCustomerForOrderData.fromTrusted({
    required this.setCustomerForOrder,
  });

  final SetCustomerForOrderResult setCustomerForOrder;

  static const SetCustomerForOrderDataLenses lenses =
      SetCustomerForOrderDataLenses();

  static const ZorphyValueDescriptor<SetCustomerForOrderData> descriptor =
      _SetCustomerForOrderDataDescriptor._();

  static const String setCustomerForOrderPointer = '/setCustomerForOrder';

  SetCustomerForOrderDataCopyWith get copyWith =>
      _SetCustomerForOrderDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SetCustomerForOrderData &&
        this.setCustomerForOrder == other.setCustomerForOrder;
  }

  @override
  int get hashCode => Object.hashAll([setCustomerForOrder]);

  @override
  String toString() =>
      'SetCustomerForOrderData(setCustomerForOrder: ${setCustomerForOrder})';

  static ZorphyBoundaryResult<SetCustomerForOrderData> fromWire(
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
      return BoundaryErr<SetCustomerForOrderData>(
        targetType: 'SetCustomerForOrderData',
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
        if (!<String>{'setCustomerForOrder'}.contains(key)) {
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
    final Object? raw_setCustomerForOrder = rawMap['setCustomerForOrder'];
    SetCustomerForOrderResult? _setCustomerForOrder;
    final map_setCustomerForOrder = _boundaryObject(
      raw_setCustomerForOrder,
      setCustomerForOrderPointer,
      violations,
    );
    if (map_setCustomerForOrder != null) {
      SetCustomerForOrderResultGraphqlWire.fromWire(
        map_setCustomerForOrder,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _setCustomerForOrder = _boundaryAs<SetCustomerForOrderResult>(
            value,
            setCustomerForOrderPointer,
            violations,
          );
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, setCustomerForOrderPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SetCustomerForOrderData>(
        targetType: 'SetCustomerForOrderData',
        violations: violations,
      );
    }
    return BoundaryOk<SetCustomerForOrderData>(
      SetCustomerForOrderData.fromTrusted(
        setCustomerForOrder: _setCustomerForOrder!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SetCustomerForOrderData',
      );
    }
    final map = <String, Object?>{};
    map['setCustomerForOrder'] = this.setCustomerForOrder.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<SetCustomerForOrderData> fromJson(
    Map<String, dynamic> json,
  ) {
    return SetCustomerForOrderData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SetCustomerForOrderData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SetCustomerForOrderData, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      setCustomerForOrderPointer =>
        ZorphyLens<SetCustomerForOrderData, Object?>(
          path: setCustomerForOrderPointer,
          get: (root) => root.setCustomerForOrder,
          set: (root, value) => root.copyWith(
            setCustomerForOrder: value as SetCustomerForOrderResult,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class SetCustomerForOrderDataCopyWith {
  SetCustomerForOrderData call({
    SetCustomerForOrderResult? setCustomerForOrder,
  });
}

final class _SetCustomerForOrderDataCopyWith
    implements SetCustomerForOrderDataCopyWith {
  const _SetCustomerForOrderDataCopyWith(this._value);

  final SetCustomerForOrderData _value;

  @override
  SetCustomerForOrderData call({Object? setCustomerForOrder}) {
    _value;
    return SetCustomerForOrderData.fromTrusted(
      setCustomerForOrder: setCustomerForOrder == null
          ? _value.setCustomerForOrder
          : setCustomerForOrder as SetCustomerForOrderResult,
    );
  }
}

class SetCustomerForOrderDataMockData {
  SetCustomerForOrderDataMockData._();

  static SetCustomerForOrderData single({int seed = 0, int depth = 0}) {
    throw UnsupportedError(
      'SetCustomerForOrderDataMockData has no seedable value: setCustomerForOrder is SetCustomerForOrderResult, which this emitter cannot seed',
    );
  }

  static SetCustomerForOrderData? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SetCustomerForOrderData> list({int count = 10}) {
    return List<SetCustomerForOrderData>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SetCustomerForOrderDataWireFixtures {
  SetCustomerForOrderDataWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SetCustomerForOrderDataMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('setCustomerForOrder'));
    maps.add(
      Map<String, Object?>.of(base)..['setCustomerForOrder'] = 'not-a-list',
    );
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

/// Typed lenses over [SetCustomerForOrderVariables] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SetCustomerForOrderVariables.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SetCustomerForOrderVariablesLenses {
  const SetCustomerForOrderVariablesLenses();

  ZorphyLens<SetCustomerForOrderVariables, CreateCustomerInput> get input =>
      const ZorphyLens<SetCustomerForOrderVariables, CreateCustomerInput>(
        path: SetCustomerForOrderVariables.inputPointer,
        get: _getInput,
        set: _setInput,
      );

  static CreateCustomerInput _getInput(SetCustomerForOrderVariables root) =>
      root.input;

  static SetCustomerForOrderVariables _setInput(
    SetCustomerForOrderVariables root,
    CreateCustomerInput value,
  ) => root.copyWith(input: value);
}

/// Typed lenses over [SetCustomerForOrderData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SetCustomerForOrderData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SetCustomerForOrderDataLenses {
  const SetCustomerForOrderDataLenses();

  ZorphyLens<SetCustomerForOrderData, SetCustomerForOrderResult>
  get setCustomerForOrder =>
      const ZorphyLens<SetCustomerForOrderData, SetCustomerForOrderResult>(
        path: SetCustomerForOrderData.setCustomerForOrderPointer,
        get: _getSetCustomerForOrder,
        set: _setSetCustomerForOrder,
      );

  static SetCustomerForOrderResult _getSetCustomerForOrder(
    SetCustomerForOrderData root,
  ) => root.setCustomerForOrder;

  static SetCustomerForOrderData _setSetCustomerForOrder(
    SetCustomerForOrderData root,
    SetCustomerForOrderResult value,
  ) => root.copyWith(setCustomerForOrder: value);
}

/// Typed field descriptors over [SetCustomerForOrderVariables] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SetCustomerForOrderVariablesFields.all`.
abstract final class SetCustomerForOrderVariablesFields {
  static const ZorphyField<SetCustomerForOrderVariables, CreateCustomerInput>
  input = ZorphyField<SetCustomerForOrderVariables, CreateCustomerInput>(
    name: 'input',
    jsonKey: 'input',
    pointer: SetCustomerForOrderVariables.inputPointer,
    get: _getInput,
    set: _setInput,
  );

  static final List<ZorphyField<SetCustomerForOrderVariables, Object?>> all =
      List.unmodifiable([input.asObject]);

  static CreateCustomerInput _getInput(SetCustomerForOrderVariables root) =>
      root.input;

  static SetCustomerForOrderVariables _setInput(
    SetCustomerForOrderVariables root,
    CreateCustomerInput value,
  ) => root.copyWith(input: value);
}

/// Typed field descriptors over [SetCustomerForOrderData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SetCustomerForOrderDataFields.all`.
abstract final class SetCustomerForOrderDataFields {
  static const ZorphyField<SetCustomerForOrderData, SetCustomerForOrderResult>
  setCustomerForOrder =
      ZorphyField<SetCustomerForOrderData, SetCustomerForOrderResult>(
        name: 'setCustomerForOrder',
        jsonKey: 'setCustomerForOrder',
        pointer: SetCustomerForOrderData.setCustomerForOrderPointer,
        get: _getSetCustomerForOrder,
        set: _setSetCustomerForOrder,
      );

  static final List<ZorphyField<SetCustomerForOrderData, Object?>> all =
      List.unmodifiable([setCustomerForOrder.asObject]);

  static SetCustomerForOrderResult _getSetCustomerForOrder(
    SetCustomerForOrderData root,
  ) => root.setCustomerForOrder;

  static SetCustomerForOrderData _setSetCustomerForOrder(
    SetCustomerForOrderData root,
    SetCustomerForOrderResult value,
  ) => root.copyWith(setCustomerForOrder: value);
}

/// The reflection-free value descriptor for [SetCustomerForOrderVariables] (arrrrny/zorphy#1167).
final class _SetCustomerForOrderVariablesDescriptor
    implements ZorphyValueDescriptor<SetCustomerForOrderVariables> {
  const _SetCustomerForOrderVariablesDescriptor._();

  static final List<
    ZorphyDescriptorField<SetCustomerForOrderVariables, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<SetCustomerForOrderVariables, Object?>(
      'input',
      (entity) => entity.input,
      (entity, value) => entity.copyWith(input: value as CreateCustomerInput),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SetCustomerForOrderVariables.inputPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SetCustomerForOrderVariables.inputPointer,
  ];

  String get typeName {
    return 'SetCustomerForOrderVariables';
  }

  List<ZorphyDescriptorField<SetCustomerForOrderVariables, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<SetCustomerForOrderVariables, Object?>(
        'input',
        (entity) => entity.input,
        (entity, value) => entity.copyWith(input: value as CreateCustomerInput),
      ),
    ];
  }

  Map<String, Object?> toWire(SetCustomerForOrderVariables entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SetCustomerForOrderVariables> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SetCustomerForOrderVariables.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<SetCustomerForOrderVariables, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<SetCustomerForOrderVariables, Object?>?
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

/// The reflection-free value descriptor for [SetCustomerForOrderData] (arrrrny/zorphy#1167).
final class _SetCustomerForOrderDataDescriptor
    implements ZorphyValueDescriptor<SetCustomerForOrderData> {
  const _SetCustomerForOrderDataDescriptor._();

  static final List<ZorphyDescriptorField<SetCustomerForOrderData, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<SetCustomerForOrderData, Object?>(
      'setCustomerForOrder',
      (entity) => entity.setCustomerForOrder,
      (entity, value) => entity.copyWith(
        setCustomerForOrder: value as SetCustomerForOrderResult,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SetCustomerForOrderData.setCustomerForOrderPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SetCustomerForOrderData.setCustomerForOrderPointer,
  ];

  String get typeName {
    return 'SetCustomerForOrderData';
  }

  List<ZorphyDescriptorField<SetCustomerForOrderData, Object?>> get fields {
    return [
      ZorphyDescriptorField<SetCustomerForOrderData, Object?>(
        'setCustomerForOrder',
        (entity) => entity.setCustomerForOrder,
        (entity, value) => entity.copyWith(
          setCustomerForOrder: value as SetCustomerForOrderResult,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(SetCustomerForOrderData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SetCustomerForOrderData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SetCustomerForOrderData.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<SetCustomerForOrderData, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<SetCustomerForOrderData, Object?>?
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
