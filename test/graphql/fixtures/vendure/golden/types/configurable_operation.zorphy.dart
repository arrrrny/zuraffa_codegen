// dart format width=80
part of 'configurable_operation.dart';

// ignore_for_file: type=lint
final class ConfigurableOperation
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  ConfigurableOperation.fromTrusted({
    required List<ConfigArg> args,
    required this.code,
  }) : args = List<ConfigArg>.unmodifiable(args);

  final List<ConfigArg> args;

  final String code;

  static const ConfigurableOperationLenses lenses =
      ConfigurableOperationLenses();

  static const ZorphyValueDescriptor<ConfigurableOperation> descriptor =
      _ConfigurableOperationDescriptor._();

  static const String argsPointer = '/args';

  static const String codePointer = '/code';

  ConfigurableOperationCopyWith get copyWith =>
      _ConfigurableOperationCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ConfigurableOperation &&
        ZorphyCollections.equals(this.args, other.args) &&
        this.code == other.code;
  }

  @override
  int get hashCode => Object.hashAll([ZorphyCollections.hash(args), code]);

  @override
  String toString() => 'ConfigurableOperation(args: ${args}, code: ${code})';

  static ZorphyBoundaryResult<ConfigurableOperation> fromWire(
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
      return BoundaryErr<ConfigurableOperation>(
        targetType: 'ConfigurableOperation',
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
        if (!<String>{'args', 'code'}.contains(key)) {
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
    List<ConfigArg>? _args;
    final list_args = _boundaryList(raw_args, argsPointer, violations);
    if (list_args != null) {
      final decoded_args = <ConfigArg>[];
      for (var i = 0; i < list_args.length; i++) {
        final path_args = argsPointer + '[$i]';
        final element_args = _boundaryObject(
          list_args[i],
          path_args,
          violations,
        );
        if (element_args != null) {
          ConfigArg.fromWire(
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
    if (violations.isNotEmpty) {
      return BoundaryErr<ConfigurableOperation>(
        targetType: 'ConfigurableOperation',
        violations: violations,
      );
    }
    return BoundaryOk<ConfigurableOperation>(
      ConfigurableOperation.fromTrusted(args: _args!, code: _code!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ConfigurableOperation',
      );
    }
    final map = <String, Object?>{};
    map['args'] = this.args
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['code'] = this.code;
    return map;
  }

  static ZorphyBoundaryResult<ConfigurableOperation> fromJson(
    Map<String, dynamic> json,
  ) {
    return ConfigurableOperation.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ConfigurableOperation].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ConfigurableOperation, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      argsPointer => ZorphyLens<ConfigurableOperation, Object?>(
        path: argsPointer,
        get: (root) => root.args,
        set: (root, value) => root.copyWith(args: value as List<ConfigArg>),
      ),
      codePointer => ZorphyLens<ConfigurableOperation, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class ConfigurableOperationCopyWith {
  ConfigurableOperation call({List<ConfigArg>? args, String? code});
}

final class _ConfigurableOperationCopyWith
    implements ConfigurableOperationCopyWith {
  const _ConfigurableOperationCopyWith(this._value);

  final ConfigurableOperation _value;

  @override
  ConfigurableOperation call({Object? args, Object? code}) {
    _value;
    return ConfigurableOperation.fromTrusted(
      args: args == null ? _value.args : args as List<ConfigArg>,
      code: code == null ? _value.code : code as String,
    );
  }
}

class ConfigurableOperationMockData {
  ConfigurableOperationMockData._();

  static ConfigurableOperation single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ConfigurableOperationMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ConfigurableOperation.fromTrusted(
      args: [?ConfigArgMockData.maybeSingle(seed: seed, depth: depth + 1)],
      code: 'code-${seed}',
    );
  }

  static ConfigurableOperation? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ConfigurableOperation> list({int count = 10}) {
    return List<ConfigurableOperation>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ConfigurableOperationWireFixtures {
  ConfigurableOperationWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ConfigurableOperationMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('args'));
    maps.add(Map<String, Object?>.of(base)..['args'] = 'not-a-list');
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

/// Typed lenses over [ConfigurableOperation] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ConfigurableOperation.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ConfigurableOperationLenses {
  const ConfigurableOperationLenses();

  ZorphyLens<ConfigurableOperation, List<ConfigArg>> get args =>
      const ZorphyLens<ConfigurableOperation, List<ConfigArg>>(
        path: ConfigurableOperation.argsPointer,
        get: _getArgs,
        set: _setArgs,
      );

  static List<ConfigArg> _getArgs(ConfigurableOperation root) => root.args;

  static ConfigurableOperation _setArgs(
    ConfigurableOperation root,
    List<ConfigArg> value,
  ) => root.copyWith(args: value);

  ZorphyLens<ConfigurableOperation, String> get code =>
      const ZorphyLens<ConfigurableOperation, String>(
        path: ConfigurableOperation.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(ConfigurableOperation root) => root.code;

  static ConfigurableOperation _setCode(
    ConfigurableOperation root,
    String value,
  ) => root.copyWith(code: value);
}

/// Typed field descriptors over [ConfigurableOperation] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ConfigurableOperationFields.all`.
abstract final class ConfigurableOperationFields {
  static const ZorphyField<ConfigurableOperation, List<ConfigArg>> args =
      ZorphyField<ConfigurableOperation, List<ConfigArg>>(
        name: 'args',
        jsonKey: 'args',
        pointer: ConfigurableOperation.argsPointer,
        get: _getArgs,
        set: _setArgs,
      );

  static const ZorphyField<ConfigurableOperation, String> code =
      ZorphyField<ConfigurableOperation, String>(
        name: 'code',
        jsonKey: 'code',
        pointer: ConfigurableOperation.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static final List<ZorphyField<ConfigurableOperation, Object?>> all =
      List.unmodifiable([args.asObject, code.asObject]);

  static List<ConfigArg> _getArgs(ConfigurableOperation root) => root.args;

  static ConfigurableOperation _setArgs(
    ConfigurableOperation root,
    List<ConfigArg> value,
  ) => root.copyWith(args: value);

  static String _getCode(ConfigurableOperation root) => root.code;

  static ConfigurableOperation _setCode(
    ConfigurableOperation root,
    String value,
  ) => root.copyWith(code: value);
}

/// The reflection-free value descriptor for [ConfigurableOperation] (arrrrny/zorphy#1167).
final class _ConfigurableOperationDescriptor
    implements ZorphyValueDescriptor<ConfigurableOperation> {
  const _ConfigurableOperationDescriptor._();

  static final List<ZorphyDescriptorField<ConfigurableOperation, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ConfigurableOperation, Object?>(
      'args',
      (entity) => entity.args,
      (entity, value) => entity.copyWith(args: value as List<ConfigArg>),
    )),
    (ZorphyDescriptorField<ConfigurableOperation, Object?>(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ConfigurableOperation.argsPointer,
    ConfigurableOperation.codePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ConfigurableOperation.argsPointer,
    ConfigurableOperation.codePointer,
  ];

  String get typeName {
    return 'ConfigurableOperation';
  }

  List<ZorphyDescriptorField<ConfigurableOperation, Object?>> get fields {
    return [
      ZorphyDescriptorField<ConfigurableOperation, Object?>(
        'args',
        (entity) => entity.args,
        (entity, value) => entity.copyWith(args: value as List<ConfigArg>),
      ),
      ZorphyDescriptorField<ConfigurableOperation, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(ConfigurableOperation entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ConfigurableOperation> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ConfigurableOperation.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ConfigurableOperation, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<ConfigurableOperation, Object?>?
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
