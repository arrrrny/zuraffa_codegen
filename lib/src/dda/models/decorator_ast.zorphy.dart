// dart format width=80
part of 'decorator_ast.dart';

// ignore_for_file: UNNECESSARY_CAST
// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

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

final class DecoratorAST
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const DecoratorAST({
    required this.name,
    required this.decorators,
    this.fields = const [],
    this.methods = const [],
    this.kind = DecoratorKind.classDeclaration,
    this.origin,
  });

  DecoratorAST.fromTrusted({
    required this.name,
    required List<DecoratorAnnotation> decorators,
    List<DecoratorField> fields = const [],
    List<DecoratorMethod> methods = const [],
    this.kind = DecoratorKind.classDeclaration,
    this.origin,
  }) : decorators = List<DecoratorAnnotation>.unmodifiable(decorators),
       fields = List<DecoratorField>.unmodifiable(fields),
       methods = List<DecoratorMethod>.unmodifiable(methods);

  final String name;

  final List<DecoratorAnnotation> decorators;

  final List<DecoratorField> fields;

  final List<DecoratorMethod> methods;

  final DecoratorKind kind;

  final String? origin;

  static const DecoratorASTLenses lenses = DecoratorASTLenses();

  static const String namePointer = '/name';

  static const String decoratorsPointer = '/decorators';

  static const String fieldsPointer = '/fields';

  static const String methodsPointer = '/methods';

  static const String kindPointer = '/kind';

  static const String originPointer = '/origin';

  DecoratorASTCopyWith get copyWith => _DecoratorASTCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DecoratorAST &&
        this.name == other.name &&
        ZorphyCollections.equals(this.decorators, other.decorators) &&
        ZorphyCollections.equals(this.fields, other.fields) &&
        ZorphyCollections.equals(this.methods, other.methods) &&
        this.kind == other.kind &&
        this.origin == other.origin;
  }

  @override
  int get hashCode => Object.hashAll([
    name,
    ZorphyCollections.hash(decorators),
    ZorphyCollections.hash(fields),
    ZorphyCollections.hash(methods),
    kind,
    origin,
  ]);

  @override
  String toString() =>
      'DecoratorAST(name: ${name}, decorators: ${decorators}, fields: ${fields}, methods: ${methods}, kind: ${kind}, origin: ${origin})';

  static ZorphyBoundaryResult<DecoratorAST> fromWire(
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
      return BoundaryErr<DecoratorAST>(
        targetType: 'DecoratorAST',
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
          'decorators',
          'fields',
          'methods',
          'kind',
          'origin',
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
    final Object? raw_decorators = rawMap['decorators'];
    List<DecoratorAnnotation>? _decorators;
    final list_decorators = _boundaryList(
      raw_decorators,
      decoratorsPointer,
      violations,
    );
    if (list_decorators != null) {
      final decoded_decorators = <DecoratorAnnotation>[];
      for (var i = 0; i < list_decorators.length; i++) {
        final path_decorators = decoratorsPointer + '[$i]';
        final element_decorators = _boundaryAs<DecoratorAnnotation>(
          list_decorators[i],
          path_decorators,
          violations,
        );
        if (element_decorators != null) {
          decoded_decorators.add(element_decorators);
        }
      }
      _decorators = decoded_decorators;
    }
    final Object? raw_fields = rawMap['fields'];
    List<DecoratorField>? _fields;
    if (rawMap.containsKey('fields')) {
      final list_fields = _boundaryList(raw_fields, fieldsPointer, violations);
      if (list_fields != null) {
        final decoded_fields = <DecoratorField>[];
        for (var i = 0; i < list_fields.length; i++) {
          final path_fields = fieldsPointer + '[$i]';
          final element_fields = _boundaryObject(
            list_fields[i],
            path_fields,
            violations,
          );
          if (element_fields != null) {
            DecoratorField.fromWire(
              element_fields,
              mode: mode,
              depth: depth + 1,
              maxDepth: maxDepth,
            ).fold(
              (value) => decoded_fields.add(value),
              (error) => violations.addAll(
                _boundaryPrefix(error.violations, path_fields),
              ),
            );
          }
        }
        _fields = decoded_fields;
      }
    }
    final Object? raw_methods = rawMap['methods'];
    List<DecoratorMethod>? _methods;
    if (rawMap.containsKey('methods')) {
      final list_methods = _boundaryList(
        raw_methods,
        methodsPointer,
        violations,
      );
      if (list_methods != null) {
        final decoded_methods = <DecoratorMethod>[];
        for (var i = 0; i < list_methods.length; i++) {
          final path_methods = methodsPointer + '[$i]';
          final element_methods = _boundaryObject(
            list_methods[i],
            path_methods,
            violations,
          );
          if (element_methods != null) {
            DecoratorMethod.fromWire(
              element_methods,
              mode: mode,
              depth: depth + 1,
              maxDepth: maxDepth,
            ).fold(
              (value) => decoded_methods.add(value),
              (error) => violations.addAll(
                _boundaryPrefix(error.violations, path_methods),
              ),
            );
          }
        }
        _methods = decoded_methods;
      }
    }
    final Object? raw_kind = rawMap['kind'];
    DecoratorKind? _kind;
    if (rawMap.containsKey('kind')) {
      _kind = ZorphyPatchWire.enumByName<DecoratorKind>(
        DecoratorKind.values,
        raw_kind,
        kindPointer,
        violations,
      );
    }
    final Object? raw_origin = rawMap['origin'];
    String? _origin;
    if (raw_origin != null) {
      _origin = _boundaryAs<String>(raw_origin, originPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<DecoratorAST>(
        targetType: 'DecoratorAST',
        violations: violations,
      );
    }
    return BoundaryOk<DecoratorAST>(
      DecoratorAST.fromTrusted(
        name: _name!,
        decorators: _decorators!,
        fields: rawMap.containsKey('fields')
            ? _fields!
            : _zorphyDefault_fields(),
        methods: rawMap.containsKey('methods')
            ? _methods!
            : _zorphyDefault_methods(),
        kind: rawMap.containsKey('kind') ? _kind! : _zorphyDefault_kind(),
        origin: _origin,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding DecoratorAST',
      );
    }
    final map = <String, Object?>{};
    map['name'] = this.name;
    map['decorators'] = this.decorators;
    map['fields'] = this.fields
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['methods'] = this.methods
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['kind'] = this.kind.name;
    final _origin = this.origin;
    if (_origin != null) {
      map['origin'] = _origin;
    }
    return map;
  }

  static List<DecoratorField> _zorphyDefault_fields() {
    return const [];
  }

  static List<DecoratorMethod> _zorphyDefault_methods() {
    return const [];
  }

  static DecoratorKind _zorphyDefault_kind() {
    return DecoratorKind.classDeclaration;
  }

  static ZorphyBoundaryResult<DecoratorAST> fromJson(
    Map<String, dynamic> json,
  ) {
    return DecoratorAST.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [DecoratorAST].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<DecoratorAST, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      namePointer => ZorphyLens<DecoratorAST, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      decoratorsPointer => ZorphyLens<DecoratorAST, Object?>(
        path: decoratorsPointer,
        get: (root) => root.decorators,
        set: (root, value) =>
            root.copyWith(decorators: value as List<DecoratorAnnotation>),
      ),
      fieldsPointer => ZorphyLens<DecoratorAST, Object?>(
        path: fieldsPointer,
        get: (root) => root.fields,
        set: (root, value) =>
            root.copyWith(fields: value as List<DecoratorField>),
      ),
      methodsPointer => ZorphyLens<DecoratorAST, Object?>(
        path: methodsPointer,
        get: (root) => root.methods,
        set: (root, value) =>
            root.copyWith(methods: value as List<DecoratorMethod>),
      ),
      kindPointer => ZorphyLens<DecoratorAST, Object?>(
        path: kindPointer,
        get: (root) => root.kind,
        set: (root, value) => root.copyWith(kind: value as DecoratorKind),
      ),
      originPointer => ZorphyLens<DecoratorAST, Object?>(
        path: originPointer,
        get: (root) => root.origin,
        set: (root, value) => root.copyWith(origin: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class DecoratorASTCopyWith {
  DecoratorAST call({
    String? name,
    List<DecoratorAnnotation>? decorators,
    List<DecoratorField>? fields,
    List<DecoratorMethod>? methods,
    DecoratorKind? kind,
    String? origin,
  });
}

final class _DecoratorASTCopyWith implements DecoratorASTCopyWith {
  const _DecoratorASTCopyWith(this._value);

  final DecoratorAST _value;

  @override
  DecoratorAST call({
    Object? name,
    Object? decorators,
    Object? fields,
    Object? methods,
    Object? kind,
    Object? origin = _sentinel,
  }) {
    _value;
    return DecoratorAST.fromTrusted(
      name: name == null ? _value.name : name as String,
      decorators: decorators == null
          ? _value.decorators
          : decorators as List<DecoratorAnnotation>,
      fields: fields == null ? _value.fields : fields as List<DecoratorField>,
      methods: methods == null
          ? _value.methods
          : methods as List<DecoratorMethod>,
      kind: kind == null ? _value.kind : kind as DecoratorKind,
      origin: _zorphyCopyWithIdentical(origin, _sentinel)
          ? _value.origin
          : origin as String?,
    );
  }
}

class DecoratorASTMockData {
  DecoratorASTMockData._();

  static DecoratorAST single({int seed = 0, int depth = 0}) {
    return DecoratorAST.fromTrusted(
      name: 'name-${seed}',
      decorators: [],
      fields: [],
      methods: [],
      kind: DecoratorKind.values[seed % DecoratorKind.values.length],
      origin: 'origin-${seed}',
    );
  }

  static DecoratorAST? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<DecoratorAST> list({int count = 10}) {
    return List<DecoratorAST>.generate(count, (index) => single(seed: index));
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

final class DecoratorMethod
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const DecoratorMethod({
    required this.name,
    required this.returnType,
    this.parameters = const [],
    this.annotations = const [],
  });

  DecoratorMethod.fromTrusted({
    required this.name,
    required this.returnType,
    List<DecoratorParameter> parameters = const [],
    List<DecoratorAnnotation> annotations = const [],
  }) : parameters = List<DecoratorParameter>.unmodifiable(parameters),
       annotations = List<DecoratorAnnotation>.unmodifiable(annotations);

  final String name;

  final String returnType;

  final List<DecoratorParameter> parameters;

  final List<DecoratorAnnotation> annotations;

  static const DecoratorMethodLenses lenses = DecoratorMethodLenses();

  static const String namePointer = '/name';

  static const String returnTypePointer = '/returnType';

  static const String parametersPointer = '/parameters';

  static const String annotationsPointer = '/annotations';

  DecoratorMethodCopyWith get copyWith => _DecoratorMethodCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DecoratorMethod &&
        this.name == other.name &&
        this.returnType == other.returnType &&
        ZorphyCollections.equals(this.parameters, other.parameters) &&
        ZorphyCollections.equals(this.annotations, other.annotations);
  }

  @override
  int get hashCode => Object.hashAll([
    name,
    returnType,
    ZorphyCollections.hash(parameters),
    ZorphyCollections.hash(annotations),
  ]);

  @override
  String toString() =>
      'DecoratorMethod(name: ${name}, returnType: ${returnType}, parameters: ${parameters}, annotations: ${annotations})';

  static ZorphyBoundaryResult<DecoratorMethod> fromWire(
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
      return BoundaryErr<DecoratorMethod>(
        targetType: 'DecoratorMethod',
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
          'returnType',
          'parameters',
          'annotations',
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
    final Object? raw_returnType = rawMap['returnType'];
    final String? _returnType = _boundaryAs<String>(
      raw_returnType,
      returnTypePointer,
      violations,
    );
    final Object? raw_parameters = rawMap['parameters'];
    List<DecoratorParameter>? _parameters;
    if (rawMap.containsKey('parameters')) {
      final list_parameters = _boundaryList(
        raw_parameters,
        parametersPointer,
        violations,
      );
      if (list_parameters != null) {
        final decoded_parameters = <DecoratorParameter>[];
        for (var i = 0; i < list_parameters.length; i++) {
          final path_parameters = parametersPointer + '[$i]';
          final element_parameters = _boundaryObject(
            list_parameters[i],
            path_parameters,
            violations,
          );
          if (element_parameters != null) {
            DecoratorParameter.fromWire(
              element_parameters,
              mode: mode,
              depth: depth + 1,
              maxDepth: maxDepth,
            ).fold(
              (value) => decoded_parameters.add(value),
              (error) => violations.addAll(
                _boundaryPrefix(error.violations, path_parameters),
              ),
            );
          }
        }
        _parameters = decoded_parameters;
      }
    }
    final Object? raw_annotations = rawMap['annotations'];
    List<DecoratorAnnotation>? _annotations;
    if (rawMap.containsKey('annotations')) {
      final list_annotations = _boundaryList(
        raw_annotations,
        annotationsPointer,
        violations,
      );
      if (list_annotations != null) {
        final decoded_annotations = <DecoratorAnnotation>[];
        for (var i = 0; i < list_annotations.length; i++) {
          final path_annotations = annotationsPointer + '[$i]';
          final element_annotations = _boundaryAs<DecoratorAnnotation>(
            list_annotations[i],
            path_annotations,
            violations,
          );
          if (element_annotations != null) {
            decoded_annotations.add(element_annotations);
          }
        }
        _annotations = decoded_annotations;
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<DecoratorMethod>(
        targetType: 'DecoratorMethod',
        violations: violations,
      );
    }
    return BoundaryOk<DecoratorMethod>(
      DecoratorMethod.fromTrusted(
        name: _name!,
        returnType: _returnType!,
        parameters: rawMap.containsKey('parameters')
            ? _parameters!
            : _zorphyDefault_parameters(),
        annotations: rawMap.containsKey('annotations')
            ? _annotations!
            : _zorphyDefault_annotations(),
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding DecoratorMethod',
      );
    }
    final map = <String, Object?>{};
    map['name'] = this.name;
    map['returnType'] = this.returnType;
    map['parameters'] = this.parameters
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['annotations'] = this.annotations;
    return map;
  }

  static List<DecoratorParameter> _zorphyDefault_parameters() {
    return const [];
  }

  static List<DecoratorAnnotation> _zorphyDefault_annotations() {
    return const [];
  }

  static ZorphyBoundaryResult<DecoratorMethod> fromJson(
    Map<String, dynamic> json,
  ) {
    return DecoratorMethod.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [DecoratorMethod].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<DecoratorMethod, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      namePointer => ZorphyLens<DecoratorMethod, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      returnTypePointer => ZorphyLens<DecoratorMethod, Object?>(
        path: returnTypePointer,
        get: (root) => root.returnType,
        set: (root, value) => root.copyWith(returnType: value as String),
      ),
      parametersPointer => ZorphyLens<DecoratorMethod, Object?>(
        path: parametersPointer,
        get: (root) => root.parameters,
        set: (root, value) =>
            root.copyWith(parameters: value as List<DecoratorParameter>),
      ),
      annotationsPointer => ZorphyLens<DecoratorMethod, Object?>(
        path: annotationsPointer,
        get: (root) => root.annotations,
        set: (root, value) =>
            root.copyWith(annotations: value as List<DecoratorAnnotation>),
      ),
      _ => null,
    };
  }
}

abstract interface class DecoratorMethodCopyWith {
  DecoratorMethod call({
    String? name,
    String? returnType,
    List<DecoratorParameter>? parameters,
    List<DecoratorAnnotation>? annotations,
  });
}

final class _DecoratorMethodCopyWith implements DecoratorMethodCopyWith {
  const _DecoratorMethodCopyWith(this._value);

  final DecoratorMethod _value;

  @override
  DecoratorMethod call({
    Object? name,
    Object? returnType,
    Object? parameters,
    Object? annotations,
  }) {
    _value;
    return DecoratorMethod.fromTrusted(
      name: name == null ? _value.name : name as String,
      returnType: returnType == null ? _value.returnType : returnType as String,
      parameters: parameters == null
          ? _value.parameters
          : parameters as List<DecoratorParameter>,
      annotations: annotations == null
          ? _value.annotations
          : annotations as List<DecoratorAnnotation>,
    );
  }
}

class DecoratorMethodMockData {
  DecoratorMethodMockData._();

  static DecoratorMethod single({int seed = 0, int depth = 0}) {
    return DecoratorMethod.fromTrusted(
      name: 'name-${seed}',
      returnType: 'returntype-${seed}',
      parameters: [],
      annotations: [],
    );
  }

  static DecoratorMethod? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<DecoratorMethod> list({int count = 10}) {
    return List<DecoratorMethod>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

String _boundaryDescribe(Object? value) {
  if (value == null) return 'null';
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
  if (value is T) return value;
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
  if (value is Map<String, Object?>) return value;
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
  if (value is List<Object?>) return value;
  if (value is List) return List<Object?>.of(value);
  violations.add(
    FieldViolation(
      path: path,
      expected: 'List<Object?>',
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

/// Typed lenses over [DecoratorAST] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `DecoratorAST.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class DecoratorASTLenses {
  const DecoratorASTLenses();

  ZorphyLens<DecoratorAST, String> get name =>
      const ZorphyLens<DecoratorAST, String>(
        path: DecoratorAST.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(DecoratorAST root) => root.name;

  static DecoratorAST _setName(DecoratorAST root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<DecoratorAST, List<DecoratorAnnotation>> get decorators =>
      const ZorphyLens<DecoratorAST, List<DecoratorAnnotation>>(
        path: DecoratorAST.decoratorsPointer,
        get: _getDecorators,
        set: _setDecorators,
      );

  static List<DecoratorAnnotation> _getDecorators(DecoratorAST root) =>
      root.decorators;

  static DecoratorAST _setDecorators(
    DecoratorAST root,
    List<DecoratorAnnotation> value,
  ) => root.copyWith(decorators: value);

  ZorphyLens<DecoratorAST, List<DecoratorField>> get fields =>
      const ZorphyLens<DecoratorAST, List<DecoratorField>>(
        path: DecoratorAST.fieldsPointer,
        get: _getFields,
        set: _setFields,
      );

  static List<DecoratorField> _getFields(DecoratorAST root) => root.fields;

  static DecoratorAST _setFields(
    DecoratorAST root,
    List<DecoratorField> value,
  ) => root.copyWith(fields: value);

  ZorphyLens<DecoratorAST, List<DecoratorMethod>> get methods =>
      const ZorphyLens<DecoratorAST, List<DecoratorMethod>>(
        path: DecoratorAST.methodsPointer,
        get: _getMethods,
        set: _setMethods,
      );

  static List<DecoratorMethod> _getMethods(DecoratorAST root) => root.methods;

  static DecoratorAST _setMethods(
    DecoratorAST root,
    List<DecoratorMethod> value,
  ) => root.copyWith(methods: value);

  ZorphyLens<DecoratorAST, DecoratorKind> get kind =>
      const ZorphyLens<DecoratorAST, DecoratorKind>(
        path: DecoratorAST.kindPointer,
        get: _getKind,
        set: _setKind,
      );

  static DecoratorKind _getKind(DecoratorAST root) => root.kind;

  static DecoratorAST _setKind(DecoratorAST root, DecoratorKind value) =>
      root.copyWith(kind: value);

  ZorphyLens<DecoratorAST, String?> get origin =>
      const ZorphyLens<DecoratorAST, String?>(
        path: DecoratorAST.originPointer,
        get: _getOrigin,
        set: _setOrigin,
      );

  static String? _getOrigin(DecoratorAST root) => root.origin;

  static DecoratorAST _setOrigin(DecoratorAST root, String? value) =>
      root.copyWith(origin: value);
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

/// Typed lenses over [DecoratorMethod] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `DecoratorMethod.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class DecoratorMethodLenses {
  const DecoratorMethodLenses();

  ZorphyLens<DecoratorMethod, String> get name =>
      const ZorphyLens<DecoratorMethod, String>(
        path: DecoratorMethod.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(DecoratorMethod root) => root.name;

  static DecoratorMethod _setName(DecoratorMethod root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<DecoratorMethod, String> get returnType =>
      const ZorphyLens<DecoratorMethod, String>(
        path: DecoratorMethod.returnTypePointer,
        get: _getReturnType,
        set: _setReturnType,
      );

  static String _getReturnType(DecoratorMethod root) => root.returnType;

  static DecoratorMethod _setReturnType(DecoratorMethod root, String value) =>
      root.copyWith(returnType: value);

  ZorphyLens<DecoratorMethod, List<DecoratorParameter>> get parameters =>
      const ZorphyLens<DecoratorMethod, List<DecoratorParameter>>(
        path: DecoratorMethod.parametersPointer,
        get: _getParameters,
        set: _setParameters,
      );

  static List<DecoratorParameter> _getParameters(DecoratorMethod root) =>
      root.parameters;

  static DecoratorMethod _setParameters(
    DecoratorMethod root,
    List<DecoratorParameter> value,
  ) => root.copyWith(parameters: value);

  ZorphyLens<DecoratorMethod, List<DecoratorAnnotation>> get annotations =>
      const ZorphyLens<DecoratorMethod, List<DecoratorAnnotation>>(
        path: DecoratorMethod.annotationsPointer,
        get: _getAnnotations,
        set: _setAnnotations,
      );

  static List<DecoratorAnnotation> _getAnnotations(DecoratorMethod root) =>
      root.annotations;

  static DecoratorMethod _setAnnotations(
    DecoratorMethod root,
    List<DecoratorAnnotation> value,
  ) => root.copyWith(annotations: value);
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

/// Typed field descriptors over [DecoratorAST] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `DecoratorASTFields.all`.
abstract final class DecoratorASTFields {
  static const ZorphyField<DecoratorAST, String> name =
      ZorphyField<DecoratorAST, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: DecoratorAST.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<DecoratorAST, List<DecoratorAnnotation>> decorators =
      ZorphyField<DecoratorAST, List<DecoratorAnnotation>>(
        name: 'decorators',
        jsonKey: 'decorators',
        pointer: DecoratorAST.decoratorsPointer,
        get: _getDecorators,
        set: _setDecorators,
      );

  static const ZorphyField<DecoratorAST, List<DecoratorField>> fields =
      ZorphyField<DecoratorAST, List<DecoratorField>>(
        name: 'fields',
        jsonKey: 'fields',
        pointer: DecoratorAST.fieldsPointer,
        get: _getFields,
        set: _setFields,
      );

  static const ZorphyField<DecoratorAST, List<DecoratorMethod>> methods =
      ZorphyField<DecoratorAST, List<DecoratorMethod>>(
        name: 'methods',
        jsonKey: 'methods',
        pointer: DecoratorAST.methodsPointer,
        get: _getMethods,
        set: _setMethods,
      );

  static const ZorphyField<DecoratorAST, DecoratorKind> kind =
      ZorphyField<DecoratorAST, DecoratorKind>(
        name: 'kind',
        jsonKey: 'kind',
        pointer: DecoratorAST.kindPointer,
        get: _getKind,
        set: _setKind,
      );

  static const ZorphyField<DecoratorAST, String?> origin =
      ZorphyField<DecoratorAST, String?>(
        name: 'origin',
        jsonKey: 'origin',
        pointer: DecoratorAST.originPointer,
        get: _getOrigin,
        set: _setOrigin,
      );

  static final List<ZorphyField<DecoratorAST, Object?>> all = List.unmodifiable(
    [
      name.asObject,
      decorators.asObject,
      fields.asObject,
      methods.asObject,
      kind.asObject,
      origin.asObject,
    ],
  );

  static String _getName(DecoratorAST root) => root.name;

  static DecoratorAST _setName(DecoratorAST root, String value) =>
      root.copyWith(name: value);

  static List<DecoratorAnnotation> _getDecorators(DecoratorAST root) =>
      root.decorators;

  static DecoratorAST _setDecorators(
    DecoratorAST root,
    List<DecoratorAnnotation> value,
  ) => root.copyWith(decorators: value);

  static List<DecoratorField> _getFields(DecoratorAST root) => root.fields;

  static DecoratorAST _setFields(
    DecoratorAST root,
    List<DecoratorField> value,
  ) => root.copyWith(fields: value);

  static List<DecoratorMethod> _getMethods(DecoratorAST root) => root.methods;

  static DecoratorAST _setMethods(
    DecoratorAST root,
    List<DecoratorMethod> value,
  ) => root.copyWith(methods: value);

  static DecoratorKind _getKind(DecoratorAST root) => root.kind;

  static DecoratorAST _setKind(DecoratorAST root, DecoratorKind value) =>
      root.copyWith(kind: value);

  static String? _getOrigin(DecoratorAST root) => root.origin;

  static DecoratorAST _setOrigin(DecoratorAST root, String? value) =>
      root.copyWith(origin: value);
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

/// Typed field descriptors over [DecoratorMethod] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `DecoratorMethodFields.all`.
abstract final class DecoratorMethodFields {
  static const ZorphyField<DecoratorMethod, String> name =
      ZorphyField<DecoratorMethod, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: DecoratorMethod.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<DecoratorMethod, String> returnType =
      ZorphyField<DecoratorMethod, String>(
        name: 'returnType',
        jsonKey: 'returnType',
        pointer: DecoratorMethod.returnTypePointer,
        get: _getReturnType,
        set: _setReturnType,
      );

  static const ZorphyField<DecoratorMethod, List<DecoratorParameter>>
  parameters = ZorphyField<DecoratorMethod, List<DecoratorParameter>>(
    name: 'parameters',
    jsonKey: 'parameters',
    pointer: DecoratorMethod.parametersPointer,
    get: _getParameters,
    set: _setParameters,
  );

  static const ZorphyField<DecoratorMethod, List<DecoratorAnnotation>>
  annotations = ZorphyField<DecoratorMethod, List<DecoratorAnnotation>>(
    name: 'annotations',
    jsonKey: 'annotations',
    pointer: DecoratorMethod.annotationsPointer,
    get: _getAnnotations,
    set: _setAnnotations,
  );

  static final List<ZorphyField<DecoratorMethod, Object?>> all =
      List.unmodifiable([
        name.asObject,
        returnType.asObject,
        parameters.asObject,
        annotations.asObject,
      ]);

  static String _getName(DecoratorMethod root) => root.name;

  static DecoratorMethod _setName(DecoratorMethod root, String value) =>
      root.copyWith(name: value);

  static String _getReturnType(DecoratorMethod root) => root.returnType;

  static DecoratorMethod _setReturnType(DecoratorMethod root, String value) =>
      root.copyWith(returnType: value);

  static List<DecoratorParameter> _getParameters(DecoratorMethod root) =>
      root.parameters;

  static DecoratorMethod _setParameters(
    DecoratorMethod root,
    List<DecoratorParameter> value,
  ) => root.copyWith(parameters: value);

  static List<DecoratorAnnotation> _getAnnotations(DecoratorMethod root) =>
      root.annotations;

  static DecoratorMethod _setAnnotations(
    DecoratorMethod root,
    List<DecoratorAnnotation> value,
  ) => root.copyWith(annotations: value);
}
