// dart format width=80
part of 'config_arg_input.dart';

// ignore_for_file: type=lint
final class ConfigArgInput
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const ConfigArgInput.fromTrusted({required this.name, required this.value});

  final String name;

  final String value;

  static const ConfigArgInputLenses lenses = ConfigArgInputLenses();

  static const ZorphyValueDescriptor<ConfigArgInput> descriptor =
      _ConfigArgInputDescriptor._();

  static const String namePointer = '/name';

  static const String valuePointer = '/value';

  ConfigArgInputCopyWith get copyWith => _ConfigArgInputCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ConfigArgInput &&
        this.name == other.name &&
        this.value == other.value;
  }

  @override
  int get hashCode => Object.hashAll([name, value]);

  @override
  String toString() => 'ConfigArgInput(name: ${name}, value: ${value})';

  static ZorphyBoundaryResult<ConfigArgInput> fromWire(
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
      return BoundaryErr<ConfigArgInput>(
        targetType: 'ConfigArgInput',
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
        if (!<String>{'name', 'value'}.contains(key)) {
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
    final Object? raw_value = rawMap['value'];
    final String? _value = _boundaryAs<String>(
      raw_value,
      valuePointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<ConfigArgInput>(
        targetType: 'ConfigArgInput',
        violations: violations,
      );
    }
    return BoundaryOk<ConfigArgInput>(
      ConfigArgInput.fromTrusted(name: _name!, value: _value!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ConfigArgInput',
      );
    }
    final map = <String, Object?>{};
    map['name'] = this.name;
    map['value'] = this.value;
    return map;
  }

  static ZorphyBoundaryResult<ConfigArgInput> fromJson(
    Map<String, dynamic> json,
  ) {
    return ConfigArgInput.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ConfigArgInput].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ConfigArgInput, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      namePointer => ZorphyLens<ConfigArgInput, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      valuePointer => ZorphyLens<ConfigArgInput, Object?>(
        path: valuePointer,
        get: (root) => root.value,
        set: (root, value) => root.copyWith(value: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class ConfigArgInputCopyWith {
  ConfigArgInput call({String? name, String? value});
}

final class _ConfigArgInputCopyWith implements ConfigArgInputCopyWith {
  const _ConfigArgInputCopyWith(this._value);

  final ConfigArgInput _value;

  @override
  ConfigArgInput call({Object? name, Object? value}) {
    _value;
    return ConfigArgInput.fromTrusted(
      name: name == null ? _value.name : name as String,
      value: value == null ? _value.value : value as String,
    );
  }
}

class ConfigArgInputMockData {
  ConfigArgInputMockData._();

  static ConfigArgInput single({int seed = 0, int depth = 0}) {
    return ConfigArgInput.fromTrusted(
      name: 'name-${seed}',
      value: 'value-${seed}',
    );
  }

  static ConfigArgInput? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ConfigArgInput> list({int count = 10}) {
    return List<ConfigArgInput>.generate(count, (index) => single(seed: index));
  }
}

class ConfigArgInputWireFixtures {
  ConfigArgInputWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ConfigArgInputMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('value'));
    maps.add(Map<String, Object?>.of(base)..['value'] = 12345);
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

/// Typed lenses over [ConfigArgInput] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ConfigArgInput.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ConfigArgInputLenses {
  const ConfigArgInputLenses();

  ZorphyLens<ConfigArgInput, String> get name =>
      const ZorphyLens<ConfigArgInput, String>(
        path: ConfigArgInput.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(ConfigArgInput root) => root.name;

  static ConfigArgInput _setName(ConfigArgInput root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<ConfigArgInput, String> get value =>
      const ZorphyLens<ConfigArgInput, String>(
        path: ConfigArgInput.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static String _getValue(ConfigArgInput root) => root.value;

  static ConfigArgInput _setValue(ConfigArgInput root, String value) =>
      root.copyWith(value: value);
}

/// Typed field descriptors over [ConfigArgInput] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ConfigArgInputFields.all`.
abstract final class ConfigArgInputFields {
  static const ZorphyField<ConfigArgInput, String> name =
      ZorphyField<ConfigArgInput, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: ConfigArgInput.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<ConfigArgInput, String> value =
      ZorphyField<ConfigArgInput, String>(
        name: 'value',
        jsonKey: 'value',
        pointer: ConfigArgInput.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static final List<ZorphyField<ConfigArgInput, Object?>> all =
      List.unmodifiable([name.asObject, value.asObject]);

  static String _getName(ConfigArgInput root) => root.name;

  static ConfigArgInput _setName(ConfigArgInput root, String value) =>
      root.copyWith(name: value);

  static String _getValue(ConfigArgInput root) => root.value;

  static ConfigArgInput _setValue(ConfigArgInput root, String value) =>
      root.copyWith(value: value);
}

/// The reflection-free value descriptor for [ConfigArgInput] (arrrrny/zorphy#1167).
final class _ConfigArgInputDescriptor
    implements ZorphyValueDescriptor<ConfigArgInput> {
  const _ConfigArgInputDescriptor._();

  static final List<ZorphyDescriptorField<ConfigArgInput, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ConfigArgInput, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<ConfigArgInput, Object?>(
      'value',
      (entity) => entity.value,
      (entity, value) => entity.copyWith(value: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ConfigArgInput.namePointer,
    ConfigArgInput.valuePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ConfigArgInput.namePointer,
    ConfigArgInput.valuePointer,
  ];

  String get typeName {
    return 'ConfigArgInput';
  }

  List<ZorphyDescriptorField<ConfigArgInput, Object?>> get fields {
    return [
      ZorphyDescriptorField<ConfigArgInput, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<ConfigArgInput, Object?>(
        'value',
        (entity) => entity.value,
        (entity, value) => entity.copyWith(value: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(ConfigArgInput entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ConfigArgInput> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ConfigArgInput.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ConfigArgInput, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<ConfigArgInput, Object?>? _descriptorByPointer(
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
