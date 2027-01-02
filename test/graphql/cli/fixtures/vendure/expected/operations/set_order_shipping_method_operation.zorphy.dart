// dart format width=80
part of 'set_order_shipping_method_operation.dart';

// ignore_for_file: type=lint
final class SetOrderShippingMethodVariables
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  SetOrderShippingMethodVariables.fromTrusted({
    required List<String> shippingMethodId,
  }) : shippingMethodId = List<String>.unmodifiable(shippingMethodId);

  final List<String> shippingMethodId;

  static const SetOrderShippingMethodVariablesLenses lenses =
      SetOrderShippingMethodVariablesLenses();

  static const ZorphyValueDescriptor<SetOrderShippingMethodVariables>
  descriptor = _SetOrderShippingMethodVariablesDescriptor._();

  static const String shippingMethodIdPointer = '/shippingMethodId';

  SetOrderShippingMethodVariablesCopyWith get copyWith =>
      _SetOrderShippingMethodVariablesCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SetOrderShippingMethodVariables &&
        ZorphyCollections.equals(this.shippingMethodId, other.shippingMethodId);
  }

  @override
  int get hashCode =>
      Object.hashAll([ZorphyCollections.hash(shippingMethodId)]);

  @override
  String toString() =>
      'SetOrderShippingMethodVariables(shippingMethodId: ${shippingMethodId})';

  static ZorphyBoundaryResult<SetOrderShippingMethodVariables> fromWire(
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
      return BoundaryErr<SetOrderShippingMethodVariables>(
        targetType: 'SetOrderShippingMethodVariables',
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
        if (!<String>{'shippingMethodId'}.contains(key)) {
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
    final Object? raw_shippingMethodId = rawMap['shippingMethodId'];
    List<String>? _shippingMethodId;
    final list_shippingMethodId = _boundaryList(
      raw_shippingMethodId,
      shippingMethodIdPointer,
      violations,
    );
    if (list_shippingMethodId != null) {
      final decoded_shippingMethodId = <String>[];
      for (var i = 0; i < list_shippingMethodId.length; i++) {
        final path_shippingMethodId = shippingMethodIdPointer + '[$i]';
        final element_shippingMethodId = _boundaryAs<String>(
          list_shippingMethodId[i],
          path_shippingMethodId,
          violations,
        );
        if (element_shippingMethodId != null) {
          decoded_shippingMethodId.add(element_shippingMethodId);
        }
      }
      _shippingMethodId = decoded_shippingMethodId;
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SetOrderShippingMethodVariables>(
        targetType: 'SetOrderShippingMethodVariables',
        violations: violations,
      );
    }
    return BoundaryOk<SetOrderShippingMethodVariables>(
      SetOrderShippingMethodVariables.fromTrusted(
        shippingMethodId: _shippingMethodId!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SetOrderShippingMethodVariables',
      );
    }
    final map = <String, Object?>{};
    map['shippingMethodId'] = this.shippingMethodId;
    return map;
  }

  static ZorphyBoundaryResult<SetOrderShippingMethodVariables> fromJson(
    Map<String, dynamic> json,
  ) {
    return SetOrderShippingMethodVariables.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SetOrderShippingMethodVariables].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SetOrderShippingMethodVariables, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      shippingMethodIdPointer =>
        ZorphyLens<SetOrderShippingMethodVariables, Object?>(
          path: shippingMethodIdPointer,
          get: (root) => root.shippingMethodId,
          set: (root, value) =>
              root.copyWith(shippingMethodId: value as List<String>),
        ),
      _ => null,
    };
  }
}

abstract interface class SetOrderShippingMethodVariablesCopyWith {
  SetOrderShippingMethodVariables call({List<String>? shippingMethodId});
}

final class _SetOrderShippingMethodVariablesCopyWith
    implements SetOrderShippingMethodVariablesCopyWith {
  const _SetOrderShippingMethodVariablesCopyWith(this._value);

  final SetOrderShippingMethodVariables _value;

  @override
  SetOrderShippingMethodVariables call({Object? shippingMethodId}) {
    _value;
    return SetOrderShippingMethodVariables.fromTrusted(
      shippingMethodId: shippingMethodId == null
          ? _value.shippingMethodId
          : shippingMethodId as List<String>,
    );
  }
}

