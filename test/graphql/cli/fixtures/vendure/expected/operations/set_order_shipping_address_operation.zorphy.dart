// dart format width=80
part of 'set_order_shipping_address_operation.dart';

// ignore_for_file: type=lint
final class SetOrderShippingAddressVariables
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SetOrderShippingAddressVariables.fromTrusted({required this.input});

  final CreateAddressInput input;

  static const SetOrderShippingAddressVariablesLenses lenses =
      SetOrderShippingAddressVariablesLenses();

  static const ZorphyValueDescriptor<SetOrderShippingAddressVariables>
  descriptor = _SetOrderShippingAddressVariablesDescriptor._();

  static const String inputPointer = '/input';

  SetOrderShippingAddressVariablesCopyWith get copyWith =>
      _SetOrderShippingAddressVariablesCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SetOrderShippingAddressVariables &&
        this.input == other.input;
  }

  @override
  int get hashCode => Object.hashAll([input]);

  @override
  String toString() => 'SetOrderShippingAddressVariables(input: ${input})';

  static ZorphyBoundaryResult<SetOrderShippingAddressVariables> fromWire(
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
      return BoundaryErr<SetOrderShippingAddressVariables>(
        targetType: 'SetOrderShippingAddressVariables',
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
    CreateAddressInput? _input;
    final map_input = _boundaryObject(raw_input, inputPointer, violations);
    if (map_input != null) {
      CreateAddressInput.fromWire(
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
      return BoundaryErr<SetOrderShippingAddressVariables>(
        targetType: 'SetOrderShippingAddressVariables',
        violations: violations,
      );
    }
    return BoundaryOk<SetOrderShippingAddressVariables>(
      SetOrderShippingAddressVariables.fromTrusted(input: _input!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SetOrderShippingAddressVariables',
      );
    }
    final map = <String, Object?>{};
    map['input'] = this.input.toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<SetOrderShippingAddressVariables> fromJson(
    Map<String, dynamic> json,
  ) {
    return SetOrderShippingAddressVariables.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SetOrderShippingAddressVariables].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SetOrderShippingAddressVariables, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      inputPointer => ZorphyLens<SetOrderShippingAddressVariables, Object?>(
        path: inputPointer,
        get: (root) => root.input,
        set: (root, value) => root.copyWith(input: value as CreateAddressInput),
      ),
      _ => null,
    };
  }
}

abstract interface class SetOrderShippingAddressVariablesCopyWith {
  SetOrderShippingAddressVariables call({CreateAddressInput? input});
}

final class _SetOrderShippingAddressVariablesCopyWith
    implements SetOrderShippingAddressVariablesCopyWith {
  const _SetOrderShippingAddressVariablesCopyWith(this._value);

  final SetOrderShippingAddressVariables _value;

  @override
  SetOrderShippingAddressVariables call({Object? input}) {
    _value;
    return SetOrderShippingAddressVariables.fromTrusted(
      input: input == null ? _value.input : input as CreateAddressInput,
    );
  }
}

class SetOrderShippingAddressVariablesMockData {
  SetOrderShippingAddressVariablesMockData._();

  static SetOrderShippingAddressVariables single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'SetOrderShippingAddressVariablesMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return SetOrderShippingAddressVariables.fromTrusted(
      input: CreateAddressInputMockData.single(seed: seed, depth: depth + 1),
    );
  }

  static SetOrderShippingAddressVariables? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SetOrderShippingAddressVariables> list({int count = 10}) {
    return List<SetOrderShippingAddressVariables>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SetOrderShippingAddressVariablesWireFixtures {
  SetOrderShippingAddressVariablesWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SetOrderShippingAddressVariablesMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('input'));
    return maps;
  }
}

