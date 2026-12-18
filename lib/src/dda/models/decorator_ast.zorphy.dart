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
  });

  const DecoratorParameter.fromTrusted({
    required this.name,
    required this.type,
    required this.position,
  });

  final String name;

  final String type;

  final int position;

  static const DecoratorParameterLenses lenses = DecoratorParameterLenses();

  static const ZorphyValueDescriptor<DecoratorParameter> descriptor =
      _DecoratorParameterDescriptor._();

  static const String namePointer = '/name';

  static const String typePointer = '/type';

  static const String positionPointer = '/position';

  DecoratorParameterCopyWith get copyWith => _DecoratorParameterCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DecoratorParameter &&
        this.name == other.name &&
        this.type == other.type &&
        this.position == other.position;
  }

  @override
  int get hashCode => Object.hashAll([name, type, position]);

  @override
  String toString() =>
      'DecoratorParameter(name: ${name}, type: ${type}, position: ${position})';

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
        if (!<String>{'name', 'type', 'position'}.contains(key)) {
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
    return map;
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
      _ => null,
    };
  }
}

abstract interface class DecoratorParameterCopyWith {
  DecoratorParameter call({String? name, String? type, int? position});
}

final class _DecoratorParameterCopyWith implements DecoratorParameterCopyWith {
  const _DecoratorParameterCopyWith(this._value);

  final DecoratorParameter _value;

  @override
  DecoratorParameter call({Object? name, Object? type, Object? position}) {
    _value;
    return DecoratorParameter.fromTrusted(
      name: name == null ? _value.name : name as String,
      type: type == null ? _value.type : type as String,
      position: position == null ? _value.position : position as int,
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

  static final List<ZorphyField<DecoratorParameter, Object?>> all =
      List.unmodifiable([name.asObject, type.asObject, position.asObject]);

  static String _getName(DecoratorParameter root) => root.name;

  static DecoratorParameter _setName(DecoratorParameter root, String value) =>
      root.copyWith(name: value);

  static String _getType(DecoratorParameter root) => root.type;

  static DecoratorParameter _setType(DecoratorParameter root, String value) =>
      root.copyWith(type: value);

  static int _getPosition(DecoratorParameter root) => root.position;

  static DecoratorParameter _setPosition(DecoratorParameter root, int value) =>
      root.copyWith(position: value);
}

/// The reflection-free value descriptor for [DecoratorField] (arrrrny/zorphy#1167).
final class _DecoratorFieldDescriptor
    implements ZorphyValueDescriptor<DecoratorField> {
  const _DecoratorFieldDescriptor._();

  String get typeName {
    return 'DecoratorField';
  }

  List<Field<DecoratorField, Object?>> get fields {
    return [
      Field<DecoratorField, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      Field<DecoratorField, Object?>(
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

  Field<DecoratorField, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}

/// The reflection-free value descriptor for [DecoratorParameter] (arrrrny/zorphy#1167).
final class _DecoratorParameterDescriptor
    implements ZorphyValueDescriptor<DecoratorParameter> {
  const _DecoratorParameterDescriptor._();

  String get typeName {
    return 'DecoratorParameter';
  }

  List<Field<DecoratorParameter, Object?>> get fields {
    return [
      Field<DecoratorParameter, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      Field<DecoratorParameter, Object?>(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as String),
      ),
      Field<DecoratorParameter, Object?>(
        'position',
        (entity) => entity.position,
        (entity, value) => entity.copyWith(position: value as int),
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

  Field<DecoratorParameter, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}
