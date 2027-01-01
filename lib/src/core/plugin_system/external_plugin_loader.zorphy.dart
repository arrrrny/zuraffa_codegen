// dart format width=80
part of 'external_plugin_loader.dart';

// ignore_for_file: type=lint
final class ExternalPluginConfig
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const ExternalPluginConfig({
    required this.id,
    required this.command,
    this.arguments = const [],
  });

  ExternalPluginConfig.fromTrusted({
    required this.id,
    required this.command,
    List<String> arguments = const [],
  }) : arguments = List<String>.unmodifiable(arguments);

  final String id;

  final String command;

  final List<String> arguments;

  static const ExternalPluginConfigLenses lenses = ExternalPluginConfigLenses();

  static const ZorphyValueDescriptor<ExternalPluginConfig> descriptor =
      _ExternalPluginConfigDescriptor._();

  static const String idPointer = '/id';

  static const String commandPointer = '/command';

  static const String argumentsPointer = '/arguments';

  ExternalPluginConfigCopyWith get copyWith =>
      _ExternalPluginConfigCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ExternalPluginConfig &&
        this.id == other.id &&
        this.command == other.command &&
        ZorphyCollections.equals(this.arguments, other.arguments);
  }

  @override
  int get hashCode =>
      Object.hashAll([id, command, ZorphyCollections.hash(arguments)]);

  @override
  String toString() =>
      'ExternalPluginConfig(id: ${id}, command: ${command}, arguments: ${arguments})';

  static ZorphyBoundaryResult<ExternalPluginConfig> fromWire(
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
      return BoundaryErr<ExternalPluginConfig>(
        targetType: 'ExternalPluginConfig',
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
        if (!<String>{'id', 'command', 'arguments'}.contains(key)) {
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
    final Object? raw_command = rawMap['command'];
    final String? _command = _boundaryAs<String>(
      raw_command,
      commandPointer,
      violations,
    );
    final Object? raw_arguments = rawMap['arguments'];
    List<String>? _arguments;
    if (rawMap.containsKey('arguments')) {
      final list_arguments = _boundaryList(
        raw_arguments,
        argumentsPointer,
        violations,
      );
      if (list_arguments != null) {
        final decoded_arguments = <String>[];
        for (var i = 0; i < list_arguments.length; i++) {
          final path_arguments = argumentsPointer + '[$i]';
          final element_arguments = _boundaryAs<String>(
            list_arguments[i],
            path_arguments,
            violations,
          );
          if (element_arguments != null) {
            decoded_arguments.add(element_arguments);
          }
        }
        _arguments = decoded_arguments;
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ExternalPluginConfig>(
        targetType: 'ExternalPluginConfig',
        violations: violations,
      );
    }
    return BoundaryOk<ExternalPluginConfig>(
      ExternalPluginConfig.fromTrusted(
        id: _id!,
        command: _command!,
        arguments: rawMap.containsKey('arguments')
            ? _arguments!
            : _zorphyDefault_arguments(),
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ExternalPluginConfig',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['command'] = this.command;
    map['arguments'] = this.arguments;
    return map;
  }

  static List<String> _zorphyDefault_arguments() {
    return const [];
  }

  static ZorphyBoundaryResult<ExternalPluginConfig> fromJson(
    Map<String, dynamic> json,
  ) {
    return ExternalPluginConfig.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ExternalPluginConfig].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ExternalPluginConfig, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      idPointer => ZorphyLens<ExternalPluginConfig, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      commandPointer => ZorphyLens<ExternalPluginConfig, Object?>(
        path: commandPointer,
        get: (root) => root.command,
        set: (root, value) => root.copyWith(command: value as String),
      ),
      argumentsPointer => ZorphyLens<ExternalPluginConfig, Object?>(
        path: argumentsPointer,
        get: (root) => root.arguments,
        set: (root, value) => root.copyWith(arguments: value as List<String>),
      ),
      _ => null,
    };
  }
}

abstract interface class ExternalPluginConfigCopyWith {
  ExternalPluginConfig call({
    String? id,
    String? command,
    List<String>? arguments,
  });
}

final class _ExternalPluginConfigCopyWith
    implements ExternalPluginConfigCopyWith {
  const _ExternalPluginConfigCopyWith(this._value);

  final ExternalPluginConfig _value;

  @override
  ExternalPluginConfig call({Object? id, Object? command, Object? arguments}) {
    _value;
    return ExternalPluginConfig.fromTrusted(
      id: id == null ? _value.id : id as String,
      command: command == null ? _value.command : command as String,
      arguments: arguments == null
          ? _value.arguments
          : arguments as List<String>,
    );
  }
}

class ExternalPluginConfigMockData {
  ExternalPluginConfigMockData._();

  static ExternalPluginConfig single({int seed = 0, int depth = 0}) {
    return ExternalPluginConfig.fromTrusted(
      id: 'id-${seed}',
      command: 'command-${seed}',
      arguments: ['arguments-${seed}'],
    );
  }

  static ExternalPluginConfig? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ExternalPluginConfig> list({int count = 10}) {
    return List<ExternalPluginConfig>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ExternalPluginConfigWireFixtures {
  ExternalPluginConfigWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ExternalPluginConfigMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('command'));
    maps.add(Map<String, Object?>.of(base)..['command'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['arguments'] = 'not-a-list');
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

/// Typed lenses over [ExternalPluginConfig] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ExternalPluginConfig.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ExternalPluginConfigLenses {
  const ExternalPluginConfigLenses();

  ZorphyLens<ExternalPluginConfig, String> get id =>
      const ZorphyLens<ExternalPluginConfig, String>(
        path: ExternalPluginConfig.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(ExternalPluginConfig root) => root.id;

  static ExternalPluginConfig _setId(ExternalPluginConfig root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<ExternalPluginConfig, String> get command =>
      const ZorphyLens<ExternalPluginConfig, String>(
        path: ExternalPluginConfig.commandPointer,
        get: _getCommand,
        set: _setCommand,
      );

  static String _getCommand(ExternalPluginConfig root) => root.command;

  static ExternalPluginConfig _setCommand(
    ExternalPluginConfig root,
    String value,
  ) => root.copyWith(command: value);

  ZorphyLens<ExternalPluginConfig, List<String>> get arguments =>
      const ZorphyLens<ExternalPluginConfig, List<String>>(
        path: ExternalPluginConfig.argumentsPointer,
        get: _getArguments,
        set: _setArguments,
      );

  static List<String> _getArguments(ExternalPluginConfig root) =>
      root.arguments;

  static ExternalPluginConfig _setArguments(
    ExternalPluginConfig root,
    List<String> value,
  ) => root.copyWith(arguments: value);
}

/// Typed field descriptors over [ExternalPluginConfig] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ExternalPluginConfigFields.all`.
abstract final class ExternalPluginConfigFields {
  static const ZorphyField<ExternalPluginConfig, String> id =
      ZorphyField<ExternalPluginConfig, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: ExternalPluginConfig.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<ExternalPluginConfig, String> command =
      ZorphyField<ExternalPluginConfig, String>(
        name: 'command',
        jsonKey: 'command',
        pointer: ExternalPluginConfig.commandPointer,
        get: _getCommand,
        set: _setCommand,
      );

  static const ZorphyField<ExternalPluginConfig, List<String>> arguments =
      ZorphyField<ExternalPluginConfig, List<String>>(
        name: 'arguments',
        jsonKey: 'arguments',
        pointer: ExternalPluginConfig.argumentsPointer,
        get: _getArguments,
        set: _setArguments,
      );

  static final List<ZorphyField<ExternalPluginConfig, Object?>> all =
      List.unmodifiable([id.asObject, command.asObject, arguments.asObject]);

  static String _getId(ExternalPluginConfig root) => root.id;

  static ExternalPluginConfig _setId(ExternalPluginConfig root, String value) =>
      root.copyWith(id: value);

  static String _getCommand(ExternalPluginConfig root) => root.command;

  static ExternalPluginConfig _setCommand(
    ExternalPluginConfig root,
    String value,
  ) => root.copyWith(command: value);

  static List<String> _getArguments(ExternalPluginConfig root) =>
      root.arguments;

  static ExternalPluginConfig _setArguments(
    ExternalPluginConfig root,
    List<String> value,
  ) => root.copyWith(arguments: value);
}

/// The reflection-free value descriptor for [ExternalPluginConfig] (arrrrny/zorphy#1167).
final class _ExternalPluginConfigDescriptor
    implements ZorphyValueDescriptor<ExternalPluginConfig> {
  const _ExternalPluginConfigDescriptor._();

  static final List<ZorphyDescriptorField<ExternalPluginConfig, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ExternalPluginConfig, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<ExternalPluginConfig, Object?>(
      'command',
      (entity) => entity.command,
      (entity, value) => entity.copyWith(command: value as String),
    )),
    (ZorphyDescriptorField<ExternalPluginConfig, Object?>(
      'arguments',
      (entity) => entity.arguments,
      (entity, value) => entity.copyWith(arguments: value as List<String>),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ExternalPluginConfig.idPointer,
    ExternalPluginConfig.commandPointer,
    ExternalPluginConfig.argumentsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ExternalPluginConfig.idPointer,
    ExternalPluginConfig.commandPointer,
    ExternalPluginConfig.argumentsPointer,
  ];

  String get typeName {
    return 'ExternalPluginConfig';
  }

  List<ZorphyDescriptorField<ExternalPluginConfig, Object?>> get fields {
    return [
      ZorphyDescriptorField<ExternalPluginConfig, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<ExternalPluginConfig, Object?>(
        'command',
        (entity) => entity.command,
        (entity, value) => entity.copyWith(command: value as String),
      ),
      ZorphyDescriptorField<ExternalPluginConfig, Object?>(
        'arguments',
        (entity) => entity.arguments,
        (entity, value) => entity.copyWith(arguments: value as List<String>),
      ),
    ];
  }

  Map<String, Object?> toWire(ExternalPluginConfig entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ExternalPluginConfig> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ExternalPluginConfig.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ExternalPluginConfig, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<ExternalPluginConfig, Object?>?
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
