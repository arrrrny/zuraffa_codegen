// dart format width=80
part of 'remove_order_line_operation.dart';

// ignore_for_file: type=lint
final class RemoveOrderLineVariables
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const RemoveOrderLineVariables.fromTrusted({required this.orderLineId});

  final String orderLineId;

  static const RemoveOrderLineVariablesLenses lenses =
      RemoveOrderLineVariablesLenses();

  static const ZorphyValueDescriptor<RemoveOrderLineVariables> descriptor =
      _RemoveOrderLineVariablesDescriptor._();

  static const String orderLineIdPointer = '/orderLineId';

  RemoveOrderLineVariablesCopyWith get copyWith =>
      _RemoveOrderLineVariablesCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RemoveOrderLineVariables &&
        this.orderLineId == other.orderLineId;
  }

  @override
  int get hashCode => Object.hashAll([orderLineId]);

  @override
  String toString() => 'RemoveOrderLineVariables(orderLineId: ${orderLineId})';

  static ZorphyBoundaryResult<RemoveOrderLineVariables> fromWire(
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
      return BoundaryErr<RemoveOrderLineVariables>(
        targetType: 'RemoveOrderLineVariables',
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
        if (!<String>{'orderLineId'}.contains(key)) {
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
    if (violations.isNotEmpty) {
      return BoundaryErr<RemoveOrderLineVariables>(
        targetType: 'RemoveOrderLineVariables',
        violations: violations,
      );
    }
    return BoundaryOk<RemoveOrderLineVariables>(
      RemoveOrderLineVariables.fromTrusted(orderLineId: _orderLineId!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding RemoveOrderLineVariables',
      );
    }
    final map = <String, Object?>{};
    map['orderLineId'] = this.orderLineId;
    return map;
  }

  static ZorphyBoundaryResult<RemoveOrderLineVariables> fromJson(
    Map<String, dynamic> json,
  ) {
    return RemoveOrderLineVariables.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RemoveOrderLineVariables].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<RemoveOrderLineVariables, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      orderLineIdPointer => ZorphyLens<RemoveOrderLineVariables, Object?>(
        path: orderLineIdPointer,
        get: (root) => root.orderLineId,
        set: (root, value) => root.copyWith(orderLineId: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class RemoveOrderLineVariablesCopyWith {
  RemoveOrderLineVariables call({String? orderLineId});
}

final class _RemoveOrderLineVariablesCopyWith
    implements RemoveOrderLineVariablesCopyWith {
  const _RemoveOrderLineVariablesCopyWith(this._value);

  final RemoveOrderLineVariables _value;

  @override
  RemoveOrderLineVariables call({Object? orderLineId}) {
    _value;
    return RemoveOrderLineVariables.fromTrusted(
      orderLineId: orderLineId == null
          ? _value.orderLineId
          : orderLineId as String,
    );
  }
}

class RemoveOrderLineVariablesMockData {
  RemoveOrderLineVariablesMockData._();

  static RemoveOrderLineVariables single({int seed = 0, int depth = 0}) {
    return RemoveOrderLineVariables.fromTrusted(
      orderLineId: 'orderlineid-${seed}',
    );
  }

  static RemoveOrderLineVariables? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RemoveOrderLineVariables> list({int count = 10}) {
    return List<RemoveOrderLineVariables>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class RemoveOrderLineVariablesWireFixtures {
  RemoveOrderLineVariablesWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return RemoveOrderLineVariablesMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('orderLineId'));
    maps.add(Map<String, Object?>.of(base)..['orderLineId'] = 12345);
    return maps;
  }
}

final class RemoveOrderLineData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const RemoveOrderLineData.fromTrusted({required this.removeOrderLine});

  final RemoveOrderItemsResult removeOrderLine;

  static const RemoveOrderLineDataLenses lenses = RemoveOrderLineDataLenses();

  static const ZorphyValueDescriptor<RemoveOrderLineData> descriptor =
      _RemoveOrderLineDataDescriptor._();

  static const String removeOrderLinePointer = '/removeOrderLine';

  RemoveOrderLineDataCopyWith get copyWith =>
      _RemoveOrderLineDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RemoveOrderLineData &&
        this.removeOrderLine == other.removeOrderLine;
  }

  @override
  int get hashCode => Object.hashAll([removeOrderLine]);

  @override
  String toString() =>
      'RemoveOrderLineData(removeOrderLine: ${removeOrderLine})';

  static ZorphyBoundaryResult<RemoveOrderLineData> fromWire(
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
      return BoundaryErr<RemoveOrderLineData>(
        targetType: 'RemoveOrderLineData',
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
        if (!<String>{'removeOrderLine'}.contains(key)) {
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
    final Object? raw_removeOrderLine = rawMap['removeOrderLine'];
    RemoveOrderItemsResult? _removeOrderLine;
    final map_removeOrderLine = _boundaryObject(
      raw_removeOrderLine,
      removeOrderLinePointer,
      violations,
    );
    if (map_removeOrderLine != null) {
      RemoveOrderItemsResultGraphqlWire.fromWire(
        map_removeOrderLine,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _removeOrderLine = _boundaryAs<RemoveOrderItemsResult>(
            value,
            removeOrderLinePointer,
            violations,
          );
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, removeOrderLinePointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<RemoveOrderLineData>(
        targetType: 'RemoveOrderLineData',
        violations: violations,
      );
    }
    return BoundaryOk<RemoveOrderLineData>(
      RemoveOrderLineData.fromTrusted(removeOrderLine: _removeOrderLine!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding RemoveOrderLineData',
      );
    }
    final map = <String, Object?>{};
    map['removeOrderLine'] = this.removeOrderLine.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<RemoveOrderLineData> fromJson(
    Map<String, dynamic> json,
  ) {
    return RemoveOrderLineData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RemoveOrderLineData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<RemoveOrderLineData, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      removeOrderLinePointer => ZorphyLens<RemoveOrderLineData, Object?>(
        path: removeOrderLinePointer,
        get: (root) => root.removeOrderLine,
        set: (root, value) =>
            root.copyWith(removeOrderLine: value as RemoveOrderItemsResult),
      ),
      _ => null,
    };
  }
}

abstract interface class RemoveOrderLineDataCopyWith {
  RemoveOrderLineData call({RemoveOrderItemsResult? removeOrderLine});
}

final class _RemoveOrderLineDataCopyWith
    implements RemoveOrderLineDataCopyWith {
  const _RemoveOrderLineDataCopyWith(this._value);

  final RemoveOrderLineData _value;

  @override
  RemoveOrderLineData call({Object? removeOrderLine}) {
    _value;
    return RemoveOrderLineData.fromTrusted(
      removeOrderLine: removeOrderLine == null
          ? _value.removeOrderLine
          : removeOrderLine as RemoveOrderItemsResult,
    );
  }
}

class RemoveOrderLineDataMockData {
  RemoveOrderLineDataMockData._();

  static RemoveOrderLineData single({int seed = 0, int depth = 0}) {
    throw UnsupportedError(
      'RemoveOrderLineDataMockData has no seedable value: removeOrderLine is RemoveOrderItemsResult, which this emitter cannot seed',
    );
  }

  static RemoveOrderLineData? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RemoveOrderLineData> list({int count = 10}) {
    return List<RemoveOrderLineData>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class RemoveOrderLineDataWireFixtures {
  RemoveOrderLineDataWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return RemoveOrderLineDataMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('removeOrderLine'));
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

/// Typed lenses over [RemoveOrderLineVariables] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `RemoveOrderLineVariables.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RemoveOrderLineVariablesLenses {
  const RemoveOrderLineVariablesLenses();

  ZorphyLens<RemoveOrderLineVariables, String> get orderLineId =>
      const ZorphyLens<RemoveOrderLineVariables, String>(
        path: RemoveOrderLineVariables.orderLineIdPointer,
        get: _getOrderLineId,
        set: _setOrderLineId,
      );

  static String _getOrderLineId(RemoveOrderLineVariables root) =>
      root.orderLineId;

  static RemoveOrderLineVariables _setOrderLineId(
    RemoveOrderLineVariables root,
    String value,
  ) => root.copyWith(orderLineId: value);
}

/// Typed lenses over [RemoveOrderLineData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `RemoveOrderLineData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RemoveOrderLineDataLenses {
  const RemoveOrderLineDataLenses();

  ZorphyLens<RemoveOrderLineData, RemoveOrderItemsResult> get removeOrderLine =>
      const ZorphyLens<RemoveOrderLineData, RemoveOrderItemsResult>(
        path: RemoveOrderLineData.removeOrderLinePointer,
        get: _getRemoveOrderLine,
        set: _setRemoveOrderLine,
      );

  static RemoveOrderItemsResult _getRemoveOrderLine(RemoveOrderLineData root) =>
      root.removeOrderLine;

  static RemoveOrderLineData _setRemoveOrderLine(
    RemoveOrderLineData root,
    RemoveOrderItemsResult value,
  ) => root.copyWith(removeOrderLine: value);
}

/// Typed field descriptors over [RemoveOrderLineVariables] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RemoveOrderLineVariablesFields.all`.
abstract final class RemoveOrderLineVariablesFields {
  static const ZorphyField<RemoveOrderLineVariables, String> orderLineId =
      ZorphyField<RemoveOrderLineVariables, String>(
        name: 'orderLineId',
        jsonKey: 'orderLineId',
        pointer: RemoveOrderLineVariables.orderLineIdPointer,
        get: _getOrderLineId,
        set: _setOrderLineId,
      );

  static final List<ZorphyField<RemoveOrderLineVariables, Object?>> all =
      List.unmodifiable([orderLineId.asObject]);

  static String _getOrderLineId(RemoveOrderLineVariables root) =>
      root.orderLineId;

  static RemoveOrderLineVariables _setOrderLineId(
    RemoveOrderLineVariables root,
    String value,
  ) => root.copyWith(orderLineId: value);
}

/// Typed field descriptors over [RemoveOrderLineData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RemoveOrderLineDataFields.all`.
abstract final class RemoveOrderLineDataFields {
  static const ZorphyField<RemoveOrderLineData, RemoveOrderItemsResult>
  removeOrderLine = ZorphyField<RemoveOrderLineData, RemoveOrderItemsResult>(
    name: 'removeOrderLine',
    jsonKey: 'removeOrderLine',
    pointer: RemoveOrderLineData.removeOrderLinePointer,
    get: _getRemoveOrderLine,
    set: _setRemoveOrderLine,
  );

  static final List<ZorphyField<RemoveOrderLineData, Object?>> all =
      List.unmodifiable([removeOrderLine.asObject]);

  static RemoveOrderItemsResult _getRemoveOrderLine(RemoveOrderLineData root) =>
      root.removeOrderLine;

  static RemoveOrderLineData _setRemoveOrderLine(
    RemoveOrderLineData root,
    RemoveOrderItemsResult value,
  ) => root.copyWith(removeOrderLine: value);
}

/// The reflection-free value descriptor for [RemoveOrderLineVariables] (arrrrny/zorphy#1167).
final class _RemoveOrderLineVariablesDescriptor
    implements ZorphyValueDescriptor<RemoveOrderLineVariables> {
  const _RemoveOrderLineVariablesDescriptor._();

  static final List<ZorphyDescriptorField<RemoveOrderLineVariables, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<RemoveOrderLineVariables, Object?>(
      'orderLineId',
      (entity) => entity.orderLineId,
      (entity, value) => entity.copyWith(orderLineId: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    RemoveOrderLineVariables.orderLineIdPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    RemoveOrderLineVariables.orderLineIdPointer,
  ];

  String get typeName {
    return 'RemoveOrderLineVariables';
  }

  List<ZorphyDescriptorField<RemoveOrderLineVariables, Object?>> get fields {
    return [
      ZorphyDescriptorField<RemoveOrderLineVariables, Object?>(
        'orderLineId',
        (entity) => entity.orderLineId,
        (entity, value) => entity.copyWith(orderLineId: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(RemoveOrderLineVariables entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<RemoveOrderLineVariables> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return RemoveOrderLineVariables.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<RemoveOrderLineVariables, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<RemoveOrderLineVariables, Object?>?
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

/// The reflection-free value descriptor for [RemoveOrderLineData] (arrrrny/zorphy#1167).
final class _RemoveOrderLineDataDescriptor
    implements ZorphyValueDescriptor<RemoveOrderLineData> {
  const _RemoveOrderLineDataDescriptor._();

  static final List<ZorphyDescriptorField<RemoveOrderLineData, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<RemoveOrderLineData, Object?>(
      'removeOrderLine',
      (entity) => entity.removeOrderLine,
      (entity, value) =>
          entity.copyWith(removeOrderLine: value as RemoveOrderItemsResult),
    )),
  ];

  static final List<String> _descriptorPointers = [
    RemoveOrderLineData.removeOrderLinePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    RemoveOrderLineData.removeOrderLinePointer,
  ];

  String get typeName {
    return 'RemoveOrderLineData';
  }

  List<ZorphyDescriptorField<RemoveOrderLineData, Object?>> get fields {
    return [
      ZorphyDescriptorField<RemoveOrderLineData, Object?>(
        'removeOrderLine',
        (entity) => entity.removeOrderLine,
        (entity, value) =>
            entity.copyWith(removeOrderLine: value as RemoveOrderItemsResult),
      ),
    ];
  }

  Map<String, Object?> toWire(RemoveOrderLineData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<RemoveOrderLineData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return RemoveOrderLineData.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<RemoveOrderLineData, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<RemoveOrderLineData, Object?>?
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
