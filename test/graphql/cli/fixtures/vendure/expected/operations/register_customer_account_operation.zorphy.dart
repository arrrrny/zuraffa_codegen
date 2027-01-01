// dart format width=80
part of 'register_customer_account_operation.dart';

// ignore_for_file: type=lint
final class RegisterCustomerAccountVariables
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const RegisterCustomerAccountVariables.fromTrusted({required this.input});

  final RegisterCustomerInput input;

  static const RegisterCustomerAccountVariablesLenses lenses =
      RegisterCustomerAccountVariablesLenses();

  static const ZorphyValueDescriptor<RegisterCustomerAccountVariables>
  descriptor = _RegisterCustomerAccountVariablesDescriptor._();

  static const String inputPointer = '/input';

  RegisterCustomerAccountVariablesCopyWith get copyWith =>
      _RegisterCustomerAccountVariablesCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RegisterCustomerAccountVariables &&
        this.input == other.input;
  }

  @override
  int get hashCode => Object.hashAll([input]);

  @override
  String toString() => 'RegisterCustomerAccountVariables(input: ${input})';

  static ZorphyBoundaryResult<RegisterCustomerAccountVariables> fromWire(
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
      return BoundaryErr<RegisterCustomerAccountVariables>(
        targetType: 'RegisterCustomerAccountVariables',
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
    RegisterCustomerInput? _input;
    final map_input = _boundaryObject(raw_input, inputPointer, violations);
    if (map_input != null) {
      RegisterCustomerInput.fromWire(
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
      return BoundaryErr<RegisterCustomerAccountVariables>(
        targetType: 'RegisterCustomerAccountVariables',
        violations: violations,
      );
    }
    return BoundaryOk<RegisterCustomerAccountVariables>(
      RegisterCustomerAccountVariables.fromTrusted(input: _input!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding RegisterCustomerAccountVariables',
      );
    }
    final map = <String, Object?>{};
    map['input'] = this.input.toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<RegisterCustomerAccountVariables> fromJson(
    Map<String, dynamic> json,
  ) {
    return RegisterCustomerAccountVariables.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RegisterCustomerAccountVariables].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<RegisterCustomerAccountVariables, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      inputPointer => ZorphyLens<RegisterCustomerAccountVariables, Object?>(
        path: inputPointer,
        get: (root) => root.input,
        set: (root, value) =>
            root.copyWith(input: value as RegisterCustomerInput),
      ),
      _ => null,
    };
  }
}

abstract interface class RegisterCustomerAccountVariablesCopyWith {
  RegisterCustomerAccountVariables call({RegisterCustomerInput? input});
}

final class _RegisterCustomerAccountVariablesCopyWith
    implements RegisterCustomerAccountVariablesCopyWith {
  const _RegisterCustomerAccountVariablesCopyWith(this._value);

  final RegisterCustomerAccountVariables _value;

  @override
  RegisterCustomerAccountVariables call({Object? input}) {
    _value;
    return RegisterCustomerAccountVariables.fromTrusted(
      input: input == null ? _value.input : input as RegisterCustomerInput,
    );
  }
}

class RegisterCustomerAccountVariablesMockData {
  RegisterCustomerAccountVariablesMockData._();

  static RegisterCustomerAccountVariables single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'RegisterCustomerAccountVariablesMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return RegisterCustomerAccountVariables.fromTrusted(
      input: RegisterCustomerInputMockData.single(seed: seed, depth: depth + 1),
    );
  }

  static RegisterCustomerAccountVariables? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RegisterCustomerAccountVariables> list({int count = 10}) {
    return List<RegisterCustomerAccountVariables>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class RegisterCustomerAccountVariablesWireFixtures {
  RegisterCustomerAccountVariablesWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return RegisterCustomerAccountVariablesMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('input'));
    return maps;
  }
}

