// dart format width=80
part of 'update_customer_email_address_operation.dart';

// ignore_for_file: type=lint
final class UpdateCustomerEmailAddressVariables
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UpdateCustomerEmailAddressVariables.fromTrusted({required this.token});

  final String token;

  static const UpdateCustomerEmailAddressVariablesLenses lenses =
      UpdateCustomerEmailAddressVariablesLenses();

  static const ZorphyValueDescriptor<UpdateCustomerEmailAddressVariables>
  descriptor = _UpdateCustomerEmailAddressVariablesDescriptor._();

  static const String tokenPointer = '/token';

  UpdateCustomerEmailAddressVariablesCopyWith get copyWith =>
      _UpdateCustomerEmailAddressVariablesCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateCustomerEmailAddressVariables &&
        this.token == other.token;
  }

  @override
  int get hashCode => Object.hashAll([token]);

  @override
  String toString() => 'UpdateCustomerEmailAddressVariables(token: ${token})';

  static ZorphyBoundaryResult<UpdateCustomerEmailAddressVariables> fromWire(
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
      return BoundaryErr<UpdateCustomerEmailAddressVariables>(
        targetType: 'UpdateCustomerEmailAddressVariables',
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
        if (!<String>{'token'}.contains(key)) {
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
    final Object? raw_token = rawMap['token'];
    final String? _token = _boundaryAs<String>(
      raw_token,
      tokenPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<UpdateCustomerEmailAddressVariables>(
        targetType: 'UpdateCustomerEmailAddressVariables',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateCustomerEmailAddressVariables>(
      UpdateCustomerEmailAddressVariables.fromTrusted(token: _token!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateCustomerEmailAddressVariables',
      );
    }
    final map = <String, Object?>{};
    map['token'] = this.token;
    return map;
  }

  static ZorphyBoundaryResult<UpdateCustomerEmailAddressVariables> fromJson(
    Map<String, dynamic> json,
  ) {
    return UpdateCustomerEmailAddressVariables.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateCustomerEmailAddressVariables].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UpdateCustomerEmailAddressVariables, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      tokenPointer => ZorphyLens<UpdateCustomerEmailAddressVariables, Object?>(
        path: tokenPointer,
        get: (root) => root.token,
        set: (root, value) => root.copyWith(token: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class UpdateCustomerEmailAddressVariablesCopyWith {
  UpdateCustomerEmailAddressVariables call({String? token});
}

final class _UpdateCustomerEmailAddressVariablesCopyWith
    implements UpdateCustomerEmailAddressVariablesCopyWith {
  const _UpdateCustomerEmailAddressVariablesCopyWith(this._value);

  final UpdateCustomerEmailAddressVariables _value;

  @override
  UpdateCustomerEmailAddressVariables call({Object? token}) {
    _value;
    return UpdateCustomerEmailAddressVariables.fromTrusted(
      token: token == null ? _value.token : token as String,
    );
  }
}

class UpdateCustomerEmailAddressVariablesMockData {
  UpdateCustomerEmailAddressVariablesMockData._();

  static UpdateCustomerEmailAddressVariables single({
    int seed = 0,
    int depth = 0,
  }) {
    return UpdateCustomerEmailAddressVariables.fromTrusted(
      token: 'token-${seed}',
    );
  }

  static UpdateCustomerEmailAddressVariables? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateCustomerEmailAddressVariables> list({int count = 10}) {
    return List<UpdateCustomerEmailAddressVariables>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UpdateCustomerEmailAddressVariablesWireFixtures {
  UpdateCustomerEmailAddressVariablesWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateCustomerEmailAddressVariablesMockData.single(seed: seed)
        .toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('token'));
    maps.add(Map<String, Object?>.of(base)..['token'] = 12345);
    return maps;
  }
}

final class UpdateCustomerEmailAddressData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UpdateCustomerEmailAddressData.fromTrusted({
    required this.updateCustomerEmailAddress,
  });

  final UpdateCustomerEmailAddressResult updateCustomerEmailAddress;

  static const UpdateCustomerEmailAddressDataLenses lenses =
      UpdateCustomerEmailAddressDataLenses();

  static const ZorphyValueDescriptor<UpdateCustomerEmailAddressData>
  descriptor = _UpdateCustomerEmailAddressDataDescriptor._();

  static const String updateCustomerEmailAddressPointer =
      '/updateCustomerEmailAddress';

  UpdateCustomerEmailAddressDataCopyWith get copyWith =>
      _UpdateCustomerEmailAddressDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateCustomerEmailAddressData &&
        this.updateCustomerEmailAddress == other.updateCustomerEmailAddress;
  }

  @override
  int get hashCode => Object.hashAll([updateCustomerEmailAddress]);

  @override
  String toString() =>
      'UpdateCustomerEmailAddressData(updateCustomerEmailAddress: ${updateCustomerEmailAddress})';

  static ZorphyBoundaryResult<UpdateCustomerEmailAddressData> fromWire(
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
      return BoundaryErr<UpdateCustomerEmailAddressData>(
        targetType: 'UpdateCustomerEmailAddressData',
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
        if (!<String>{'updateCustomerEmailAddress'}.contains(key)) {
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
    final Object? raw_updateCustomerEmailAddress =
        rawMap['updateCustomerEmailAddress'];
    UpdateCustomerEmailAddressResult? _updateCustomerEmailAddress;
    final map_updateCustomerEmailAddress = _boundaryObject(
      raw_updateCustomerEmailAddress,
      updateCustomerEmailAddressPointer,
      violations,
    );
    if (map_updateCustomerEmailAddress != null) {
      UpdateCustomerEmailAddressResultGraphqlWire.fromWire(
        map_updateCustomerEmailAddress,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _updateCustomerEmailAddress =
              _boundaryAs<UpdateCustomerEmailAddressResult>(
                value,
                updateCustomerEmailAddressPointer,
                violations,
              );
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, updateCustomerEmailAddressPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<UpdateCustomerEmailAddressData>(
        targetType: 'UpdateCustomerEmailAddressData',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateCustomerEmailAddressData>(
      UpdateCustomerEmailAddressData.fromTrusted(
        updateCustomerEmailAddress: _updateCustomerEmailAddress!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateCustomerEmailAddressData',
      );
    }
    final map = <String, Object?>{};
    map['updateCustomerEmailAddress'] = this.updateCustomerEmailAddress.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<UpdateCustomerEmailAddressData> fromJson(
    Map<String, dynamic> json,
  ) {
    return UpdateCustomerEmailAddressData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateCustomerEmailAddressData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UpdateCustomerEmailAddressData, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      updateCustomerEmailAddressPointer =>
        ZorphyLens<UpdateCustomerEmailAddressData, Object?>(
          path: updateCustomerEmailAddressPointer,
          get: (root) => root.updateCustomerEmailAddress,
          set: (root, value) => root.copyWith(
            updateCustomerEmailAddress:
                value as UpdateCustomerEmailAddressResult,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class UpdateCustomerEmailAddressDataCopyWith {
  UpdateCustomerEmailAddressData call({
    UpdateCustomerEmailAddressResult? updateCustomerEmailAddress,
  });
}

final class _UpdateCustomerEmailAddressDataCopyWith
    implements UpdateCustomerEmailAddressDataCopyWith {
  const _UpdateCustomerEmailAddressDataCopyWith(this._value);

  final UpdateCustomerEmailAddressData _value;

  @override
  UpdateCustomerEmailAddressData call({Object? updateCustomerEmailAddress}) {
    _value;
    return UpdateCustomerEmailAddressData.fromTrusted(
      updateCustomerEmailAddress: updateCustomerEmailAddress == null
          ? _value.updateCustomerEmailAddress
          : updateCustomerEmailAddress as UpdateCustomerEmailAddressResult,
    );
  }
}

class UpdateCustomerEmailAddressDataMockData {
  UpdateCustomerEmailAddressDataMockData._();

  static UpdateCustomerEmailAddressData single({int seed = 0, int depth = 0}) {
    throw UnsupportedError(
      'UpdateCustomerEmailAddressDataMockData has no seedable value: updateCustomerEmailAddress is UpdateCustomerEmailAddressResult, which this emitter cannot seed',
    );
  }

  static UpdateCustomerEmailAddressData? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateCustomerEmailAddressData> list({int count = 10}) {
    return List<UpdateCustomerEmailAddressData>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UpdateCustomerEmailAddressDataWireFixtures {
  UpdateCustomerEmailAddressDataWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateCustomerEmailAddressDataMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(
      Map<String, Object?>.of(base)..remove('updateCustomerEmailAddress'),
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

/// Typed lenses over [UpdateCustomerEmailAddressVariables] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateCustomerEmailAddressVariables.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateCustomerEmailAddressVariablesLenses {
  const UpdateCustomerEmailAddressVariablesLenses();

  ZorphyLens<UpdateCustomerEmailAddressVariables, String> get token =>
      const ZorphyLens<UpdateCustomerEmailAddressVariables, String>(
        path: UpdateCustomerEmailAddressVariables.tokenPointer,
        get: _getToken,
        set: _setToken,
      );

  static String _getToken(UpdateCustomerEmailAddressVariables root) =>
      root.token;

  static UpdateCustomerEmailAddressVariables _setToken(
    UpdateCustomerEmailAddressVariables root,
    String value,
  ) => root.copyWith(token: value);
}

/// Typed lenses over [UpdateCustomerEmailAddressData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateCustomerEmailAddressData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateCustomerEmailAddressDataLenses {
  const UpdateCustomerEmailAddressDataLenses();

  ZorphyLens<UpdateCustomerEmailAddressData, UpdateCustomerEmailAddressResult>
  get updateCustomerEmailAddress =>
      const ZorphyLens<
        UpdateCustomerEmailAddressData,
        UpdateCustomerEmailAddressResult
      >(
        path: UpdateCustomerEmailAddressData.updateCustomerEmailAddressPointer,
        get: _getUpdateCustomerEmailAddress,
        set: _setUpdateCustomerEmailAddress,
      );

  static UpdateCustomerEmailAddressResult _getUpdateCustomerEmailAddress(
    UpdateCustomerEmailAddressData root,
  ) => root.updateCustomerEmailAddress;

  static UpdateCustomerEmailAddressData _setUpdateCustomerEmailAddress(
    UpdateCustomerEmailAddressData root,
    UpdateCustomerEmailAddressResult value,
  ) => root.copyWith(updateCustomerEmailAddress: value);
}

/// Typed field descriptors over [UpdateCustomerEmailAddressVariables] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateCustomerEmailAddressVariablesFields.all`.
abstract final class UpdateCustomerEmailAddressVariablesFields {
  static const ZorphyField<UpdateCustomerEmailAddressVariables, String> token =
      ZorphyField<UpdateCustomerEmailAddressVariables, String>(
        name: 'token',
        jsonKey: 'token',
        pointer: UpdateCustomerEmailAddressVariables.tokenPointer,
        get: _getToken,
        set: _setToken,
      );

  static final List<ZorphyField<UpdateCustomerEmailAddressVariables, Object?>>
  all = List.unmodifiable([token.asObject]);

  static String _getToken(UpdateCustomerEmailAddressVariables root) =>
      root.token;

  static UpdateCustomerEmailAddressVariables _setToken(
    UpdateCustomerEmailAddressVariables root,
    String value,
  ) => root.copyWith(token: value);
}

/// Typed field descriptors over [UpdateCustomerEmailAddressData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateCustomerEmailAddressDataFields.all`.
abstract final class UpdateCustomerEmailAddressDataFields {
  static const ZorphyField<
    UpdateCustomerEmailAddressData,
    UpdateCustomerEmailAddressResult
  >
  updateCustomerEmailAddress =
      ZorphyField<
        UpdateCustomerEmailAddressData,
        UpdateCustomerEmailAddressResult
      >(
        name: 'updateCustomerEmailAddress',
        jsonKey: 'updateCustomerEmailAddress',
        pointer:
            UpdateCustomerEmailAddressData.updateCustomerEmailAddressPointer,
        get: _getUpdateCustomerEmailAddress,
        set: _setUpdateCustomerEmailAddress,
      );

  static final List<ZorphyField<UpdateCustomerEmailAddressData, Object?>> all =
      List.unmodifiable([updateCustomerEmailAddress.asObject]);

  static UpdateCustomerEmailAddressResult _getUpdateCustomerEmailAddress(
    UpdateCustomerEmailAddressData root,
  ) => root.updateCustomerEmailAddress;

  static UpdateCustomerEmailAddressData _setUpdateCustomerEmailAddress(
    UpdateCustomerEmailAddressData root,
    UpdateCustomerEmailAddressResult value,
  ) => root.copyWith(updateCustomerEmailAddress: value);
}

/// The reflection-free value descriptor for [UpdateCustomerEmailAddressVariables] (arrrrny/zorphy#1167).
final class _UpdateCustomerEmailAddressVariablesDescriptor
    implements ZorphyValueDescriptor<UpdateCustomerEmailAddressVariables> {
  const _UpdateCustomerEmailAddressVariablesDescriptor._();

  static final List<
    ZorphyDescriptorField<UpdateCustomerEmailAddressVariables, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<UpdateCustomerEmailAddressVariables, Object?>(
      'token',
      (entity) => entity.token,
      (entity, value) => entity.copyWith(token: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UpdateCustomerEmailAddressVariables.tokenPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UpdateCustomerEmailAddressVariables.tokenPointer,
  ];

  String get typeName {
    return 'UpdateCustomerEmailAddressVariables';
  }

  List<ZorphyDescriptorField<UpdateCustomerEmailAddressVariables, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<UpdateCustomerEmailAddressVariables, Object?>(
        'token',
        (entity) => entity.token,
        (entity, value) => entity.copyWith(token: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(UpdateCustomerEmailAddressVariables entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateCustomerEmailAddressVariables> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateCustomerEmailAddressVariables.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<UpdateCustomerEmailAddressVariables, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<UpdateCustomerEmailAddressVariables, Object?>?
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

/// The reflection-free value descriptor for [UpdateCustomerEmailAddressData] (arrrrny/zorphy#1167).
final class _UpdateCustomerEmailAddressDataDescriptor
    implements ZorphyValueDescriptor<UpdateCustomerEmailAddressData> {
  const _UpdateCustomerEmailAddressDataDescriptor._();

  static final List<
    ZorphyDescriptorField<UpdateCustomerEmailAddressData, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<UpdateCustomerEmailAddressData, Object?>(
      'updateCustomerEmailAddress',
      (entity) => entity.updateCustomerEmailAddress,
      (entity, value) => entity.copyWith(
        updateCustomerEmailAddress: value as UpdateCustomerEmailAddressResult,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UpdateCustomerEmailAddressData.updateCustomerEmailAddressPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UpdateCustomerEmailAddressData.updateCustomerEmailAddressPointer,
  ];

  String get typeName {
    return 'UpdateCustomerEmailAddressData';
  }

  List<ZorphyDescriptorField<UpdateCustomerEmailAddressData, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<UpdateCustomerEmailAddressData, Object?>(
        'updateCustomerEmailAddress',
        (entity) => entity.updateCustomerEmailAddress,
        (entity, value) => entity.copyWith(
          updateCustomerEmailAddress: value as UpdateCustomerEmailAddressResult,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(UpdateCustomerEmailAddressData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateCustomerEmailAddressData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateCustomerEmailAddressData.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<UpdateCustomerEmailAddressData, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<UpdateCustomerEmailAddressData, Object?>?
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
