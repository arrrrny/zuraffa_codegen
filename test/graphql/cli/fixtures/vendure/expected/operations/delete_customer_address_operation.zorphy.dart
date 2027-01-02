// dart format width=80
part of 'delete_customer_address_operation.dart';

// ignore_for_file: type=lint
final class DeleteCustomerAddressVariables
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const DeleteCustomerAddressVariables.fromTrusted({required this.id});

  final String id;

  static const DeleteCustomerAddressVariablesLenses lenses =
      DeleteCustomerAddressVariablesLenses();

  static const ZorphyValueDescriptor<DeleteCustomerAddressVariables>
  descriptor = _DeleteCustomerAddressVariablesDescriptor._();

  static const String idPointer = '/id';

  DeleteCustomerAddressVariablesCopyWith get copyWith =>
      _DeleteCustomerAddressVariablesCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DeleteCustomerAddressVariables && this.id == other.id;
  }

  @override
  int get hashCode => Object.hashAll([id]);

  @override
  String toString() => 'DeleteCustomerAddressVariables(id: ${id})';

  static ZorphyBoundaryResult<DeleteCustomerAddressVariables> fromWire(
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
      return BoundaryErr<DeleteCustomerAddressVariables>(
        targetType: 'DeleteCustomerAddressVariables',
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
        if (!<String>{'id'}.contains(key)) {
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    if (violations.isNotEmpty) {
      return BoundaryErr<DeleteCustomerAddressVariables>(
        targetType: 'DeleteCustomerAddressVariables',
        violations: violations,
      );
    }
    return BoundaryOk<DeleteCustomerAddressVariables>(
      DeleteCustomerAddressVariables.fromTrusted(id: _id!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding DeleteCustomerAddressVariables',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    return map;
  }

  static ZorphyBoundaryResult<DeleteCustomerAddressVariables> fromJson(
    Map<String, dynamic> json,
  ) {
    return DeleteCustomerAddressVariables.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [DeleteCustomerAddressVariables].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<DeleteCustomerAddressVariables, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      idPointer => ZorphyLens<DeleteCustomerAddressVariables, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class DeleteCustomerAddressVariablesCopyWith {
  DeleteCustomerAddressVariables call({String? id});
}

final class _DeleteCustomerAddressVariablesCopyWith
    implements DeleteCustomerAddressVariablesCopyWith {
  const _DeleteCustomerAddressVariablesCopyWith(this._value);

  final DeleteCustomerAddressVariables _value;

  @override
  DeleteCustomerAddressVariables call({Object? id}) {
    _value;
    return DeleteCustomerAddressVariables.fromTrusted(
      id: id == null ? _value.id : id as String,
    );
  }
}

class DeleteCustomerAddressVariablesMockData {
  DeleteCustomerAddressVariablesMockData._();

  static DeleteCustomerAddressVariables single({int seed = 0, int depth = 0}) {
    return DeleteCustomerAddressVariables.fromTrusted(id: 'id-${seed}');
  }

  static DeleteCustomerAddressVariables? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<DeleteCustomerAddressVariables> list({int count = 10}) {
    return List<DeleteCustomerAddressVariables>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class DeleteCustomerAddressVariablesWireFixtures {
  DeleteCustomerAddressVariablesWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return DeleteCustomerAddressVariablesMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    return maps;
  }
}

final class DeleteCustomerAddressData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const DeleteCustomerAddressData.fromTrusted({
    required this.deleteCustomerAddress,
  });

  final DeleteCustomerAddressDataDeleteCustomerAddress deleteCustomerAddress;

  static const DeleteCustomerAddressDataLenses lenses =
      DeleteCustomerAddressDataLenses();

  static const ZorphyValueDescriptor<DeleteCustomerAddressData> descriptor =
      _DeleteCustomerAddressDataDescriptor._();

  static const String deleteCustomerAddressPointer = '/deleteCustomerAddress';

  DeleteCustomerAddressDataCopyWith get copyWith =>
      _DeleteCustomerAddressDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DeleteCustomerAddressData &&
        this.deleteCustomerAddress == other.deleteCustomerAddress;
  }

  @override
  int get hashCode => Object.hashAll([deleteCustomerAddress]);

  @override
  String toString() =>
      'DeleteCustomerAddressData(deleteCustomerAddress: ${deleteCustomerAddress})';

  static ZorphyBoundaryResult<DeleteCustomerAddressData> fromWire(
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
      return BoundaryErr<DeleteCustomerAddressData>(
        targetType: 'DeleteCustomerAddressData',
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
        if (!<String>{'deleteCustomerAddress'}.contains(key)) {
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
    final Object? raw_deleteCustomerAddress = rawMap['deleteCustomerAddress'];
    DeleteCustomerAddressDataDeleteCustomerAddress? _deleteCustomerAddress;
    final map_deleteCustomerAddress = _boundaryObject(
      raw_deleteCustomerAddress,
      deleteCustomerAddressPointer,
      violations,
    );
    if (map_deleteCustomerAddress != null) {
      DeleteCustomerAddressDataDeleteCustomerAddress.fromWire(
        map_deleteCustomerAddress,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _deleteCustomerAddress = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, deleteCustomerAddressPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<DeleteCustomerAddressData>(
        targetType: 'DeleteCustomerAddressData',
        violations: violations,
      );
    }
    return BoundaryOk<DeleteCustomerAddressData>(
      DeleteCustomerAddressData.fromTrusted(
        deleteCustomerAddress: _deleteCustomerAddress!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding DeleteCustomerAddressData',
      );
    }
    final map = <String, Object?>{};
    map['deleteCustomerAddress'] = this.deleteCustomerAddress.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<DeleteCustomerAddressData> fromJson(
    Map<String, dynamic> json,
  ) {
    return DeleteCustomerAddressData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [DeleteCustomerAddressData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<DeleteCustomerAddressData, Object?>? resolvePath(
    String pointer,
  ) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/deleteCustomerAddress/')) {
        final nested =
            DeleteCustomerAddressDataDeleteCustomerAddress.resolvePath(
              remainder,
            );
        if (nested == null) return null;
        return ZorphyLens<
              DeleteCustomerAddressData,
              DeleteCustomerAddressDataDeleteCustomerAddress
            >(
              path: deleteCustomerAddressPointer,
              get: (root) => root.deleteCustomerAddress,
              set: (root, value) => root.copyWith(deleteCustomerAddress: value),
            )
            .then(nested);
      }
    }
    return switch (pointer) {
      deleteCustomerAddressPointer =>
        ZorphyLens<DeleteCustomerAddressData, Object?>(
          path: deleteCustomerAddressPointer,
          get: (root) => root.deleteCustomerAddress,
          set: (root, value) => root.copyWith(
            deleteCustomerAddress:
                value as DeleteCustomerAddressDataDeleteCustomerAddress,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class DeleteCustomerAddressDataCopyWith {
  DeleteCustomerAddressData call({
    DeleteCustomerAddressDataDeleteCustomerAddress? deleteCustomerAddress,
  });
}

final class _DeleteCustomerAddressDataCopyWith
    implements DeleteCustomerAddressDataCopyWith {
  const _DeleteCustomerAddressDataCopyWith(this._value);

  final DeleteCustomerAddressData _value;

  @override
  DeleteCustomerAddressData call({Object? deleteCustomerAddress}) {
    _value;
    return DeleteCustomerAddressData.fromTrusted(
      deleteCustomerAddress: deleteCustomerAddress == null
          ? _value.deleteCustomerAddress
          : deleteCustomerAddress
                as DeleteCustomerAddressDataDeleteCustomerAddress,
    );
  }
}

class DeleteCustomerAddressDataMockData {
  DeleteCustomerAddressDataMockData._();

  static DeleteCustomerAddressData single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'DeleteCustomerAddressDataMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return DeleteCustomerAddressData.fromTrusted(
      deleteCustomerAddress:
          DeleteCustomerAddressDataDeleteCustomerAddressMockData.single(
            seed: seed,
            depth: depth + 1,
          ),
    );
  }

  static DeleteCustomerAddressData? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<DeleteCustomerAddressData> list({int count = 10}) {
    return List<DeleteCustomerAddressData>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class DeleteCustomerAddressDataWireFixtures {
  DeleteCustomerAddressDataWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return DeleteCustomerAddressDataMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('deleteCustomerAddress'));
    return maps;
  }
}

final class DeleteCustomerAddressDataDeleteCustomerAddress
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const DeleteCustomerAddressDataDeleteCustomerAddress.fromTrusted({
    required this.success,
  });

  final bool success;

  static const DeleteCustomerAddressDataDeleteCustomerAddressLenses lenses =
      DeleteCustomerAddressDataDeleteCustomerAddressLenses();

  static const ZorphyValueDescriptor<
    DeleteCustomerAddressDataDeleteCustomerAddress
  >
  descriptor = _DeleteCustomerAddressDataDeleteCustomerAddressDescriptor._();

  static const String successPointer = '/success';

  DeleteCustomerAddressDataDeleteCustomerAddressCopyWith get copyWith =>
      _DeleteCustomerAddressDataDeleteCustomerAddressCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DeleteCustomerAddressDataDeleteCustomerAddress &&
        this.success == other.success;
  }

  @override
  int get hashCode => Object.hashAll([success]);

  @override
  String toString() =>
      'DeleteCustomerAddressDataDeleteCustomerAddress(success: ${success})';

  static ZorphyBoundaryResult<DeleteCustomerAddressDataDeleteCustomerAddress>
  fromWire(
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
      return BoundaryErr<DeleteCustomerAddressDataDeleteCustomerAddress>(
        targetType: 'DeleteCustomerAddressDataDeleteCustomerAddress',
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
        if (!<String>{'success'}.contains(key)) {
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
    final Object? raw_success = rawMap['success'];
    final bool? _success = _boundaryAs<bool>(
      raw_success,
      successPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<DeleteCustomerAddressDataDeleteCustomerAddress>(
        targetType: 'DeleteCustomerAddressDataDeleteCustomerAddress',
        violations: violations,
      );
    }
    return BoundaryOk<DeleteCustomerAddressDataDeleteCustomerAddress>(
      DeleteCustomerAddressDataDeleteCustomerAddress.fromTrusted(
        success: _success!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding DeleteCustomerAddressDataDeleteCustomerAddress',
      );
    }
    final map = <String, Object?>{};
    map['success'] = this.success;
    return map;
  }

  static ZorphyBoundaryResult<DeleteCustomerAddressDataDeleteCustomerAddress>
  fromJson(Map<String, dynamic> json) {
    return DeleteCustomerAddressDataDeleteCustomerAddress.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [DeleteCustomerAddressDataDeleteCustomerAddress].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<DeleteCustomerAddressDataDeleteCustomerAddress, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      successPointer =>
        ZorphyLens<DeleteCustomerAddressDataDeleteCustomerAddress, Object?>(
          path: successPointer,
          get: (root) => root.success,
          set: (root, value) => root.copyWith(success: value as bool),
        ),
      _ => null,
    };
  }
}

abstract interface class DeleteCustomerAddressDataDeleteCustomerAddressCopyWith {
  DeleteCustomerAddressDataDeleteCustomerAddress call({bool? success});
}

final class _DeleteCustomerAddressDataDeleteCustomerAddressCopyWith
    implements DeleteCustomerAddressDataDeleteCustomerAddressCopyWith {
  const _DeleteCustomerAddressDataDeleteCustomerAddressCopyWith(this._value);

  final DeleteCustomerAddressDataDeleteCustomerAddress _value;

  @override
  DeleteCustomerAddressDataDeleteCustomerAddress call({Object? success}) {
    _value;
    return DeleteCustomerAddressDataDeleteCustomerAddress.fromTrusted(
      success: success == null ? _value.success : success as bool,
    );
  }
}

class DeleteCustomerAddressDataDeleteCustomerAddressMockData {
  DeleteCustomerAddressDataDeleteCustomerAddressMockData._();

  static DeleteCustomerAddressDataDeleteCustomerAddress single({
    int seed = 0,
    int depth = 0,
  }) {
    return DeleteCustomerAddressDataDeleteCustomerAddress.fromTrusted(
      success: (seed + 611) % 2 == 0,
    );
  }

  static DeleteCustomerAddressDataDeleteCustomerAddress? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<DeleteCustomerAddressDataDeleteCustomerAddress> list({
    int count = 10,
  }) {
    return List<DeleteCustomerAddressDataDeleteCustomerAddress>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class DeleteCustomerAddressDataDeleteCustomerAddressWireFixtures {
  DeleteCustomerAddressDataDeleteCustomerAddressWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return DeleteCustomerAddressDataDeleteCustomerAddressMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('success'));
    maps.add(Map<String, Object?>.of(base)..['success'] = 'not-a-bool');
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

/// Typed lenses over [DeleteCustomerAddressVariables] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `DeleteCustomerAddressVariables.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class DeleteCustomerAddressVariablesLenses {
  const DeleteCustomerAddressVariablesLenses();

  ZorphyLens<DeleteCustomerAddressVariables, String> get id =>
      const ZorphyLens<DeleteCustomerAddressVariables, String>(
        path: DeleteCustomerAddressVariables.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(DeleteCustomerAddressVariables root) => root.id;

  static DeleteCustomerAddressVariables _setId(
    DeleteCustomerAddressVariables root,
    String value,
  ) => root.copyWith(id: value);
}

/// Typed lenses over [DeleteCustomerAddressData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `DeleteCustomerAddressData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class DeleteCustomerAddressDataLenses {
  const DeleteCustomerAddressDataLenses();

  ZorphyLens<
    DeleteCustomerAddressData,
    DeleteCustomerAddressDataDeleteCustomerAddress
  >
  get deleteCustomerAddress =>
      const ZorphyLens<
        DeleteCustomerAddressData,
        DeleteCustomerAddressDataDeleteCustomerAddress
      >(
        path: DeleteCustomerAddressData.deleteCustomerAddressPointer,
        get: _getDeleteCustomerAddress,
        set: _setDeleteCustomerAddress,
      );

  static DeleteCustomerAddressDataDeleteCustomerAddress
  _getDeleteCustomerAddress(DeleteCustomerAddressData root) =>
      root.deleteCustomerAddress;

  static DeleteCustomerAddressData _setDeleteCustomerAddress(
    DeleteCustomerAddressData root,
    DeleteCustomerAddressDataDeleteCustomerAddress value,
  ) => root.copyWith(deleteCustomerAddress: value);
}

/// Typed lenses over [DeleteCustomerAddressDataDeleteCustomerAddress] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `DeleteCustomerAddressDataDeleteCustomerAddress.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class DeleteCustomerAddressDataDeleteCustomerAddressLenses {
  const DeleteCustomerAddressDataDeleteCustomerAddressLenses();

  ZorphyLens<DeleteCustomerAddressDataDeleteCustomerAddress, bool>
  get success =>
      const ZorphyLens<DeleteCustomerAddressDataDeleteCustomerAddress, bool>(
        path: DeleteCustomerAddressDataDeleteCustomerAddress.successPointer,
        get: _getSuccess,
        set: _setSuccess,
      );

  static bool _getSuccess(
    DeleteCustomerAddressDataDeleteCustomerAddress root,
  ) => root.success;

  static DeleteCustomerAddressDataDeleteCustomerAddress _setSuccess(
    DeleteCustomerAddressDataDeleteCustomerAddress root,
    bool value,
  ) => root.copyWith(success: value);
}

/// Typed field descriptors over [DeleteCustomerAddressVariables] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `DeleteCustomerAddressVariablesFields.all`.
abstract final class DeleteCustomerAddressVariablesFields {
  static const ZorphyField<DeleteCustomerAddressVariables, String> id =
      ZorphyField<DeleteCustomerAddressVariables, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: DeleteCustomerAddressVariables.idPointer,
        get: _getId,
        set: _setId,
      );

  static final List<ZorphyField<DeleteCustomerAddressVariables, Object?>> all =
      List.unmodifiable([id.asObject]);

  static String _getId(DeleteCustomerAddressVariables root) => root.id;

  static DeleteCustomerAddressVariables _setId(
    DeleteCustomerAddressVariables root,
    String value,
  ) => root.copyWith(id: value);
}

/// Typed field descriptors over [DeleteCustomerAddressData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `DeleteCustomerAddressDataFields.all`.
abstract final class DeleteCustomerAddressDataFields {
  static const ZorphyField<
    DeleteCustomerAddressData,
    DeleteCustomerAddressDataDeleteCustomerAddress
  >
  deleteCustomerAddress =
      ZorphyField<
        DeleteCustomerAddressData,
        DeleteCustomerAddressDataDeleteCustomerAddress
      >(
        name: 'deleteCustomerAddress',
        jsonKey: 'deleteCustomerAddress',
        pointer: DeleteCustomerAddressData.deleteCustomerAddressPointer,
        get: _getDeleteCustomerAddress,
        set: _setDeleteCustomerAddress,
      );

  static final List<ZorphyField<DeleteCustomerAddressData, Object?>> all =
      List.unmodifiable([deleteCustomerAddress.asObject]);

  static DeleteCustomerAddressDataDeleteCustomerAddress
  _getDeleteCustomerAddress(DeleteCustomerAddressData root) =>
      root.deleteCustomerAddress;

  static DeleteCustomerAddressData _setDeleteCustomerAddress(
    DeleteCustomerAddressData root,
    DeleteCustomerAddressDataDeleteCustomerAddress value,
  ) => root.copyWith(deleteCustomerAddress: value);
}

/// Typed field descriptors over [DeleteCustomerAddressDataDeleteCustomerAddress] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `DeleteCustomerAddressDataDeleteCustomerAddressFields.all`.
abstract final class DeleteCustomerAddressDataDeleteCustomerAddressFields {
  static const ZorphyField<DeleteCustomerAddressDataDeleteCustomerAddress, bool>
  success = ZorphyField<DeleteCustomerAddressDataDeleteCustomerAddress, bool>(
    name: 'success',
    jsonKey: 'success',
    pointer: DeleteCustomerAddressDataDeleteCustomerAddress.successPointer,
    get: _getSuccess,
    set: _setSuccess,
  );

  static final List<
    ZorphyField<DeleteCustomerAddressDataDeleteCustomerAddress, Object?>
  >
  all = List.unmodifiable([success.asObject]);

  static bool _getSuccess(
    DeleteCustomerAddressDataDeleteCustomerAddress root,
  ) => root.success;

  static DeleteCustomerAddressDataDeleteCustomerAddress _setSuccess(
    DeleteCustomerAddressDataDeleteCustomerAddress root,
    bool value,
  ) => root.copyWith(success: value);
}

/// The reflection-free value descriptor for [DeleteCustomerAddressVariables] (arrrrny/zorphy#1167).
final class _DeleteCustomerAddressVariablesDescriptor
    implements ZorphyValueDescriptor<DeleteCustomerAddressVariables> {
  const _DeleteCustomerAddressVariablesDescriptor._();

  static final List<
    ZorphyDescriptorField<DeleteCustomerAddressVariables, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<DeleteCustomerAddressVariables, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    DeleteCustomerAddressVariables.idPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    DeleteCustomerAddressVariables.idPointer,
  ];

  String get typeName {
    return 'DeleteCustomerAddressVariables';
  }

  List<ZorphyDescriptorField<DeleteCustomerAddressVariables, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<DeleteCustomerAddressVariables, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(DeleteCustomerAddressVariables entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<DeleteCustomerAddressVariables> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return DeleteCustomerAddressVariables.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<DeleteCustomerAddressVariables, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<DeleteCustomerAddressVariables, Object?>?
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

/// The reflection-free value descriptor for [DeleteCustomerAddressData] (arrrrny/zorphy#1167).
final class _DeleteCustomerAddressDataDescriptor
    implements ZorphyValueDescriptor<DeleteCustomerAddressData> {
  const _DeleteCustomerAddressDataDescriptor._();

  static final List<ZorphyDescriptorField<DeleteCustomerAddressData, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<DeleteCustomerAddressData, Object?>(
      'success',
      (entity) => entity.deleteCustomerAddress.success,
      (entity, value) => entity.copyWith(
        deleteCustomerAddress: entity.deleteCustomerAddress.copyWith(
          success: value as bool,
        ),
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    '/deleteCustomerAddress/success',
  ];

  static final List<String> _descriptorWirePointers = [
    '/deleteCustomerAddress/success',
  ];

  String get typeName {
    return 'DeleteCustomerAddressData';
  }

  List<ZorphyDescriptorField<DeleteCustomerAddressData, Object?>> get fields {
    return [
      ZorphyDescriptorField<DeleteCustomerAddressData, Object?>(
        'deleteCustomerAddress',
        (entity) => entity.deleteCustomerAddress,
        (entity, value) => entity.copyWith(
          deleteCustomerAddress:
              value as DeleteCustomerAddressDataDeleteCustomerAddress,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(DeleteCustomerAddressData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<DeleteCustomerAddressData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return DeleteCustomerAddressData.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<DeleteCustomerAddressData, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<DeleteCustomerAddressData, Object?>?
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

/// The reflection-free value descriptor for [DeleteCustomerAddressDataDeleteCustomerAddress] (arrrrny/zorphy#1167).
final class _DeleteCustomerAddressDataDeleteCustomerAddressDescriptor
    implements
        ZorphyValueDescriptor<DeleteCustomerAddressDataDeleteCustomerAddress> {
  const _DeleteCustomerAddressDataDeleteCustomerAddressDescriptor._();

  static final List<
    ZorphyDescriptorField<
      DeleteCustomerAddressDataDeleteCustomerAddress,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      DeleteCustomerAddressDataDeleteCustomerAddress,
      Object?
    >(
      'success',
      (entity) => entity.success,
      (entity, value) => entity.copyWith(success: value as bool),
    )),
  ];

  static final List<String> _descriptorPointers = [
    DeleteCustomerAddressDataDeleteCustomerAddress.successPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    DeleteCustomerAddressDataDeleteCustomerAddress.successPointer,
  ];

  String get typeName {
    return 'DeleteCustomerAddressDataDeleteCustomerAddress';
  }

  List<
    ZorphyDescriptorField<
      DeleteCustomerAddressDataDeleteCustomerAddress,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        DeleteCustomerAddressDataDeleteCustomerAddress,
        Object?
      >(
        'success',
        (entity) => entity.success,
        (entity, value) => entity.copyWith(success: value as bool),
      ),
    ];
  }

  Map<String, Object?> toWire(
    DeleteCustomerAddressDataDeleteCustomerAddress entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<DeleteCustomerAddressDataDeleteCustomerAddress> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return DeleteCustomerAddressDataDeleteCustomerAddress.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    DeleteCustomerAddressDataDeleteCustomerAddress,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    DeleteCustomerAddressDataDeleteCustomerAddress,
    Object?
  >?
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
