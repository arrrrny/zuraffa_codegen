// dart format width=80
part of 'configurable_operation_input.dart';

// ignore_for_file: type=lint
final class ConfigurableOperationInput
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  ConfigurableOperationInput.fromTrusted({
    required List<ConfigArgInput> arguments,
    required this.code,
  }) : arguments = List<ConfigArgInput>.unmodifiable(arguments);

  final List<ConfigArgInput> arguments;

  final String code;

  static const ConfigurableOperationInputLenses lenses =
      ConfigurableOperationInputLenses();

  static const ZorphyValueDescriptor<ConfigurableOperationInput> descriptor =
      _ConfigurableOperationInputDescriptor._();

  static const String argumentsPointer = '/arguments';

  static const String codePointer = '/code';

  ConfigurableOperationInputCopyWith get copyWith =>
      _ConfigurableOperationInputCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ConfigurableOperationInput &&
        ZorphyCollections.equals(this.arguments, other.arguments) &&
        this.code == other.code;
  }

  @override
  int get hashCode => Object.hashAll([ZorphyCollections.hash(arguments), code]);

  @override
  String toString() =>
      'ConfigurableOperationInput(arguments: ${arguments}, code: ${code})';

  static ZorphyBoundaryResult<ConfigurableOperationInput> fromWire(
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
      return BoundaryErr<ConfigurableOperationInput>(
        targetType: 'ConfigurableOperationInput',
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
        if (!<String>{'arguments', 'code'}.contains(key)) {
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
    final Object? raw_arguments = rawMap['arguments'];
    List<ConfigArgInput>? _arguments;
    final list_arguments = _boundaryList(
      raw_arguments,
      argumentsPointer,
      violations,
    );
    if (list_arguments != null) {
      final decoded_arguments = <ConfigArgInput>[];
      for (var i = 0; i < list_arguments.length; i++) {
        final path_arguments = argumentsPointer + '[$i]';
        final element_arguments = _boundaryObject(
          list_arguments[i],
          path_arguments,
          violations,
        );
        if (element_arguments != null) {
          ConfigArgInput.fromWire(
            element_arguments,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_arguments.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_arguments),
            ),
          );
        }
      }
      _arguments = decoded_arguments;
    }
    final Object? raw_code = rawMap['code'];
    final String? _code = _boundaryAs<String>(
      raw_code,
      codePointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<ConfigurableOperationInput>(
        targetType: 'ConfigurableOperationInput',
        violations: violations,
      );
    }
    return BoundaryOk<ConfigurableOperationInput>(
      ConfigurableOperationInput.fromTrusted(
        arguments: _arguments!,
        code: _code!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ConfigurableOperationInput',
      );
    }
    final map = <String, Object?>{};
    map['arguments'] = this.arguments
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['code'] = this.code;
    return map;
  }

  static ZorphyBoundaryResult<ConfigurableOperationInput> fromJson(
    Map<String, dynamic> json,
  ) {
    return ConfigurableOperationInput.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ConfigurableOperationInput].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ConfigurableOperationInput, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      argumentsPointer => ZorphyLens<ConfigurableOperationInput, Object?>(
        path: argumentsPointer,
        get: (root) => root.arguments,
        set: (root, value) =>
            root.copyWith(arguments: value as List<ConfigArgInput>),
      ),
      codePointer => ZorphyLens<ConfigurableOperationInput, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class ConfigurableOperationInputCopyWith {
  ConfigurableOperationInput call({
    List<ConfigArgInput>? arguments,
    String? code,
  });
}

final class _ConfigurableOperationInputCopyWith
    implements ConfigurableOperationInputCopyWith {
  const _ConfigurableOperationInputCopyWith(this._value);

  final ConfigurableOperationInput _value;

  @override
  ConfigurableOperationInput call({Object? arguments, Object? code}) {
    _value;
    return ConfigurableOperationInput.fromTrusted(
      arguments: arguments == null
          ? _value.arguments
          : arguments as List<ConfigArgInput>,
      code: code == null ? _value.code : code as String,
    );
  }
}

class ConfigurableOperationInputMockData {
  ConfigurableOperationInputMockData._();

  static ConfigurableOperationInput single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ConfigurableOperationInputMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ConfigurableOperationInput.fromTrusted(
      arguments: [
        ?ConfigArgInputMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      code: 'code-${seed}',
    );
  }