final class RegisterCustomerAccountData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const RegisterCustomerAccountData.fromTrusted({
    required this.registerCustomerAccount,
  });

  final RegisterCustomerAccountResult registerCustomerAccount;

  static const RegisterCustomerAccountDataLenses lenses =
      RegisterCustomerAccountDataLenses();

  static const ZorphyValueDescriptor<RegisterCustomerAccountData> descriptor =
      _RegisterCustomerAccountDataDescriptor._();

  static const String registerCustomerAccountPointer =
      '/registerCustomerAccount';

  RegisterCustomerAccountDataCopyWith get copyWith =>
      _RegisterCustomerAccountDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RegisterCustomerAccountData &&
        this.registerCustomerAccount == other.registerCustomerAccount;
  }

  @override
  int get hashCode => Object.hashAll([registerCustomerAccount]);

  @override
  String toString() =>
      'RegisterCustomerAccountData(registerCustomerAccount: ${registerCustomerAccount})';

  static ZorphyBoundaryResult<RegisterCustomerAccountData> fromWire(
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
      return BoundaryErr<RegisterCustomerAccountData>(
        targetType: 'RegisterCustomerAccountData',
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
        if (!<String>{'registerCustomerAccount'}.contains(key)) {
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
    final Object? raw_registerCustomerAccount =
        rawMap['registerCustomerAccount'];
    RegisterCustomerAccountResult? _registerCustomerAccount;
    final map_registerCustomerAccount = _boundaryObject(
      raw_registerCustomerAccount,
      registerCustomerAccountPointer,
      violations,
    );
    if (map_registerCustomerAccount != null) {
      RegisterCustomerAccountResultGraphqlWire.fromWire(
        map_registerCustomerAccount,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _registerCustomerAccount = _boundaryAs<RegisterCustomerAccountResult>(
            value,
            registerCustomerAccountPointer,
            violations,
          );
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, registerCustomerAccountPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<RegisterCustomerAccountData>(
        targetType: 'RegisterCustomerAccountData',
        violations: violations,
      );
    }
    return BoundaryOk<RegisterCustomerAccountData>(
      RegisterCustomerAccountData.fromTrusted(
        registerCustomerAccount: _registerCustomerAccount!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding RegisterCustomerAccountData',
      );
    }
    final map = <String, Object?>{};
    map['registerCustomerAccount'] = this.registerCustomerAccount.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<RegisterCustomerAccountData> fromJson(
    Map<String, dynamic> json,
  ) {
    return RegisterCustomerAccountData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RegisterCustomerAccountData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<RegisterCustomerAccountData, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      registerCustomerAccountPointer =>
        ZorphyLens<RegisterCustomerAccountData, Object?>(
          path: registerCustomerAccountPointer,
          get: (root) => root.registerCustomerAccount,
          set: (root, value) => root.copyWith(
            registerCustomerAccount: value as RegisterCustomerAccountResult,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class RegisterCustomerAccountDataCopyWith {
  RegisterCustomerAccountData call({
    RegisterCustomerAccountResult? registerCustomerAccount,
  });
}

final class _RegisterCustomerAccountDataCopyWith
    implements RegisterCustomerAccountDataCopyWith {
  const _RegisterCustomerAccountDataCopyWith(this._value);

  final RegisterCustomerAccountData _value;

  @override
  RegisterCustomerAccountData call({Object? registerCustomerAccount}) {
    _value;
    return RegisterCustomerAccountData.fromTrusted(
      registerCustomerAccount: registerCustomerAccount == null
          ? _value.registerCustomerAccount
          : registerCustomerAccount as RegisterCustomerAccountResult,
    );
  }
}

class RegisterCustomerAccountDataMockData {
  RegisterCustomerAccountDataMockData._();

  static RegisterCustomerAccountData single({int seed = 0, int depth = 0}) {
    throw UnsupportedError(
      'RegisterCustomerAccountDataMockData has no seedable value: registerCustomerAccount is RegisterCustomerAccountResult, which this emitter cannot seed',
    );
  }

  static RegisterCustomerAccountData? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RegisterCustomerAccountData> list({int count = 10}) {
    return List<RegisterCustomerAccountData>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class RegisterCustomerAccountDataWireFixtures {
  RegisterCustomerAccountDataWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return RegisterCustomerAccountDataMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('registerCustomerAccount'));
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

/// Typed lenses over [RegisterCustomerAccountVariables] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `RegisterCustomerAccountVariables.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RegisterCustomerAccountVariablesLenses {
  const RegisterCustomerAccountVariablesLenses();

  ZorphyLens<RegisterCustomerAccountVariables, RegisterCustomerInput>
  get input =>
      const ZorphyLens<RegisterCustomerAccountVariables, RegisterCustomerInput>(
        path: RegisterCustomerAccountVariables.inputPointer,
        get: _getInput,
        set: _setInput,
      );

  static RegisterCustomerInput _getInput(
    RegisterCustomerAccountVariables root,
  ) => root.input;

  static RegisterCustomerAccountVariables _setInput(
    RegisterCustomerAccountVariables root,
    RegisterCustomerInput value,
  ) => root.copyWith(input: value);
}

/// Typed lenses over [RegisterCustomerAccountData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `RegisterCustomerAccountData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RegisterCustomerAccountDataLenses {
  const RegisterCustomerAccountDataLenses();

  ZorphyLens<RegisterCustomerAccountData, RegisterCustomerAccountResult>
  get registerCustomerAccount =>
      const ZorphyLens<
        RegisterCustomerAccountData,
        RegisterCustomerAccountResult
      >(
        path: RegisterCustomerAccountData.registerCustomerAccountPointer,
        get: _getRegisterCustomerAccount,
        set: _setRegisterCustomerAccount,
      );

  static RegisterCustomerAccountResult _getRegisterCustomerAccount(
    RegisterCustomerAccountData root,
  ) => root.registerCustomerAccount;

  static RegisterCustomerAccountData _setRegisterCustomerAccount(
    RegisterCustomerAccountData root,
    RegisterCustomerAccountResult value,
  ) => root.copyWith(registerCustomerAccount: value);
}

/// Typed field descriptors over [RegisterCustomerAccountVariables] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RegisterCustomerAccountVariablesFields.all`.
abstract final class RegisterCustomerAccountVariablesFields {
  static const ZorphyField<
    RegisterCustomerAccountVariables,
    RegisterCustomerInput
  >
  input = ZorphyField<RegisterCustomerAccountVariables, RegisterCustomerInput>(
    name: 'input',
    jsonKey: 'input',
    pointer: RegisterCustomerAccountVariables.inputPointer,
    get: _getInput,
    set: _setInput,
  );

  static final List<ZorphyField<RegisterCustomerAccountVariables, Object?>>
  all = List.unmodifiable([input.asObject]);

  static RegisterCustomerInput _getInput(
    RegisterCustomerAccountVariables root,
  ) => root.input;

  static RegisterCustomerAccountVariables _setInput(
    RegisterCustomerAccountVariables root,
    RegisterCustomerInput value,
  ) => root.copyWith(input: value);
}

/// Typed field descriptors over [RegisterCustomerAccountData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RegisterCustomerAccountDataFields.all`.
abstract final class RegisterCustomerAccountDataFields {
  static const ZorphyField<
    RegisterCustomerAccountData,
    RegisterCustomerAccountResult
  >
  registerCustomerAccount =
      ZorphyField<RegisterCustomerAccountData, RegisterCustomerAccountResult>(
        name: 'registerCustomerAccount',
        jsonKey: 'registerCustomerAccount',
        pointer: RegisterCustomerAccountData.registerCustomerAccountPointer,
        get: _getRegisterCustomerAccount,
        set: _setRegisterCustomerAccount,
      );

  static final List<ZorphyField<RegisterCustomerAccountData, Object?>> all =
      List.unmodifiable([registerCustomerAccount.asObject]);

  static RegisterCustomerAccountResult _getRegisterCustomerAccount(
    RegisterCustomerAccountData root,
  ) => root.registerCustomerAccount;

  static RegisterCustomerAccountData _setRegisterCustomerAccount(
    RegisterCustomerAccountData root,
    RegisterCustomerAccountResult value,
  ) => root.copyWith(registerCustomerAccount: value);
}

/// The reflection-free value descriptor for [RegisterCustomerAccountVariables] (arrrrny/zorphy#1167).
final class _RegisterCustomerAccountVariablesDescriptor
    implements ZorphyValueDescriptor<RegisterCustomerAccountVariables> {
  const _RegisterCustomerAccountVariablesDescriptor._();

  static final List<
    ZorphyDescriptorField<RegisterCustomerAccountVariables, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<RegisterCustomerAccountVariables, Object?>(
      'input',
      (entity) => entity.input,
      (entity, value) => entity.copyWith(input: value as RegisterCustomerInput),
    )),
  ];

  static final List<String> _descriptorPointers = [
    RegisterCustomerAccountVariables.inputPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    RegisterCustomerAccountVariables.inputPointer,
  ];

  String get typeName {
    return 'RegisterCustomerAccountVariables';
  }

  List<ZorphyDescriptorField<RegisterCustomerAccountVariables, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<RegisterCustomerAccountVariables, Object?>(
        'input',
        (entity) => entity.input,
        (entity, value) =>
            entity.copyWith(input: value as RegisterCustomerInput),
      ),
    ];
  }

  Map<String, Object?> toWire(RegisterCustomerAccountVariables entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<RegisterCustomerAccountVariables> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return RegisterCustomerAccountVariables.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<RegisterCustomerAccountVariables, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<RegisterCustomerAccountVariables, Object?>?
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

/// The reflection-free value descriptor for [RegisterCustomerAccountData] (arrrrny/zorphy#1167).
final class _RegisterCustomerAccountDataDescriptor
    implements ZorphyValueDescriptor<RegisterCustomerAccountData> {
  const _RegisterCustomerAccountDataDescriptor._();

  static final List<ZorphyDescriptorField<RegisterCustomerAccountData, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<RegisterCustomerAccountData, Object?>(
      'registerCustomerAccount',
      (entity) => entity.registerCustomerAccount,
      (entity, value) => entity.copyWith(
        registerCustomerAccount: value as RegisterCustomerAccountResult,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    RegisterCustomerAccountData.registerCustomerAccountPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    RegisterCustomerAccountData.registerCustomerAccountPointer,
  ];

  String get typeName {
    return 'RegisterCustomerAccountData';
  }

  List<ZorphyDescriptorField<RegisterCustomerAccountData, Object?>> get fields {
    return [
      ZorphyDescriptorField<RegisterCustomerAccountData, Object?>(
        'registerCustomerAccount',
        (entity) => entity.registerCustomerAccount,
        (entity, value) => entity.copyWith(
          registerCustomerAccount: value as RegisterCustomerAccountResult,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(RegisterCustomerAccountData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<RegisterCustomerAccountData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return RegisterCustomerAccountData.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<RegisterCustomerAccountData, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<RegisterCustomerAccountData, Object?>?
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
