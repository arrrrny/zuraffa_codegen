// dart format width=80
part of 'configurable_operation_definition.dart';

// ignore_for_file: type=lint
final class ConfigurableOperationDefinition
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  ConfigurableOperationDefinition.fromTrusted({
    required List<ConfigArgDefinition> args,
    required this.code,
    required this.description,
  }) : args = List<ConfigArgDefinition>.unmodifiable(args);

  final List<ConfigArgDefinition> args;

  final String code;

  final String description;

  static const ConfigurableOperationDefinitionLenses lenses =
      ConfigurableOperationDefinitionLenses();

  static const ZorphyValueDescriptor<ConfigurableOperationDefinition>
  descriptor = _ConfigurableOperationDefinitionDescriptor._();

  static const String argsPointer = '/args';

  static const String codePointer = '/code';

  static const String descriptionPointer = '/description';

  ConfigurableOperationDefinitionCopyWith get copyWith =>
      _ConfigurableOperationDefinitionCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ConfigurableOperationDefinition &&
        ZorphyCollections.equals(this.args, other.args) &&
        this.code == other.code &&
        this.description == other.description;
  }

  @override
  int get hashCode =>
      Object.hashAll([ZorphyCollections.hash(args), code, description]);

  @override
  String toString() =>
      'ConfigurableOperationDefinition(args: ${args}, code: ${code}, description: ${description})';

  static ZorphyBoundaryResult<ConfigurableOperationDefinition> fromWire(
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
      return BoundaryErr<ConfigurableOperationDefinition>(
        targetType: 'ConfigurableOperationDefinition',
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
        if (!<String>{'args', 'code', 'description'}.contains(key)) {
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
    final Object? raw_args = rawMap['args'];
    List<ConfigArgDefinition>? _args;
    final list_args = _boundaryList(raw_args, argsPointer, violations);
    if (list_args != null) {
      final decoded_args = <ConfigArgDefinition>[];
      for (var i = 0; i < list_args.length; i++) {
        final path_args = argsPointer + '[$i]';
        final element_args = _boundaryObject(
          list_args[i],
          path_args,
          violations,
        );
        if (element_args != null) {
          ConfigArgDefinition.fromWire(
            element_args,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_args.add(value),
            (error) =>
                violations.addAll(_boundaryPrefix(error.violations, path_args)),
          );
        }
      }
      _args = decoded_args;
    }
    final Object? raw_code = rawMap['code'];
    final String? _code = _boundaryAs<String>(
      raw_code,
      codePointer,
      violations,
    );
    final Object? raw_description = rawMap['description'];
    final String? _description = _boundaryAs<String>(
      raw_description,
      descriptionPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<ConfigurableOperationDefinition>(
        targetType: 'ConfigurableOperationDefinition',
        violations: violations,
      );
    }
    return BoundaryOk<ConfigurableOperationDefinition>(
      ConfigurableOperationDefinition.fromTrusted(
        args: _args!,
        code: _code!,
        description: _description!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ConfigurableOperationDefinition',
      );
    }
    final map = <String, Object?>{};
    map['args'] = this.args
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['code'] = this.code;
    map['description'] = this.description;
    return map;
  }

  static ZorphyBoundaryResult<ConfigurableOperationDefinition> fromJson(
    Map<String, dynamic> json,
  ) {
    return ConfigurableOperationDefinition.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ConfigurableOperationDefinition].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ConfigurableOperationDefinition, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      argsPointer => ZorphyLens<ConfigurableOperationDefinition, Object?>(
        path: argsPointer,
        get: (root) => root.args,
        set: (root, value) =>
            root.copyWith(args: value as List<ConfigArgDefinition>),
      ),
      codePointer => ZorphyLens<ConfigurableOperationDefinition, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as String),
      ),
      descriptionPointer =>
        ZorphyLens<ConfigurableOperationDefinition, Object?>(
          path: descriptionPointer,
          get: (root) => root.description,
          set: (root, value) => root.copyWith(description: value as String),
        ),
      _ => null,
    };
  }
}

abstract interface class ConfigurableOperationDefinitionCopyWith {
  ConfigurableOperationDefinition call({
    List<ConfigArgDefinition>? args,
    String? code,
    String? description,
  });
}

final class _ConfigurableOperationDefinitionCopyWith
    implements ConfigurableOperationDefinitionCopyWith {
  const _ConfigurableOperationDefinitionCopyWith(this._value);

  final ConfigurableOperationDefinition _value;

  @override
  ConfigurableOperationDefinition call({
    Object? args,
    Object? code,
    Object? description,
  }) {
    _value;
    return ConfigurableOperationDefinition.fromTrusted(
      args: args == null ? _value.args : args as List<ConfigArgDefinition>,
      code: code == null ? _value.code : code as String,
      description: description == null
          ? _value.description
          : description as String,
    );
  }
}

class ConfigurableOperationDefinitionMockData {
  ConfigurableOperationDefinitionMockData._();

  static ConfigurableOperationDefinition single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ConfigurableOperationDefinitionMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ConfigurableOperationDefinition.fromTrusted(
      args: [
        ?ConfigArgDefinitionMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      code: 'code-${seed}',
      description: 'description-${seed}',
    );
  }

