// dart format width=80
part of 'decorator_ast.dart';

// ignore_for_file: type=lint
final class DecoratorField
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const DecoratorField({required this.name, required this.type});

  const DecoratorField.fromTrusted({required this.name, required this.type});

  final String name;

  final String type;

  static const DecoratorFieldLenses lenses = DecoratorFieldLenses();

  static const ZorphyValueDescriptor<DecoratorField> descriptor =
      _DecoratorFieldDescriptor._();

  static const String namePointer = '/name';

  static const String typePointer = '/type';

  DecoratorFieldCopyWith get copyWith => _DecoratorFieldCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DecoratorField &&
        this.name == other.name &&
        this.type == other.type;
  }

  @override
  int get hashCode => Object.hashAll([name, type]);

  @override
  String toString() => 'DecoratorField(name: ${name}, type: ${type})';

  static ZorphyBoundaryResult<DecoratorField> fromWire(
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
      return BoundaryErr<DecoratorField>(
        targetType: 'DecoratorField',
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
        if (!<String>{'name', 'type'}.contains(key)) {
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
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_type = rawMap['type'];
    final String? _type = _boundaryAs<String>(
      raw_type,
      typePointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<DecoratorField>(
        targetType: 'DecoratorField',
        violations: violations,
      );
    }
    return BoundaryOk<DecoratorField>(
      DecoratorField.fromTrusted(name: _name!, type: _type!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding DecoratorField',
      );
    }
    final map = <String, Object?>{};
    map['name'] = this.name;
    map['type'] = this.type;
    return map;
  }

  static ZorphyBoundaryResult<DecoratorField> fromJson(
    Map<String, dynamic> json,
  ) {
    return DecoratorField.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [DecoratorField].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<DecoratorField, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      namePointer => ZorphyLens<DecoratorField, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      typePointer => ZorphyLens<DecoratorField, Object?>(
        path: typePointer,
        get: (root) => root.type,
        set: (root, value) => root.copyWith(type: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class DecoratorFieldCopyWith {
  DecoratorField call({String? name, String? type});
}

final class _DecoratorFieldCopyWith implements DecoratorFieldCopyWith {
  const _DecoratorFieldCopyWith(this._value);

  final DecoratorField _value;

  @override
  DecoratorField call({Object? name, Object? type}) {
    _value;
    return DecoratorField.fromTrusted(
      name: name == null ? _value.name : name as String,
      type: type == null ? _value.type : type as String,
    );
  }
}

class DecoratorFieldMockData {
  DecoratorFieldMockData._();

  static DecoratorField single({int seed = 0, int depth = 0}) {
    return DecoratorField.fromTrusted(
      name: 'name-${seed}',
      type: 'type-${seed}',
    );
  }

  static DecoratorField? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<DecoratorField> list({int count = 10}) {
    return List<DecoratorField>.generate(count, (index) => single(seed: index));
  }
}

class DecoratorFieldWireFixtures {
  DecoratorFieldWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return DecoratorFieldMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('type'));
    maps.add(Map<String, Object?>.of(base)..['type'] = 12345);
    return maps;
  }
}

final class DecoratorParameter
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const DecoratorParameter({
    required this.name,
    required this.type,
    required this.position,
    this.isNamed = false,
    this.isOptional = false,
  });

  const DecoratorParameter.fromTrusted({
    required this.name,
    required this.type,
    required this.position,
    this.isNamed = false,
    this.isOptional = false,
  });

  final String name;

  final String type;

  final int position;

  final bool isNamed;

  final bool isOptional;

  static const DecoratorParameterLenses lenses = DecoratorParameterLenses();

  static const ZorphyValueDescriptor<DecoratorParameter> descriptor =
      _DecoratorParameterDescriptor._();

  static const String namePointer = '/name';

  static const String typePointer = '/type';

  static const String positionPointer = '/position';

  static const String isNamedPointer = '/isNamed';

  static const String isOptionalPointer = '/isOptional';

  DecoratorParameterCopyWith get copyWith => _DecoratorParameterCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DecoratorParameter &&
        this.name == other.name &&
        this.type == other.type &&
        this.position == other.position &&
        this.isNamed == other.isNamed &&
        this.isOptional == other.isOptional;
  }

  @override
  int get hashCode =>
      Object.hashAll([name, type, position, isNamed, isOptional]);

  @override
  String toString() =>
      'DecoratorParameter(name: ${name}, type: ${type}, position: ${position}, isNamed: ${isNamed}, isOptional: ${isOptional})';

  static ZorphyBoundaryResult<DecoratorParameter> fromWire(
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
      return BoundaryErr<DecoratorParameter>(
        targetType: 'DecoratorParameter',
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
        if (!<String>{
          'name',
          'type',
          'position',
          'isNamed',
          'isOptional',
        }.contains(key)) {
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
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_type = rawMap['type'];
    final String? _type = _boundaryAs<String>(
      raw_type,
      typePointer,
      violations,
    );
    final Object? raw_position = rawMap['position'];
    final int? _position = _boundaryAs<int>(
      raw_position,
      positionPointer,
      violations,
    );
    final Object? raw_isNamed = rawMap['isNamed'];
    bool? _isNamed;
    if (rawMap.containsKey('isNamed')) {
      _isNamed = _boundaryAs<bool>(raw_isNamed, isNamedPointer, violations);
    }
    final Object? raw_isOptional = rawMap['isOptional'];
    bool? _isOptional;
    if (rawMap.containsKey('isOptional')) {
      _isOptional = _boundaryAs<bool>(
        raw_isOptional,
        isOptionalPointer,
        violations,
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<DecoratorParameter>(
        targetType: 'DecoratorParameter',
        violations: violations,
      );
    }
    return BoundaryOk<DecoratorParameter>(
      DecoratorParameter.fromTrusted(
        name: _name!,
        type: _type!,
        position: _position!,
        isNamed: rawMap.containsKey('isNamed')
            ? _isNamed!
            : _zorphyDefault_isNamed(),
        isOptional: rawMap.containsKey('isOptional')
            ? _isOptional!
            : _zorphyDefault_isOptional(),
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding DecoratorParameter',
      );
    }
    final map = <String, Object?>{};
    map['name'] = this.name;
    map['type'] = this.type;
    map['position'] = this.position;
    map['isNamed'] = this.isNamed;
    map['isOptional'] = this.isOptional;
    return map;
  }

  static bool _zorphyDefault_isNamed() {
    return false;
  }

  static bool _zorphyDefault_isOptional() {
    return false;
  }

  static ZorphyBoundaryResult<DecoratorParameter> fromJson(
    Map<String, dynamic> json,
  ) {
    return DecoratorParameter.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [DecoratorParameter].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<DecoratorParameter, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      namePointer => ZorphyLens<DecoratorParameter, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      typePointer => ZorphyLens<DecoratorParameter, Object?>(
        path: typePointer,
        get: (root) => root.type,
        set: (root, value) => root.copyWith(type: value as String),
      ),
      positionPointer => ZorphyLens<DecoratorParameter, Object?>(
        path: positionPointer,
        get: (root) => root.position,
        set: (root, value) => root.copyWith(position: value as int),
      ),
      isNamedPointer => ZorphyLens<DecoratorParameter, Object?>(
        path: isNamedPointer,
        get: (root) => root.isNamed,
        set: (root, value) => root.copyWith(isNamed: value as bool),
      ),
      isOptionalPointer => ZorphyLens<DecoratorParameter, Object?>(
        path: isOptionalPointer,
        get: (root) => root.isOptional,
        set: (root, value) => root.copyWith(isOptional: value as bool),
      ),
      _ => null,
    };
  }
}

abstract interface class DecoratorParameterCopyWith {
  DecoratorParameter call({
    String? name,
    String? type,
    int? position,
    bool? isNamed,
    bool? isOptional,
  });
}

final class _DecoratorParameterCopyWith implements DecoratorParameterCopyWith {
  const _DecoratorParameterCopyWith(this._value);

  final DecoratorParameter _value;

  @override
  DecoratorParameter call({
    Object? name,
    Object? type,
    Object? position,
    Object? isNamed,
    Object? isOptional,
  }) {
    _value;
    return DecoratorParameter.fromTrusted(
      name: name == null ? _value.name : name as String,
      type: type == null ? _value.type : type as String,
      position: position == null ? _value.position : position as int,
      isNamed: isNamed == null ? _value.isNamed : isNamed as bool,
      isOptional: isOptional == null ? _value.isOptional : isOptional as bool,
    );
  }
}

class DecoratorParameterMockData {
  DecoratorParameterMockData._();

  static DecoratorParameter single({int seed = 0, int depth = 0}) {
    return DecoratorParameter.fromTrusted(
      name: 'name-${seed}',
      type: 'type-${seed}',
      position: seed % 97 + 305,
      isNamed: (seed + 215) % 2 == 0,
      isOptional: seed.isEven,
    );
  }

  static DecoratorParameter? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<DecoratorParameter> list({int count = 10}) {
    return List<DecoratorParameter>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class DecoratorParameterWireFixtures {
  DecoratorParameterWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return DecoratorParameterMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('type'));
    maps.add(Map<String, Object?>.of(base)..['type'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('position'));
    maps.add(Map<String, Object?>.of(base)..['position'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..['isNamed'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['isOptional'] = 'not-a-bool');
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

/// Typed lenses over [DecoratorField] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `DecoratorField.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class DecoratorFieldLenses {
  const DecoratorFieldLenses();

  ZorphyLens<DecoratorField, String> get name =>
      const ZorphyLens<DecoratorField, String>(
        path: DecoratorField.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(DecoratorField root) => root.name;

  static DecoratorField _setName(DecoratorField root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<DecoratorField, String> get type =>
      const ZorphyLens<DecoratorField, String>(
        path: DecoratorField.typePointer,
        get: _getType,
        set: _setType,
      );

  static String _getType(DecoratorField root) => root.type;

  static DecoratorField _setType(DecoratorField root, String value) =>
      root.copyWith(type: value);
}

/// Typed lenses over [DecoratorParameter] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `DecoratorParameter.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class DecoratorParameterLenses {
  const DecoratorParameterLenses();

  ZorphyLens<DecoratorParameter, String> get name =>
      const ZorphyLens<DecoratorParameter, String>(
        path: DecoratorParameter.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(DecoratorParameter root) => root.name;

  static DecoratorParameter _setName(DecoratorParameter root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<DecoratorParameter, String> get type =>
      const ZorphyLens<DecoratorParameter, String>(
        path: DecoratorParameter.typePointer,
        get: _getType,
        set: _setType,
      );

  static String _getType(DecoratorParameter root) => root.type;

  static DecoratorParameter _setType(DecoratorParameter root, String value) =>
      root.copyWith(type: value);

  ZorphyLens<DecoratorParameter, int> get position =>
      const ZorphyLens<DecoratorParameter, int>(
        path: DecoratorParameter.positionPointer,
        get: _getPosition,
        set: _setPosition,
      );

  static int _getPosition(DecoratorParameter root) => root.position;

  static DecoratorParameter _setPosition(DecoratorParameter root, int value) =>
      root.copyWith(position: value);

  ZorphyLens<DecoratorParameter, bool> get isNamed =>
      const ZorphyLens<DecoratorParameter, bool>(
        path: DecoratorParameter.isNamedPointer,
        get: _getIsNamed,
        set: _setIsNamed,
      );

  static bool _getIsNamed(DecoratorParameter root) => root.isNamed;

  static DecoratorParameter _setIsNamed(DecoratorParameter root, bool value) =>
      root.copyWith(isNamed: value);

  ZorphyLens<DecoratorParameter, bool> get isOptional =>
      const ZorphyLens<DecoratorParameter, bool>(
        path: DecoratorParameter.isOptionalPointer,
        get: _getIsOptional,
        set: _setIsOptional,
      );

  static bool _getIsOptional(DecoratorParameter root) => root.isOptional;

  static DecoratorParameter _setIsOptional(
    DecoratorParameter root,
    bool value,
  ) => root.copyWith(isOptional: value);
}

/// Typed field descriptors over [DecoratorField] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `DecoratorFieldFields.all`.
abstract final class DecoratorFieldFields {
  static const ZorphyField<DecoratorField, String> name =
      ZorphyField<DecoratorField, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: DecoratorField.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<DecoratorField, String> type =
      ZorphyField<DecoratorField, String>(
        name: 'type',
        jsonKey: 'type',
        pointer: DecoratorField.typePointer,
        get: _getType,
        set: _setType,
      );

  static final List<ZorphyField<DecoratorField, Object?>> all =
      List.unmodifiable([name.asObject, type.asObject]);

  static String _getName(DecoratorField root) => root.name;

  static DecoratorField _setName(DecoratorField root, String value) =>
      root.copyWith(name: value);

  static String _getType(DecoratorField root) => root.type;

  static DecoratorField _setType(DecoratorField root, String value) =>
      root.copyWith(type: value);
}

/// Typed field descriptors over [DecoratorParameter] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `DecoratorParameterFields.all`.
abstract final class DecoratorParameterFields {
  static const ZorphyField<DecoratorParameter, String> name =
      ZorphyField<DecoratorParameter, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: DecoratorParameter.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<DecoratorParameter, String> type =
      ZorphyField<DecoratorParameter, String>(
        name: 'type',
        jsonKey: 'type',
        pointer: DecoratorParameter.typePointer,
        get: _getType,
        set: _setType,
      );

  static const ZorphyField<DecoratorParameter, int> position =
      ZorphyField<DecoratorParameter, int>(
        name: 'position',
        jsonKey: 'position',
        pointer: DecoratorParameter.positionPointer,
        get: _getPosition,
        set: _setPosition,
      );

  static const ZorphyField<DecoratorParameter, bool> isNamed =
      ZorphyField<DecoratorParameter, bool>(
        name: 'isNamed',
        jsonKey: 'isNamed',
        pointer: DecoratorParameter.isNamedPointer,
        get: _getIsNamed,
        set: _setIsNamed,
      );

  static const ZorphyField<DecoratorParameter, bool> isOptional =
      ZorphyField<DecoratorParameter, bool>(
        name: 'isOptional',
        jsonKey: 'isOptional',
        pointer: DecoratorParameter.isOptionalPointer,
        get: _getIsOptional,
        set: _setIsOptional,
      );

  static final List<ZorphyField<DecoratorParameter, Object?>> all =
      List.unmodifiable([
        name.asObject,
        type.asObject,
        position.asObject,
        isNamed.asObject,
        isOptional.asObject,
      ]);

  static String _getName(DecoratorParameter root) => root.name;

  static DecoratorParameter _setName(DecoratorParameter root, String value) =>
      root.copyWith(name: value);

  static String _getType(DecoratorParameter root) => root.type;

  static DecoratorParameter _setType(DecoratorParameter root, String value) =>
      root.copyWith(type: value);

  static int _getPosition(DecoratorParameter root) => root.position;

  static DecoratorParameter _setPosition(DecoratorParameter root, int value) =>
      root.copyWith(position: value);

  static bool _getIsNamed(DecoratorParameter root) => root.isNamed;

  static DecoratorParameter _setIsNamed(DecoratorParameter root, bool value) =>
      root.copyWith(isNamed: value);

  static bool _getIsOptional(DecoratorParameter root) => root.isOptional;

  static DecoratorParameter _setIsOptional(
    DecoratorParameter root,
    bool value,
  ) => root.copyWith(isOptional: value);
}

/// The reflection-free value descriptor for [DecoratorField] (arrrrny/zorphy#1167).
final class _DecoratorFieldDescriptor
    implements ZorphyValueDescriptor<DecoratorField> {
  const _DecoratorFieldDescriptor._();

  static final List<ZorphyDescriptorField<DecoratorField, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<DecoratorField, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<DecoratorField, Object?>(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    DecoratorField.namePointer,
    DecoratorField.typePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    DecoratorField.namePointer,
    DecoratorField.typePointer,
  ];

  String get typeName {
    return 'DecoratorField';
  }

  List<ZorphyDescriptorField<DecoratorField, Object?>> get fields {
    return [
      ZorphyDescriptorField<DecoratorField, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<DecoratorField, Object?>(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(DecoratorField entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<DecoratorField> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return DecoratorField.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<DecoratorField, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<DecoratorField, Object?>? _descriptorByPointer(
    String pointer,
  ) {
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

/// The reflection-free value descriptor for [DecoratorParameter] (arrrrny/zorphy#1167).
final class _DecoratorParameterDescriptor
    implements ZorphyValueDescriptor<DecoratorParameter> {
  const _DecoratorParameterDescriptor._();

  static final List<ZorphyDescriptorField<DecoratorParameter, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<DecoratorParameter, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<DecoratorParameter, Object?>(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as String),
    )),
    (ZorphyDescriptorField<DecoratorParameter, Object?>(
      'position',
      (entity) => entity.position,
      (entity, value) => entity.copyWith(position: value as int),
    )),
    (ZorphyDescriptorField<DecoratorParameter, Object?>(
      'isNamed',
      (entity) => entity.isNamed,
      (entity, value) => entity.copyWith(isNamed: value as bool),
    )),
    (ZorphyDescriptorField<DecoratorParameter, Object?>(
      'isOptional',
      (entity) => entity.isOptional,
      (entity, value) => entity.copyWith(isOptional: value as bool),
    )),
  ];

  static final List<String> _descriptorPointers = [
    DecoratorParameter.namePointer,
    DecoratorParameter.typePointer,
    DecoratorParameter.positionPointer,
    DecoratorParameter.isNamedPointer,
    DecoratorParameter.isOptionalPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    DecoratorParameter.namePointer,
    DecoratorParameter.typePointer,
    DecoratorParameter.positionPointer,
    DecoratorParameter.isNamedPointer,
    DecoratorParameter.isOptionalPointer,
  ];

  String get typeName {
    return 'DecoratorParameter';
  }

  List<ZorphyDescriptorField<DecoratorParameter, Object?>> get fields {
    return [
      ZorphyDescriptorField<DecoratorParameter, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<DecoratorParameter, Object?>(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as String),
      ),
      ZorphyDescriptorField<DecoratorParameter, Object?>(
        'position',
        (entity) => entity.position,
        (entity, value) => entity.copyWith(position: value as int),
      ),
      ZorphyDescriptorField<DecoratorParameter, Object?>(
        'isNamed',
        (entity) => entity.isNamed,
        (entity, value) => entity.copyWith(isNamed: value as bool),
      ),
      ZorphyDescriptorField<DecoratorParameter, Object?>(
        'isOptional',
        (entity) => entity.isOptional,
        (entity, value) => entity.copyWith(isOptional: value as bool),
      ),
    ];
  }

  Map<String, Object?> toWire(DecoratorParameter entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<DecoratorParameter> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return DecoratorParameter.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<DecoratorParameter, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<DecoratorParameter, Object?>?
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