  static ConfigurableOperationInput? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ConfigurableOperationInput> list({int count = 10}) {
    return List<ConfigurableOperationInput>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ConfigurableOperationInputWireFixtures {
  ConfigurableOperationInputWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ConfigurableOperationInputMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('arguments'));
    maps.add(Map<String, Object?>.of(base)..['arguments'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('code'));
    maps.add(Map<String, Object?>.of(base)..['code'] = 12345);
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

/// Typed lenses over [ConfigurableOperationInput] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ConfigurableOperationInput.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ConfigurableOperationInputLenses {
  const ConfigurableOperationInputLenses();

  ZorphyLens<ConfigurableOperationInput, List<ConfigArgInput>> get arguments =>
      const ZorphyLens<ConfigurableOperationInput, List<ConfigArgInput>>(
        path: ConfigurableOperationInput.argumentsPointer,
        get: _getArguments,
        set: _setArguments,
      );

  static List<ConfigArgInput> _getArguments(ConfigurableOperationInput root) =>
      root.arguments;

  static ConfigurableOperationInput _setArguments(
    ConfigurableOperationInput root,
    List<ConfigArgInput> value,
  ) => root.copyWith(arguments: value);

  ZorphyLens<ConfigurableOperationInput, String> get code =>
      const ZorphyLens<ConfigurableOperationInput, String>(
        path: ConfigurableOperationInput.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(ConfigurableOperationInput root) => root.code;

  static ConfigurableOperationInput _setCode(
    ConfigurableOperationInput root,
    String value,
  ) => root.copyWith(code: value);
}

/// Typed field descriptors over [ConfigurableOperationInput] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ConfigurableOperationInputFields.all`.
abstract final class ConfigurableOperationInputFields {
  static const ZorphyField<ConfigurableOperationInput, List<ConfigArgInput>>
  arguments = ZorphyField<ConfigurableOperationInput, List<ConfigArgInput>>(
    name: 'arguments',
    jsonKey: 'arguments',
    pointer: ConfigurableOperationInput.argumentsPointer,
    get: _getArguments,
    set: _setArguments,
  );

  static const ZorphyField<ConfigurableOperationInput, String> code =
      ZorphyField<ConfigurableOperationInput, String>(
        name: 'code',
        jsonKey: 'code',
        pointer: ConfigurableOperationInput.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static final List<ZorphyField<ConfigurableOperationInput, Object?>> all =
      List.unmodifiable([arguments.asObject, code.asObject]);

  static List<ConfigArgInput> _getArguments(ConfigurableOperationInput root) =>
      root.arguments;

  static ConfigurableOperationInput _setArguments(
    ConfigurableOperationInput root,
    List<ConfigArgInput> value,
  ) => root.copyWith(arguments: value);

  static String _getCode(ConfigurableOperationInput root) => root.code;

  static ConfigurableOperationInput _setCode(
    ConfigurableOperationInput root,
    String value,
  ) => root.copyWith(code: value);
}

/// The reflection-free value descriptor for [ConfigurableOperationInput] (arrrrny/zorphy#1167).
final class _ConfigurableOperationInputDescriptor
    implements ZorphyValueDescriptor<ConfigurableOperationInput> {
  const _ConfigurableOperationInputDescriptor._();

  static final List<ZorphyDescriptorField<ConfigurableOperationInput, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ConfigurableOperationInput, Object?>(
      'arguments',
      (entity) => entity.arguments,
      (entity, value) =>
          entity.copyWith(arguments: value as List<ConfigArgInput>),
    )),
    (ZorphyDescriptorField<ConfigurableOperationInput, Object?>(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ConfigurableOperationInput.argumentsPointer,
    ConfigurableOperationInput.codePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ConfigurableOperationInput.argumentsPointer,
    ConfigurableOperationInput.codePointer,
  ];

  String get typeName {
    return 'ConfigurableOperationInput';
  }

  List<ZorphyDescriptorField<ConfigurableOperationInput, Object?>> get fields {
    return [
      ZorphyDescriptorField<ConfigurableOperationInput, Object?>(
        'arguments',
        (entity) => entity.arguments,
        (entity, value) =>
            entity.copyWith(arguments: value as List<ConfigArgInput>),
      ),
      ZorphyDescriptorField<ConfigurableOperationInput, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(ConfigurableOperationInput entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ConfigurableOperationInput> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ConfigurableOperationInput.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ConfigurableOperationInput, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<ConfigurableOperationInput, Object?>?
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
