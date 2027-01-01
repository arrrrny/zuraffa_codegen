// dart format width=80
part of 'update_customer_password_operation.dart';

// ignore_for_file: type=lint
final class UpdateCustomerPasswordVariables
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UpdateCustomerPasswordVariables.fromTrusted({
    required this.currentPassword,
    required this.newPassword,
  });

  final String currentPassword;

  final String newPassword;

  static const UpdateCustomerPasswordVariablesLenses lenses =
      UpdateCustomerPasswordVariablesLenses();

  static const ZorphyValueDescriptor<UpdateCustomerPasswordVariables>
  descriptor = _UpdateCustomerPasswordVariablesDescriptor._();

  static const String currentPasswordPointer = '/currentPassword';

  static const String newPasswordPointer = '/newPassword';

  UpdateCustomerPasswordVariablesCopyWith get copyWith =>
      _UpdateCustomerPasswordVariablesCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateCustomerPasswordVariables &&
        this.currentPassword == other.currentPassword &&
        this.newPassword == other.newPassword;
  }

  @override
  int get hashCode => Object.hashAll([currentPassword, newPassword]);

  @override
  String toString() =>
      'UpdateCustomerPasswordVariables(currentPassword: ${currentPassword}, newPassword: ${newPassword})';

  static ZorphyBoundaryResult<UpdateCustomerPasswordVariables> fromWire(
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
      return BoundaryErr<UpdateCustomerPasswordVariables>(
        targetType: 'UpdateCustomerPasswordVariables',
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
        if (!<String>{'currentPassword', 'newPassword'}.contains(key)) {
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
    final Object? raw_currentPassword = rawMap['currentPassword'];
    final String? _currentPassword = _boundaryAs<String>(
      raw_currentPassword,
      currentPasswordPointer,
      violations,
    );
    final Object? raw_newPassword = rawMap['newPassword'];
    final String? _newPassword = _boundaryAs<String>(
      raw_newPassword,
      newPasswordPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<UpdateCustomerPasswordVariables>(
        targetType: 'UpdateCustomerPasswordVariables',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateCustomerPasswordVariables>(
      UpdateCustomerPasswordVariables.fromTrusted(
        currentPassword: _currentPassword!,
        newPassword: _newPassword!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateCustomerPasswordVariables',
      );
    }
    final map = <String, Object?>{};
    map['currentPassword'] = this.currentPassword;
    map['newPassword'] = this.newPassword;
    return map;
  }

  static ZorphyBoundaryResult<UpdateCustomerPasswordVariables> fromJson(
    Map<String, dynamic> json,
  ) {
    return UpdateCustomerPasswordVariables.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateCustomerPasswordVariables].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UpdateCustomerPasswordVariables, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      currentPasswordPointer =>
        ZorphyLens<UpdateCustomerPasswordVariables, Object?>(
          path: currentPasswordPointer,
          get: (root) => root.currentPassword,
          set: (root, value) => root.copyWith(currentPassword: value as String),
        ),
      newPasswordPointer =>
        ZorphyLens<UpdateCustomerPasswordVariables, Object?>(
          path: newPasswordPointer,
          get: (root) => root.newPassword,
          set: (root, value) => root.copyWith(newPassword: value as String),
        ),
      _ => null,
    };
  }
}

abstract interface class UpdateCustomerPasswordVariablesCopyWith {
  UpdateCustomerPasswordVariables call({
    String? currentPassword,
    String? newPassword,
  });
}

final class _UpdateCustomerPasswordVariablesCopyWith
    implements UpdateCustomerPasswordVariablesCopyWith {
  const _UpdateCustomerPasswordVariablesCopyWith(this._value);

  final UpdateCustomerPasswordVariables _value;

  @override
  UpdateCustomerPasswordVariables call({
    Object? currentPassword,
    Object? newPassword,
  }) {
    _value;
    return UpdateCustomerPasswordVariables.fromTrusted(
      currentPassword: currentPassword == null
          ? _value.currentPassword
          : currentPassword as String,
      newPassword: newPassword == null
          ? _value.newPassword
          : newPassword as String,
    );
  }
}

class UpdateCustomerPasswordVariablesMockData {
  UpdateCustomerPasswordVariablesMockData._();

  static UpdateCustomerPasswordVariables single({int seed = 0, int depth = 0}) {
    return UpdateCustomerPasswordVariables.fromTrusted(
      currentPassword: 'currentpassword-${seed}',
      newPassword: 'newpassword-${seed}',
    );
  }

  static UpdateCustomerPasswordVariables? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateCustomerPasswordVariables> list({int count = 10}) {
    return List<UpdateCustomerPasswordVariables>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UpdateCustomerPasswordVariablesWireFixtures {
  UpdateCustomerPasswordVariablesWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateCustomerPasswordVariablesMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('currentPassword'));
    maps.add(Map<String, Object?>.of(base)..['currentPassword'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('newPassword'));
    maps.add(Map<String, Object?>.of(base)..['newPassword'] = 12345);
    return maps;
  }
}

final class UpdateCustomerPasswordData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UpdateCustomerPasswordData.fromTrusted({
    required this.updateCustomerPassword,
  });

  final UpdateCustomerPasswordResult updateCustomerPassword;

  static const UpdateCustomerPasswordDataLenses lenses =
      UpdateCustomerPasswordDataLenses();

  static const ZorphyValueDescriptor<UpdateCustomerPasswordData> descriptor =
      _UpdateCustomerPasswordDataDescriptor._();

  static const String updateCustomerPasswordPointer = '/updateCustomerPassword';

  UpdateCustomerPasswordDataCopyWith get copyWith =>
      _UpdateCustomerPasswordDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateCustomerPasswordData &&
        this.updateCustomerPassword == other.updateCustomerPassword;
  }

  @override
  int get hashCode => Object.hashAll([updateCustomerPassword]);

  @override
  String toString() =>
      'UpdateCustomerPasswordData(updateCustomerPassword: ${updateCustomerPassword})';

  static ZorphyBoundaryResult<UpdateCustomerPasswordData> fromWire(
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
      return BoundaryErr<UpdateCustomerPasswordData>(
        targetType: 'UpdateCustomerPasswordData',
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
        if (!<String>{'updateCustomerPassword'}.contains(key)) {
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
    final Object? raw_updateCustomerPassword = rawMap['updateCustomerPassword'];
    UpdateCustomerPasswordResult? _updateCustomerPassword;
    final map_updateCustomerPassword = _boundaryObject(
      raw_updateCustomerPassword,
      updateCustomerPasswordPointer,
      violations,
    );
    if (map_updateCustomerPassword != null) {
      UpdateCustomerPasswordResultGraphqlWire.fromWire(
        map_updateCustomerPassword,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _updateCustomerPassword = _boundaryAs<UpdateCustomerPasswordResult>(
            value,
            updateCustomerPasswordPointer,
            violations,
          );
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, updateCustomerPasswordPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<UpdateCustomerPasswordData>(
        targetType: 'UpdateCustomerPasswordData',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateCustomerPasswordData>(
      UpdateCustomerPasswordData.fromTrusted(
        updateCustomerPassword: _updateCustomerPassword!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateCustomerPasswordData',
      );
    }
    final map = <String, Object?>{};
    map['updateCustomerPassword'] = this.updateCustomerPassword.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<UpdateCustomerPasswordData> fromJson(
    Map<String, dynamic> json,
  ) {
    return UpdateCustomerPasswordData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateCustomerPasswordData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UpdateCustomerPasswordData, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      updateCustomerPasswordPointer =>
        ZorphyLens<UpdateCustomerPasswordData, Object?>(
          path: updateCustomerPasswordPointer,
          get: (root) => root.updateCustomerPassword,
          set: (root, value) => root.copyWith(
            updateCustomerPassword: value as UpdateCustomerPasswordResult,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class UpdateCustomerPasswordDataCopyWith {
  UpdateCustomerPasswordData call({
    UpdateCustomerPasswordResult? updateCustomerPassword,
  });
}

final class _UpdateCustomerPasswordDataCopyWith
    implements UpdateCustomerPasswordDataCopyWith {
  const _UpdateCustomerPasswordDataCopyWith(this._value);

  final UpdateCustomerPasswordData _value;

  @override
  UpdateCustomerPasswordData call({Object? updateCustomerPassword}) {
    _value;
    return UpdateCustomerPasswordData.fromTrusted(
      updateCustomerPassword: updateCustomerPassword == null
          ? _value.updateCustomerPassword
          : updateCustomerPassword as UpdateCustomerPasswordResult,
    );
  }
}

class UpdateCustomerPasswordDataMockData {
  UpdateCustomerPasswordDataMockData._();

  static UpdateCustomerPasswordData single({int seed = 0, int depth = 0}) {
    throw UnsupportedError(
      'UpdateCustomerPasswordDataMockData has no seedable value: updateCustomerPassword is UpdateCustomerPasswordResult, which this emitter cannot seed',
    );
  }

  static UpdateCustomerPasswordData? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateCustomerPasswordData> list({int count = 10}) {
    return List<UpdateCustomerPasswordData>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UpdateCustomerPasswordDataWireFixtures {
  UpdateCustomerPasswordDataWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateCustomerPasswordDataMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('updateCustomerPassword'));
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

/// Typed lenses over [UpdateCustomerPasswordVariables] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateCustomerPasswordVariables.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateCustomerPasswordVariablesLenses {
  const UpdateCustomerPasswordVariablesLenses();

  ZorphyLens<UpdateCustomerPasswordVariables, String> get currentPassword =>
      const ZorphyLens<UpdateCustomerPasswordVariables, String>(
        path: UpdateCustomerPasswordVariables.currentPasswordPointer,
        get: _getCurrentPassword,
        set: _setCurrentPassword,
      );

  static String _getCurrentPassword(UpdateCustomerPasswordVariables root) =>
      root.currentPassword;

  static UpdateCustomerPasswordVariables _setCurrentPassword(
    UpdateCustomerPasswordVariables root,
    String value,
  ) => root.copyWith(currentPassword: value);

  ZorphyLens<UpdateCustomerPasswordVariables, String> get newPassword =>
      const ZorphyLens<UpdateCustomerPasswordVariables, String>(
        path: UpdateCustomerPasswordVariables.newPasswordPointer,
        get: _getNewPassword,
        set: _setNewPassword,
      );

  static String _getNewPassword(UpdateCustomerPasswordVariables root) =>
      root.newPassword;

  static UpdateCustomerPasswordVariables _setNewPassword(
    UpdateCustomerPasswordVariables root,
    String value,
  ) => root.copyWith(newPassword: value);
}

/// Typed lenses over [UpdateCustomerPasswordData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateCustomerPasswordData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateCustomerPasswordDataLenses {
  const UpdateCustomerPasswordDataLenses();

  ZorphyLens<UpdateCustomerPasswordData, UpdateCustomerPasswordResult>
  get updateCustomerPassword =>
      const ZorphyLens<
        UpdateCustomerPasswordData,
        UpdateCustomerPasswordResult
      >(
        path: UpdateCustomerPasswordData.updateCustomerPasswordPointer,
        get: _getUpdateCustomerPassword,
        set: _setUpdateCustomerPassword,
      );

  static UpdateCustomerPasswordResult _getUpdateCustomerPassword(
    UpdateCustomerPasswordData root,
  ) => root.updateCustomerPassword;

  static UpdateCustomerPasswordData _setUpdateCustomerPassword(
    UpdateCustomerPasswordData root,
    UpdateCustomerPasswordResult value,
  ) => root.copyWith(updateCustomerPassword: value);
}

/// Typed field descriptors over [UpdateCustomerPasswordVariables] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateCustomerPasswordVariablesFields.all`.
abstract final class UpdateCustomerPasswordVariablesFields {
  static const ZorphyField<UpdateCustomerPasswordVariables, String>
  currentPassword = ZorphyField<UpdateCustomerPasswordVariables, String>(
    name: 'currentPassword',
    jsonKey: 'currentPassword',
    pointer: UpdateCustomerPasswordVariables.currentPasswordPointer,
    get: _getCurrentPassword,
    set: _setCurrentPassword,
  );

  static const ZorphyField<UpdateCustomerPasswordVariables, String>
  newPassword = ZorphyField<UpdateCustomerPasswordVariables, String>(
    name: 'newPassword',
    jsonKey: 'newPassword',
    pointer: UpdateCustomerPasswordVariables.newPasswordPointer,
    get: _getNewPassword,
    set: _setNewPassword,
  );

  static final List<ZorphyField<UpdateCustomerPasswordVariables, Object?>> all =
      List.unmodifiable([currentPassword.asObject, newPassword.asObject]);

  static String _getCurrentPassword(UpdateCustomerPasswordVariables root) =>
      root.currentPassword;

  static UpdateCustomerPasswordVariables _setCurrentPassword(
    UpdateCustomerPasswordVariables root,
    String value,
  ) => root.copyWith(currentPassword: value);

  static String _getNewPassword(UpdateCustomerPasswordVariables root) =>
      root.newPassword;

  static UpdateCustomerPasswordVariables _setNewPassword(
    UpdateCustomerPasswordVariables root,
    String value,
  ) => root.copyWith(newPassword: value);
}

/// Typed field descriptors over [UpdateCustomerPasswordData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateCustomerPasswordDataFields.all`.
abstract final class UpdateCustomerPasswordDataFields {
  static const ZorphyField<
    UpdateCustomerPasswordData,
    UpdateCustomerPasswordResult
  >
  updateCustomerPassword =
      ZorphyField<UpdateCustomerPasswordData, UpdateCustomerPasswordResult>(
        name: 'updateCustomerPassword',
        jsonKey: 'updateCustomerPassword',
        pointer: UpdateCustomerPasswordData.updateCustomerPasswordPointer,
        get: _getUpdateCustomerPassword,
        set: _setUpdateCustomerPassword,
      );

  static final List<ZorphyField<UpdateCustomerPasswordData, Object?>> all =
      List.unmodifiable([updateCustomerPassword.asObject]);

  static UpdateCustomerPasswordResult _getUpdateCustomerPassword(
    UpdateCustomerPasswordData root,
  ) => root.updateCustomerPassword;

  static UpdateCustomerPasswordData _setUpdateCustomerPassword(
    UpdateCustomerPasswordData root,
    UpdateCustomerPasswordResult value,
  ) => root.copyWith(updateCustomerPassword: value);
}

/// The reflection-free value descriptor for [UpdateCustomerPasswordVariables] (arrrrny/zorphy#1167).
final class _UpdateCustomerPasswordVariablesDescriptor
    implements ZorphyValueDescriptor<UpdateCustomerPasswordVariables> {
  const _UpdateCustomerPasswordVariablesDescriptor._();

  static final List<
    ZorphyDescriptorField<UpdateCustomerPasswordVariables, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<UpdateCustomerPasswordVariables, Object?>(
      'currentPassword',
      (entity) => entity.currentPassword,
      (entity, value) => entity.copyWith(currentPassword: value as String),
    )),
    (ZorphyDescriptorField<UpdateCustomerPasswordVariables, Object?>(
      'newPassword',
      (entity) => entity.newPassword,
      (entity, value) => entity.copyWith(newPassword: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UpdateCustomerPasswordVariables.currentPasswordPointer,
    UpdateCustomerPasswordVariables.newPasswordPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UpdateCustomerPasswordVariables.currentPasswordPointer,
    UpdateCustomerPasswordVariables.newPasswordPointer,
  ];

  String get typeName {
    return 'UpdateCustomerPasswordVariables';
  }

  List<ZorphyDescriptorField<UpdateCustomerPasswordVariables, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<UpdateCustomerPasswordVariables, Object?>(
        'currentPassword',
        (entity) => entity.currentPassword,
        (entity, value) => entity.copyWith(currentPassword: value as String),
      ),
      ZorphyDescriptorField<UpdateCustomerPasswordVariables, Object?>(
        'newPassword',
        (entity) => entity.newPassword,
        (entity, value) => entity.copyWith(newPassword: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(UpdateCustomerPasswordVariables entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateCustomerPasswordVariables> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateCustomerPasswordVariables.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<UpdateCustomerPasswordVariables, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<UpdateCustomerPasswordVariables, Object?>?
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

/// The reflection-free value descriptor for [UpdateCustomerPasswordData] (arrrrny/zorphy#1167).
final class _UpdateCustomerPasswordDataDescriptor
    implements ZorphyValueDescriptor<UpdateCustomerPasswordData> {
  const _UpdateCustomerPasswordDataDescriptor._();

  static final List<ZorphyDescriptorField<UpdateCustomerPasswordData, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<UpdateCustomerPasswordData, Object?>(
      'updateCustomerPassword',
      (entity) => entity.updateCustomerPassword,
      (entity, value) => entity.copyWith(
        updateCustomerPassword: value as UpdateCustomerPasswordResult,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UpdateCustomerPasswordData.updateCustomerPasswordPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UpdateCustomerPasswordData.updateCustomerPasswordPointer,
  ];

  String get typeName {
    return 'UpdateCustomerPasswordData';
  }

  List<ZorphyDescriptorField<UpdateCustomerPasswordData, Object?>> get fields {
    return [
      ZorphyDescriptorField<UpdateCustomerPasswordData, Object?>(
        'updateCustomerPassword',
        (entity) => entity.updateCustomerPassword,
        (entity, value) => entity.copyWith(
          updateCustomerPassword: value as UpdateCustomerPasswordResult,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(UpdateCustomerPasswordData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateCustomerPasswordData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateCustomerPasswordData.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<UpdateCustomerPasswordData, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<UpdateCustomerPasswordData, Object?>?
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
