// dart format width=80
part of 'set_order_billing_address_operation.dart';

// ignore_for_file: type=lint
final class SetOrderBillingAddressVariables
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SetOrderBillingAddressVariables.fromTrusted({required this.input});

  final CreateAddressInput input;

  static const SetOrderBillingAddressVariablesLenses lenses =
      SetOrderBillingAddressVariablesLenses();

  static const ZorphyValueDescriptor<SetOrderBillingAddressVariables>
  descriptor = _SetOrderBillingAddressVariablesDescriptor._();

  static const String inputPointer = '/input';

  SetOrderBillingAddressVariablesCopyWith get copyWith =>
      _SetOrderBillingAddressVariablesCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SetOrderBillingAddressVariables &&
        this.input == other.input;
  }

  @override
  int get hashCode => Object.hashAll([input]);

  @override
  String toString() => 'SetOrderBillingAddressVariables(input: ${input})';

  static ZorphyBoundaryResult<SetOrderBillingAddressVariables> fromWire(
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
      return BoundaryErr<SetOrderBillingAddressVariables>(
        targetType: 'SetOrderBillingAddressVariables',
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
      return BoundaryErr<SetOrderBillingAddressVariables>(
        targetType: 'SetOrderBillingAddressVariables',
        violations: violations,
      );
    }
    return BoundaryOk<SetOrderBillingAddressVariables>(
      SetOrderBillingAddressVariables.fromTrusted(input: _input!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SetOrderBillingAddressVariables',
      );
    }
    final map = <String, Object?>{};
    map['input'] = this.input.toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<SetOrderBillingAddressVariables> fromJson(
    Map<String, dynamic> json,
  ) {
    return SetOrderBillingAddressVariables.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SetOrderBillingAddressVariables].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SetOrderBillingAddressVariables, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      inputPointer => ZorphyLens<SetOrderBillingAddressVariables, Object?>(
        path: inputPointer,
        get: (root) => root.input,
        set: (root, value) => root.copyWith(input: value as CreateAddressInput),
      ),
      _ => null,
    };
  }
}

abstract interface class SetOrderBillingAddressVariablesCopyWith {
  SetOrderBillingAddressVariables call({CreateAddressInput? input});
}

final class _SetOrderBillingAddressVariablesCopyWith
    implements SetOrderBillingAddressVariablesCopyWith {
  const _SetOrderBillingAddressVariablesCopyWith(this._value);

  final SetOrderBillingAddressVariables _value;

  @override
  SetOrderBillingAddressVariables call({Object? input}) {
    _value;
    return SetOrderBillingAddressVariables.fromTrusted(
      input: input == null ? _value.input : input as CreateAddressInput,
    );
  }
}

class SetOrderBillingAddressVariablesMockData {
  SetOrderBillingAddressVariablesMockData._();

  static SetOrderBillingAddressVariables single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'SetOrderBillingAddressVariablesMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return SetOrderBillingAddressVariables.fromTrusted(
      input: CreateAddressInputMockData.single(seed: seed, depth: depth + 1),
    );
  }

  static SetOrderBillingAddressVariables? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SetOrderBillingAddressVariables> list({int count = 10}) {
    return List<SetOrderBillingAddressVariables>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SetOrderBillingAddressVariablesWireFixtures {
  SetOrderBillingAddressVariablesWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SetOrderBillingAddressVariablesMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('input'));
    return maps;
  }
}