class SetOrderShippingMethodVariablesMockData {
  SetOrderShippingMethodVariablesMockData._();

  static SetOrderShippingMethodVariables single({int seed = 0, int depth = 0}) {
    return SetOrderShippingMethodVariables.fromTrusted(
      shippingMethodId: ['shippingmethodid-${seed}'],
    );
  }

  static SetOrderShippingMethodVariables? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SetOrderShippingMethodVariables> list({int count = 10}) {
    return List<SetOrderShippingMethodVariables>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SetOrderShippingMethodVariablesWireFixtures {
  SetOrderShippingMethodVariablesWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SetOrderShippingMethodVariablesMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('shippingMethodId'));
    maps.add(
      Map<String, Object?>.of(base)..['shippingMethodId'] = 'not-a-list',
    );
    return maps;
  }
}

final class SetOrderShippingMethodData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SetOrderShippingMethodData.fromTrusted({
    required this.setOrderShippingMethod,
  });

  final SetOrderShippingMethodResult setOrderShippingMethod;

  static const SetOrderShippingMethodDataLenses lenses =
      SetOrderShippingMethodDataLenses();

  static const ZorphyValueDescriptor<SetOrderShippingMethodData> descriptor =
      _SetOrderShippingMethodDataDescriptor._();

  static const String setOrderShippingMethodPointer = '/setOrderShippingMethod';

  SetOrderShippingMethodDataCopyWith get copyWith =>
      _SetOrderShippingMethodDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SetOrderShippingMethodData &&
        this.setOrderShippingMethod == other.setOrderShippingMethod;
  }

  @override
  int get hashCode => Object.hashAll([setOrderShippingMethod]);

  @override
  String toString() =>
      'SetOrderShippingMethodData(setOrderShippingMethod: ${setOrderShippingMethod})';

  static ZorphyBoundaryResult<SetOrderShippingMethodData> fromWire(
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
      return BoundaryErr<SetOrderShippingMethodData>(
        targetType: 'SetOrderShippingMethodData',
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
        if (!<String>{'setOrderShippingMethod'}.contains(key)) {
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
    final Object? raw_setOrderShippingMethod = rawMap['setOrderShippingMethod'];
    SetOrderShippingMethodResult? _setOrderShippingMethod;
    final map_setOrderShippingMethod = _boundaryObject(
      raw_setOrderShippingMethod,
      setOrderShippingMethodPointer,
      violations,
    );
    if (map_setOrderShippingMethod != null) {
      SetOrderShippingMethodResultGraphqlWire.fromWire(
        map_setOrderShippingMethod,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _setOrderShippingMethod = _boundaryAs<SetOrderShippingMethodResult>(
            value,
            setOrderShippingMethodPointer,
            violations,
          );
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, setOrderShippingMethodPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SetOrderShippingMethodData>(
        targetType: 'SetOrderShippingMethodData',
        violations: violations,
      );
    }
    return BoundaryOk<SetOrderShippingMethodData>(
      SetOrderShippingMethodData.fromTrusted(
        setOrderShippingMethod: _setOrderShippingMethod!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SetOrderShippingMethodData',
      );
    }
    final map = <String, Object?>{};
    map['setOrderShippingMethod'] = this.setOrderShippingMethod.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<SetOrderShippingMethodData> fromJson(
    Map<String, dynamic> json,
  ) {
    return SetOrderShippingMethodData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SetOrderShippingMethodData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SetOrderShippingMethodData, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      setOrderShippingMethodPointer =>
        ZorphyLens<SetOrderShippingMethodData, Object?>(
          path: setOrderShippingMethodPointer,
          get: (root) => root.setOrderShippingMethod,
          set: (root, value) => root.copyWith(
            setOrderShippingMethod: value as SetOrderShippingMethodResult,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class SetOrderShippingMethodDataCopyWith {
  SetOrderShippingMethodData call({
    SetOrderShippingMethodResult? setOrderShippingMethod,
  });
}

final class _SetOrderShippingMethodDataCopyWith
    implements SetOrderShippingMethodDataCopyWith {
  const _SetOrderShippingMethodDataCopyWith(this._value);

  final SetOrderShippingMethodData _value;

  @override
  SetOrderShippingMethodData call({Object? setOrderShippingMethod}) {
    _value;
    return SetOrderShippingMethodData.fromTrusted(
      setOrderShippingMethod: setOrderShippingMethod == null
          ? _value.setOrderShippingMethod
          : setOrderShippingMethod as SetOrderShippingMethodResult,
    );
  }
}

class SetOrderShippingMethodDataMockData {
  SetOrderShippingMethodDataMockData._();

  static SetOrderShippingMethodData single({int seed = 0, int depth = 0}) {
    throw UnsupportedError(
      'SetOrderShippingMethodDataMockData has no seedable value: setOrderShippingMethod is SetOrderShippingMethodResult, which this emitter cannot seed',
    );
  }

  static SetOrderShippingMethodData? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SetOrderShippingMethodData> list({int count = 10}) {
    return List<SetOrderShippingMethodData>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SetOrderShippingMethodDataWireFixtures {
  SetOrderShippingMethodDataWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SetOrderShippingMethodDataMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('setOrderShippingMethod'));
    maps.add(
      Map<String, Object?>.of(base)..['setOrderShippingMethod'] = 'not-a-list',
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

/// Typed lenses over [SetOrderShippingMethodVariables] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SetOrderShippingMethodVariables.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SetOrderShippingMethodVariablesLenses {
  const SetOrderShippingMethodVariablesLenses();

  ZorphyLens<SetOrderShippingMethodVariables, List<String>>
  get shippingMethodId =>
      const ZorphyLens<SetOrderShippingMethodVariables, List<String>>(
        path: SetOrderShippingMethodVariables.shippingMethodIdPointer,
        get: _getShippingMethodId,
        set: _setShippingMethodId,
      );

  static List<String> _getShippingMethodId(
    SetOrderShippingMethodVariables root,
  ) => root.shippingMethodId;

  static SetOrderShippingMethodVariables _setShippingMethodId(
    SetOrderShippingMethodVariables root,
    List<String> value,
  ) => root.copyWith(shippingMethodId: value);
}

/// Typed lenses over [SetOrderShippingMethodData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SetOrderShippingMethodData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SetOrderShippingMethodDataLenses {
  const SetOrderShippingMethodDataLenses();

  ZorphyLens<SetOrderShippingMethodData, SetOrderShippingMethodResult>
  get setOrderShippingMethod =>
      const ZorphyLens<
        SetOrderShippingMethodData,
        SetOrderShippingMethodResult
      >(
        path: SetOrderShippingMethodData.setOrderShippingMethodPointer,
        get: _getSetOrderShippingMethod,
        set: _setSetOrderShippingMethod,
      );

  static SetOrderShippingMethodResult _getSetOrderShippingMethod(
    SetOrderShippingMethodData root,
  ) => root.setOrderShippingMethod;

  static SetOrderShippingMethodData _setSetOrderShippingMethod(
    SetOrderShippingMethodData root,
    SetOrderShippingMethodResult value,
  ) => root.copyWith(setOrderShippingMethod: value);
}

/// Typed field descriptors over [SetOrderShippingMethodVariables] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SetOrderShippingMethodVariablesFields.all`.
abstract final class SetOrderShippingMethodVariablesFields {
  static const ZorphyField<SetOrderShippingMethodVariables, List<String>>
  shippingMethodId = ZorphyField<SetOrderShippingMethodVariables, List<String>>(
    name: 'shippingMethodId',
    jsonKey: 'shippingMethodId',
    pointer: SetOrderShippingMethodVariables.shippingMethodIdPointer,
    get: _getShippingMethodId,
    set: _setShippingMethodId,
  );

  static final List<ZorphyField<SetOrderShippingMethodVariables, Object?>> all =
      List.unmodifiable([shippingMethodId.asObject]);

  static List<String> _getShippingMethodId(
    SetOrderShippingMethodVariables root,
  ) => root.shippingMethodId;

  static SetOrderShippingMethodVariables _setShippingMethodId(
    SetOrderShippingMethodVariables root,
    List<String> value,
  ) => root.copyWith(shippingMethodId: value);
}

/// Typed field descriptors over [SetOrderShippingMethodData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SetOrderShippingMethodDataFields.all`.
abstract final class SetOrderShippingMethodDataFields {
  static const ZorphyField<
    SetOrderShippingMethodData,
    SetOrderShippingMethodResult
  >
  setOrderShippingMethod =
      ZorphyField<SetOrderShippingMethodData, SetOrderShippingMethodResult>(
        name: 'setOrderShippingMethod',
        jsonKey: 'setOrderShippingMethod',
        pointer: SetOrderShippingMethodData.setOrderShippingMethodPointer,
        get: _getSetOrderShippingMethod,
        set: _setSetOrderShippingMethod,
      );

  static final List<ZorphyField<SetOrderShippingMethodData, Object?>> all =
      List.unmodifiable([setOrderShippingMethod.asObject]);

  static SetOrderShippingMethodResult _getSetOrderShippingMethod(
    SetOrderShippingMethodData root,
  ) => root.setOrderShippingMethod;

  static SetOrderShippingMethodData _setSetOrderShippingMethod(
    SetOrderShippingMethodData root,
    SetOrderShippingMethodResult value,
  ) => root.copyWith(setOrderShippingMethod: value);
}

/// The reflection-free value descriptor for [SetOrderShippingMethodVariables] (arrrrny/zorphy#1167).
final class _SetOrderShippingMethodVariablesDescriptor
    implements ZorphyValueDescriptor<SetOrderShippingMethodVariables> {
  const _SetOrderShippingMethodVariablesDescriptor._();

  static final List<
    ZorphyDescriptorField<SetOrderShippingMethodVariables, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<SetOrderShippingMethodVariables, Object?>(
      'shippingMethodId',
      (entity) => entity.shippingMethodId,
      (entity, value) =>
          entity.copyWith(shippingMethodId: value as List<String>),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SetOrderShippingMethodVariables.shippingMethodIdPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SetOrderShippingMethodVariables.shippingMethodIdPointer,
  ];

  String get typeName {
    return 'SetOrderShippingMethodVariables';
  }

  List<ZorphyDescriptorField<SetOrderShippingMethodVariables, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<SetOrderShippingMethodVariables, Object?>(
        'shippingMethodId',
        (entity) => entity.shippingMethodId,
        (entity, value) =>
            entity.copyWith(shippingMethodId: value as List<String>),
      ),
    ];
  }

  Map<String, Object?> toWire(SetOrderShippingMethodVariables entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SetOrderShippingMethodVariables> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SetOrderShippingMethodVariables.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<SetOrderShippingMethodVariables, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<SetOrderShippingMethodVariables, Object?>?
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

/// The reflection-free value descriptor for [SetOrderShippingMethodData] (arrrrny/zorphy#1167).
final class _SetOrderShippingMethodDataDescriptor
    implements ZorphyValueDescriptor<SetOrderShippingMethodData> {
  const _SetOrderShippingMethodDataDescriptor._();

  static final List<ZorphyDescriptorField<SetOrderShippingMethodData, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<SetOrderShippingMethodData, Object?>(
      'setOrderShippingMethod',
      (entity) => entity.setOrderShippingMethod,
      (entity, value) => entity.copyWith(
        setOrderShippingMethod: value as SetOrderShippingMethodResult,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SetOrderShippingMethodData.setOrderShippingMethodPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SetOrderShippingMethodData.setOrderShippingMethodPointer,
  ];

  String get typeName {
    return 'SetOrderShippingMethodData';
  }

  List<ZorphyDescriptorField<SetOrderShippingMethodData, Object?>> get fields {
    return [
      ZorphyDescriptorField<SetOrderShippingMethodData, Object?>(
        'setOrderShippingMethod',
        (entity) => entity.setOrderShippingMethod,
        (entity, value) => entity.copyWith(
          setOrderShippingMethod: value as SetOrderShippingMethodResult,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(SetOrderShippingMethodData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SetOrderShippingMethodData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SetOrderShippingMethodData.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<SetOrderShippingMethodData, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<SetOrderShippingMethodData, Object?>?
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