  static ConfigurableOperationDefinition? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ConfigurableOperationDefinition> list({int count = 10}) {
    return List<ConfigurableOperationDefinition>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ConfigurableOperationDefinitionWireFixtures {
  ConfigurableOperationDefinitionWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ConfigurableOperationDefinitionMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('args'));
    maps.add(Map<String, Object?>.of(base)..['args'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('code'));
    maps.add(Map<String, Object?>.of(base)..['code'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('description'));
    maps.add(Map<String, Object?>.of(base)..['description'] = 12345);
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

/// Typed lenses over [ConfigurableOperationDefinition] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ConfigurableOperationDefinition.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ConfigurableOperationDefinitionLenses {
  const ConfigurableOperationDefinitionLenses();

  ZorphyLens<ConfigurableOperationDefinition, List<ConfigArgDefinition>>
  get args =>
      const ZorphyLens<
        ConfigurableOperationDefinition,
        List<ConfigArgDefinition>
      >(
        path: ConfigurableOperationDefinition.argsPointer,
        get: _getArgs,
        set: _setArgs,
      );

  static List<ConfigArgDefinition> _getArgs(
    ConfigurableOperationDefinition root,
  ) => root.args;

  static ConfigurableOperationDefinition _setArgs(
    ConfigurableOperationDefinition root,
    List<ConfigArgDefinition> value,
  ) => root.copyWith(args: value);

  ZorphyLens<ConfigurableOperationDefinition, String> get code =>
      const ZorphyLens<ConfigurableOperationDefinition, String>(
        path: ConfigurableOperationDefinition.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(ConfigurableOperationDefinition root) => root.code;

  static ConfigurableOperationDefinition _setCode(
    ConfigurableOperationDefinition root,
    String value,
  ) => root.copyWith(code: value);

  ZorphyLens<ConfigurableOperationDefinition, String> get description =>
      const ZorphyLens<ConfigurableOperationDefinition, String>(
        path: ConfigurableOperationDefinition.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static String _getDescription(ConfigurableOperationDefinition root) =>
      root.description;

  static ConfigurableOperationDefinition _setDescription(
    ConfigurableOperationDefinition root,
    String value,
  ) => root.copyWith(description: value);
}

/// Typed field descriptors over [ConfigurableOperationDefinition] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ConfigurableOperationDefinitionFields.all`.
abstract final class ConfigurableOperationDefinitionFields {
  static const ZorphyField<
    ConfigurableOperationDefinition,
    List<ConfigArgDefinition>
  >
  args =
      ZorphyField<ConfigurableOperationDefinition, List<ConfigArgDefinition>>(
        name: 'args',
        jsonKey: 'args',
        pointer: ConfigurableOperationDefinition.argsPointer,
        get: _getArgs,
        set: _setArgs,
      );

  static const ZorphyField<ConfigurableOperationDefinition, String> code =
      ZorphyField<ConfigurableOperationDefinition, String>(
        name: 'code',
        jsonKey: 'code',
        pointer: ConfigurableOperationDefinition.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static const ZorphyField<ConfigurableOperationDefinition, String>
  description = ZorphyField<ConfigurableOperationDefinition, String>(
    name: 'description',
    jsonKey: 'description',
    pointer: ConfigurableOperationDefinition.descriptionPointer,
    get: _getDescription,
    set: _setDescription,
  );

  static final List<ZorphyField<ConfigurableOperationDefinition, Object?>> all =
      List.unmodifiable([args.asObject, code.asObject, description.asObject]);

  static List<ConfigArgDefinition> _getArgs(
    ConfigurableOperationDefinition root,
  ) => root.args;

  static ConfigurableOperationDefinition _setArgs(
    ConfigurableOperationDefinition root,
    List<ConfigArgDefinition> value,
  ) => root.copyWith(args: value);

  static String _getCode(ConfigurableOperationDefinition root) => root.code;

  static ConfigurableOperationDefinition _setCode(
    ConfigurableOperationDefinition root,
    String value,
  ) => root.copyWith(code: value);

  static String _getDescription(ConfigurableOperationDefinition root) =>
      root.description;

  static ConfigurableOperationDefinition _setDescription(
    ConfigurableOperationDefinition root,
    String value,
  ) => root.copyWith(description: value);
}

/// The reflection-free value descriptor for [ConfigurableOperationDefinition] (arrrrny/zorphy#1167).
final class _ConfigurableOperationDefinitionDescriptor
    implements ZorphyValueDescriptor<ConfigurableOperationDefinition> {
  const _ConfigurableOperationDefinitionDescriptor._();

  static final List<
    ZorphyDescriptorField<ConfigurableOperationDefinition, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<ConfigurableOperationDefinition, Object?>(
      'args',
      (entity) => entity.args,
      (entity, value) =>
          entity.copyWith(args: value as List<ConfigArgDefinition>),
    )),
    (ZorphyDescriptorField<ConfigurableOperationDefinition, Object?>(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
    (ZorphyDescriptorField<ConfigurableOperationDefinition, Object?>(
      'description',
      (entity) => entity.description,
      (entity, value) => entity.copyWith(description: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ConfigurableOperationDefinition.argsPointer,
    ConfigurableOperationDefinition.codePointer,
    ConfigurableOperationDefinition.descriptionPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ConfigurableOperationDefinition.argsPointer,
    ConfigurableOperationDefinition.codePointer,
    ConfigurableOperationDefinition.descriptionPointer,
  ];

  String get typeName {
    return 'ConfigurableOperationDefinition';
  }

  List<ZorphyDescriptorField<ConfigurableOperationDefinition, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<ConfigurableOperationDefinition, Object?>(
        'args',
        (entity) => entity.args,
        (entity, value) =>
            entity.copyWith(args: value as List<ConfigArgDefinition>),
      ),
      ZorphyDescriptorField<ConfigurableOperationDefinition, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      ZorphyDescriptorField<ConfigurableOperationDefinition, Object?>(
        'description',
        (entity) => entity.description,
        (entity, value) => entity.copyWith(description: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(ConfigurableOperationDefinition entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ConfigurableOperationDefinition> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ConfigurableOperationDefinition.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ConfigurableOperationDefinition, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<ConfigurableOperationDefinition, Object?>?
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