final class SetOrderBillingAddressData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SetOrderBillingAddressData.fromTrusted({
    required this.setOrderBillingAddress,
  });

  final ActiveOrderResult setOrderBillingAddress;

  static const SetOrderBillingAddressDataLenses lenses =
      SetOrderBillingAddressDataLenses();

  static const ZorphyValueDescriptor<SetOrderBillingAddressData> descriptor =
      _SetOrderBillingAddressDataDescriptor._();

  static const String setOrderBillingAddressPointer = '/setOrderBillingAddress';

  SetOrderBillingAddressDataCopyWith get copyWith =>
      _SetOrderBillingAddressDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SetOrderBillingAddressData &&
        this.setOrderBillingAddress == other.setOrderBillingAddress;
  }

  @override
  int get hashCode => Object.hashAll([setOrderBillingAddress]);

  @override
  String toString() =>
      'SetOrderBillingAddressData(setOrderBillingAddress: ${setOrderBillingAddress})';

  static ZorphyBoundaryResult<SetOrderBillingAddressData> fromWire(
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
      return BoundaryErr<SetOrderBillingAddressData>(
        targetType: 'SetOrderBillingAddressData',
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
        if (!<String>{'setOrderBillingAddress'}.contains(key)) {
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
    final Object? raw_setOrderBillingAddress = rawMap['setOrderBillingAddress'];
    ActiveOrderResult? _setOrderBillingAddress;
    final map_setOrderBillingAddress = _boundaryObject(
      raw_setOrderBillingAddress,
      setOrderBillingAddressPointer,
      violations,
    );
    if (map_setOrderBillingAddress != null) {
      ActiveOrderResultGraphqlWire.fromWire(
        map_setOrderBillingAddress,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _setOrderBillingAddress = _boundaryAs<ActiveOrderResult>(
            value,
            setOrderBillingAddressPointer,
            violations,
          );
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, setOrderBillingAddressPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SetOrderBillingAddressData>(
        targetType: 'SetOrderBillingAddressData',
        violations: violations,
      );
    }
    return BoundaryOk<SetOrderBillingAddressData>(
      SetOrderBillingAddressData.fromTrusted(
        setOrderBillingAddress: _setOrderBillingAddress!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SetOrderBillingAddressData',
      );
    }
    final map = <String, Object?>{};
    map['setOrderBillingAddress'] = this.setOrderBillingAddress.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<SetOrderBillingAddressData> fromJson(
    Map<String, dynamic> json,
  ) {
    return SetOrderBillingAddressData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SetOrderBillingAddressData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SetOrderBillingAddressData, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      setOrderBillingAddressPointer =>
        ZorphyLens<SetOrderBillingAddressData, Object?>(
          path: setOrderBillingAddressPointer,
          get: (root) => root.setOrderBillingAddress,
          set: (root, value) =>
              root.copyWith(setOrderBillingAddress: value as ActiveOrderResult),
        ),
      _ => null,
    };
  }
}

abstract interface class SetOrderBillingAddressDataCopyWith {
  SetOrderBillingAddressData call({ActiveOrderResult? setOrderBillingAddress});
}

final class _SetOrderBillingAddressDataCopyWith
    implements SetOrderBillingAddressDataCopyWith {
  const _SetOrderBillingAddressDataCopyWith(this._value);

  final SetOrderBillingAddressData _value;

  @override
  SetOrderBillingAddressData call({Object? setOrderBillingAddress}) {
    _value;
    return SetOrderBillingAddressData.fromTrusted(
      setOrderBillingAddress: setOrderBillingAddress == null
          ? _value.setOrderBillingAddress
          : setOrderBillingAddress as ActiveOrderResult,
    );
  }
}

class SetOrderBillingAddressDataMockData {
  SetOrderBillingAddressDataMockData._();

  static SetOrderBillingAddressData single({int seed = 0, int depth = 0}) {
    throw UnsupportedError(
      'SetOrderBillingAddressDataMockData has no seedable value: setOrderBillingAddress is ActiveOrderResult, which this emitter cannot seed',
    );
  }

  static SetOrderBillingAddressData? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SetOrderBillingAddressData> list({int count = 10}) {
    return List<SetOrderBillingAddressData>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SetOrderBillingAddressDataWireFixtures {
  SetOrderBillingAddressDataWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SetOrderBillingAddressDataMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('setOrderBillingAddress'));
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

/// Typed lenses over [SetOrderBillingAddressVariables] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SetOrderBillingAddressVariables.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SetOrderBillingAddressVariablesLenses {
  const SetOrderBillingAddressVariablesLenses();

  ZorphyLens<SetOrderBillingAddressVariables, CreateAddressInput> get input =>
      const ZorphyLens<SetOrderBillingAddressVariables, CreateAddressInput>(
        path: SetOrderBillingAddressVariables.inputPointer,
        get: _getInput,
        set: _setInput,
      );

  static CreateAddressInput _getInput(SetOrderBillingAddressVariables root) =>
      root.input;

  static SetOrderBillingAddressVariables _setInput(
    SetOrderBillingAddressVariables root,
    CreateAddressInput value,
  ) => root.copyWith(input: value);
}

/// Typed lenses over [SetOrderBillingAddressData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SetOrderBillingAddressData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SetOrderBillingAddressDataLenses {
  const SetOrderBillingAddressDataLenses();

  ZorphyLens<SetOrderBillingAddressData, ActiveOrderResult>
  get setOrderBillingAddress =>
      const ZorphyLens<SetOrderBillingAddressData, ActiveOrderResult>(
        path: SetOrderBillingAddressData.setOrderBillingAddressPointer,
        get: _getSetOrderBillingAddress,
        set: _setSetOrderBillingAddress,
      );

  static ActiveOrderResult _getSetOrderBillingAddress(
    SetOrderBillingAddressData root,
  ) => root.setOrderBillingAddress;

  static SetOrderBillingAddressData _setSetOrderBillingAddress(
    SetOrderBillingAddressData root,
    ActiveOrderResult value,
  ) => root.copyWith(setOrderBillingAddress: value);
}

/// Typed field descriptors over [SetOrderBillingAddressVariables] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SetOrderBillingAddressVariablesFields.all`.
abstract final class SetOrderBillingAddressVariablesFields {
  static const ZorphyField<SetOrderBillingAddressVariables, CreateAddressInput>
  input = ZorphyField<SetOrderBillingAddressVariables, CreateAddressInput>(
    name: 'input',
    jsonKey: 'input',
    pointer: SetOrderBillingAddressVariables.inputPointer,
    get: _getInput,
    set: _setInput,
  );

  static final List<ZorphyField<SetOrderBillingAddressVariables, Object?>> all =
      List.unmodifiable([input.asObject]);

  static CreateAddressInput _getInput(SetOrderBillingAddressVariables root) =>
      root.input;

  static SetOrderBillingAddressVariables _setInput(
    SetOrderBillingAddressVariables root,
    CreateAddressInput value,
  ) => root.copyWith(input: value);
}

/// Typed field descriptors over [SetOrderBillingAddressData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SetOrderBillingAddressDataFields.all`.
abstract final class SetOrderBillingAddressDataFields {
  static const ZorphyField<SetOrderBillingAddressData, ActiveOrderResult>
  setOrderBillingAddress =
      ZorphyField<SetOrderBillingAddressData, ActiveOrderResult>(
        name: 'setOrderBillingAddress',
        jsonKey: 'setOrderBillingAddress',
        pointer: SetOrderBillingAddressData.setOrderBillingAddressPointer,
        get: _getSetOrderBillingAddress,
        set: _setSetOrderBillingAddress,
      );

  static final List<ZorphyField<SetOrderBillingAddressData, Object?>> all =
      List.unmodifiable([setOrderBillingAddress.asObject]);

  static ActiveOrderResult _getSetOrderBillingAddress(
    SetOrderBillingAddressData root,
  ) => root.setOrderBillingAddress;

  static SetOrderBillingAddressData _setSetOrderBillingAddress(
    SetOrderBillingAddressData root,
    ActiveOrderResult value,
  ) => root.copyWith(setOrderBillingAddress: value);
}

/// The reflection-free value descriptor for [SetOrderBillingAddressVariables] (arrrrny/zorphy#1167).
final class _SetOrderBillingAddressVariablesDescriptor
    implements ZorphyValueDescriptor<SetOrderBillingAddressVariables> {
  const _SetOrderBillingAddressVariablesDescriptor._();

  static final List<
    ZorphyDescriptorField<SetOrderBillingAddressVariables, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<SetOrderBillingAddressVariables, Object?>(
      'input',
      (entity) => entity.input,
      (entity, value) => entity.copyWith(input: value as CreateAddressInput),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SetOrderBillingAddressVariables.inputPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SetOrderBillingAddressVariables.inputPointer,
  ];

  String get typeName {
    return 'SetOrderBillingAddressVariables';
  }

  List<ZorphyDescriptorField<SetOrderBillingAddressVariables, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<SetOrderBillingAddressVariables, Object?>(
        'input',
        (entity) => entity.input,
        (entity, value) => entity.copyWith(input: value as CreateAddressInput),
      ),
    ];
  }

  Map<String, Object?> toWire(SetOrderBillingAddressVariables entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SetOrderBillingAddressVariables> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SetOrderBillingAddressVariables.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<SetOrderBillingAddressVariables, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<SetOrderBillingAddressVariables, Object?>?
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

/// The reflection-free value descriptor for [SetOrderBillingAddressData] (arrrrny/zorphy#1167).
final class _SetOrderBillingAddressDataDescriptor
    implements ZorphyValueDescriptor<SetOrderBillingAddressData> {
  const _SetOrderBillingAddressDataDescriptor._();

  static final List<ZorphyDescriptorField<SetOrderBillingAddressData, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<SetOrderBillingAddressData, Object?>(
      'setOrderBillingAddress',
      (entity) => entity.setOrderBillingAddress,
      (entity, value) =>
          entity.copyWith(setOrderBillingAddress: value as ActiveOrderResult),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SetOrderBillingAddressData.setOrderBillingAddressPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SetOrderBillingAddressData.setOrderBillingAddressPointer,
  ];

  String get typeName {
    return 'SetOrderBillingAddressData';
  }

  List<ZorphyDescriptorField<SetOrderBillingAddressData, Object?>> get fields {
    return [
      ZorphyDescriptorField<SetOrderBillingAddressData, Object?>(
        'setOrderBillingAddress',
        (entity) => entity.setOrderBillingAddress,
        (entity, value) =>
            entity.copyWith(setOrderBillingAddress: value as ActiveOrderResult),
      ),
    ];
  }

  Map<String, Object?> toWire(SetOrderBillingAddressData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SetOrderBillingAddressData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SetOrderBillingAddressData.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<SetOrderBillingAddressData, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<SetOrderBillingAddressData, Object?>?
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