final class SetOrderShippingAddressData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SetOrderShippingAddressData.fromTrusted({
    required this.setOrderShippingAddress,
  });

  final ActiveOrderResult setOrderShippingAddress;

  static const SetOrderShippingAddressDataLenses lenses =
      SetOrderShippingAddressDataLenses();

  static const ZorphyValueDescriptor<SetOrderShippingAddressData> descriptor =
      _SetOrderShippingAddressDataDescriptor._();

  static const String setOrderShippingAddressPointer =
      '/setOrderShippingAddress';

  SetOrderShippingAddressDataCopyWith get copyWith =>
      _SetOrderShippingAddressDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SetOrderShippingAddressData &&
        this.setOrderShippingAddress == other.setOrderShippingAddress;
  }

  @override
  int get hashCode => Object.hashAll([setOrderShippingAddress]);

  @override
  String toString() =>
      'SetOrderShippingAddressData(setOrderShippingAddress: ${setOrderShippingAddress})';

  static ZorphyBoundaryResult<SetOrderShippingAddressData> fromWire(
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
      return BoundaryErr<SetOrderShippingAddressData>(
        targetType: 'SetOrderShippingAddressData',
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
        if (!<String>{'setOrderShippingAddress'}.contains(key)) {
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
    final Object? raw_setOrderShippingAddress =
        rawMap['setOrderShippingAddress'];
    ActiveOrderResult? _setOrderShippingAddress;
    final map_setOrderShippingAddress = _boundaryObject(
      raw_setOrderShippingAddress,
      setOrderShippingAddressPointer,
      violations,
    );
    if (map_setOrderShippingAddress != null) {
      ActiveOrderResultGraphqlWire.fromWire(
        map_setOrderShippingAddress,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _setOrderShippingAddress = _boundaryAs<ActiveOrderResult>(
            value,
            setOrderShippingAddressPointer,
            violations,
          );
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, setOrderShippingAddressPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SetOrderShippingAddressData>(
        targetType: 'SetOrderShippingAddressData',
        violations: violations,
      );
    }
    return BoundaryOk<SetOrderShippingAddressData>(
      SetOrderShippingAddressData.fromTrusted(
        setOrderShippingAddress: _setOrderShippingAddress!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SetOrderShippingAddressData',
      );
    }
    final map = <String, Object?>{};
    map['setOrderShippingAddress'] = this.setOrderShippingAddress.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<SetOrderShippingAddressData> fromJson(
    Map<String, dynamic> json,
  ) {
    return SetOrderShippingAddressData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SetOrderShippingAddressData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SetOrderShippingAddressData, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      setOrderShippingAddressPointer =>
        ZorphyLens<SetOrderShippingAddressData, Object?>(
          path: setOrderShippingAddressPointer,
          get: (root) => root.setOrderShippingAddress,
          set: (root, value) => root.copyWith(
            setOrderShippingAddress: value as ActiveOrderResult,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class SetOrderShippingAddressDataCopyWith {
  SetOrderShippingAddressData call({
    ActiveOrderResult? setOrderShippingAddress,
  });
}

final class _SetOrderShippingAddressDataCopyWith
    implements SetOrderShippingAddressDataCopyWith {
  const _SetOrderShippingAddressDataCopyWith(this._value);

  final SetOrderShippingAddressData _value;

  @override
  SetOrderShippingAddressData call({Object? setOrderShippingAddress}) {
    _value;
    return SetOrderShippingAddressData.fromTrusted(
      setOrderShippingAddress: setOrderShippingAddress == null
          ? _value.setOrderShippingAddress
          : setOrderShippingAddress as ActiveOrderResult,
    );
  }
}

class SetOrderShippingAddressDataMockData {
  SetOrderShippingAddressDataMockData._();

  static SetOrderShippingAddressData single({int seed = 0, int depth = 0}) {
    throw UnsupportedError(
      'SetOrderShippingAddressDataMockData has no seedable value: setOrderShippingAddress is ActiveOrderResult, which this emitter cannot seed',
    );
  }

  static SetOrderShippingAddressData? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SetOrderShippingAddressData> list({int count = 10}) {
    return List<SetOrderShippingAddressData>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SetOrderShippingAddressDataWireFixtures {
  SetOrderShippingAddressDataWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SetOrderShippingAddressDataMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('setOrderShippingAddress'));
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

/// Typed lenses over [SetOrderShippingAddressVariables] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SetOrderShippingAddressVariables.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SetOrderShippingAddressVariablesLenses {
  const SetOrderShippingAddressVariablesLenses();

  ZorphyLens<SetOrderShippingAddressVariables, CreateAddressInput> get input =>
      const ZorphyLens<SetOrderShippingAddressVariables, CreateAddressInput>(
        path: SetOrderShippingAddressVariables.inputPointer,
        get: _getInput,
        set: _setInput,
      );

  static CreateAddressInput _getInput(SetOrderShippingAddressVariables root) =>
      root.input;

  static SetOrderShippingAddressVariables _setInput(
    SetOrderShippingAddressVariables root,
    CreateAddressInput value,
  ) => root.copyWith(input: value);
}

/// Typed lenses over [SetOrderShippingAddressData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SetOrderShippingAddressData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SetOrderShippingAddressDataLenses {
  const SetOrderShippingAddressDataLenses();

  ZorphyLens<SetOrderShippingAddressData, ActiveOrderResult>
  get setOrderShippingAddress =>
      const ZorphyLens<SetOrderShippingAddressData, ActiveOrderResult>(
        path: SetOrderShippingAddressData.setOrderShippingAddressPointer,
        get: _getSetOrderShippingAddress,
        set: _setSetOrderShippingAddress,
      );

  static ActiveOrderResult _getSetOrderShippingAddress(
    SetOrderShippingAddressData root,
  ) => root.setOrderShippingAddress;

  static SetOrderShippingAddressData _setSetOrderShippingAddress(
    SetOrderShippingAddressData root,
    ActiveOrderResult value,
  ) => root.copyWith(setOrderShippingAddress: value);
}

/// Typed field descriptors over [SetOrderShippingAddressVariables] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SetOrderShippingAddressVariablesFields.all`.
abstract final class SetOrderShippingAddressVariablesFields {
  static const ZorphyField<SetOrderShippingAddressVariables, CreateAddressInput>
  input = ZorphyField<SetOrderShippingAddressVariables, CreateAddressInput>(
    name: 'input',
    jsonKey: 'input',
    pointer: SetOrderShippingAddressVariables.inputPointer,
    get: _getInput,
    set: _setInput,
  );

  static final List<ZorphyField<SetOrderShippingAddressVariables, Object?>>
  all = List.unmodifiable([input.asObject]);

  static CreateAddressInput _getInput(SetOrderShippingAddressVariables root) =>
      root.input;

  static SetOrderShippingAddressVariables _setInput(
    SetOrderShippingAddressVariables root,
    CreateAddressInput value,
  ) => root.copyWith(input: value);
}

/// Typed field descriptors over [SetOrderShippingAddressData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SetOrderShippingAddressDataFields.all`.
abstract final class SetOrderShippingAddressDataFields {
  static const ZorphyField<SetOrderShippingAddressData, ActiveOrderResult>
  setOrderShippingAddress =
      ZorphyField<SetOrderShippingAddressData, ActiveOrderResult>(
        name: 'setOrderShippingAddress',
        jsonKey: 'setOrderShippingAddress',
        pointer: SetOrderShippingAddressData.setOrderShippingAddressPointer,
        get: _getSetOrderShippingAddress,
        set: _setSetOrderShippingAddress,
      );

  static final List<ZorphyField<SetOrderShippingAddressData, Object?>> all =
      List.unmodifiable([setOrderShippingAddress.asObject]);

  static ActiveOrderResult _getSetOrderShippingAddress(
    SetOrderShippingAddressData root,
  ) => root.setOrderShippingAddress;

  static SetOrderShippingAddressData _setSetOrderShippingAddress(
    SetOrderShippingAddressData root,
    ActiveOrderResult value,
  ) => root.copyWith(setOrderShippingAddress: value);
}

/// The reflection-free value descriptor for [SetOrderShippingAddressVariables] (arrrrny/zorphy#1167).
final class _SetOrderShippingAddressVariablesDescriptor
    implements ZorphyValueDescriptor<SetOrderShippingAddressVariables> {
  const _SetOrderShippingAddressVariablesDescriptor._();

  static final List<
    ZorphyDescriptorField<SetOrderShippingAddressVariables, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<SetOrderShippingAddressVariables, Object?>(
      'input',
      (entity) => entity.input,
      (entity, value) => entity.copyWith(input: value as CreateAddressInput),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SetOrderShippingAddressVariables.inputPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SetOrderShippingAddressVariables.inputPointer,
  ];

  String get typeName {
    return 'SetOrderShippingAddressVariables';
  }

  List<ZorphyDescriptorField<SetOrderShippingAddressVariables, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<SetOrderShippingAddressVariables, Object?>(
        'input',
        (entity) => entity.input,
        (entity, value) => entity.copyWith(input: value as CreateAddressInput),
      ),
    ];
  }

  Map<String, Object?> toWire(SetOrderShippingAddressVariables entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SetOrderShippingAddressVariables> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SetOrderShippingAddressVariables.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<SetOrderShippingAddressVariables, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<SetOrderShippingAddressVariables, Object?>?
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

/// The reflection-free value descriptor for [SetOrderShippingAddressData] (arrrrny/zorphy#1167).
final class _SetOrderShippingAddressDataDescriptor
    implements ZorphyValueDescriptor<SetOrderShippingAddressData> {
  const _SetOrderShippingAddressDataDescriptor._();

  static final List<ZorphyDescriptorField<SetOrderShippingAddressData, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<SetOrderShippingAddressData, Object?>(
      'setOrderShippingAddress',
      (entity) => entity.setOrderShippingAddress,
      (entity, value) =>
          entity.copyWith(setOrderShippingAddress: value as ActiveOrderResult),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SetOrderShippingAddressData.setOrderShippingAddressPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SetOrderShippingAddressData.setOrderShippingAddressPointer,
  ];

  String get typeName {
    return 'SetOrderShippingAddressData';
  }

  List<ZorphyDescriptorField<SetOrderShippingAddressData, Object?>> get fields {
    return [
      ZorphyDescriptorField<SetOrderShippingAddressData, Object?>(
        'setOrderShippingAddress',
        (entity) => entity.setOrderShippingAddress,
        (entity, value) => entity.copyWith(
          setOrderShippingAddress: value as ActiveOrderResult,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(SetOrderShippingAddressData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SetOrderShippingAddressData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SetOrderShippingAddressData.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<SetOrderShippingAddressData, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<SetOrderShippingAddressData, Object?>?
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
