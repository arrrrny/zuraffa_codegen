// dart format width=80
part of 'config_arg.dart';

// ignore_for_file: type=lint
final class ConfigArg implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const ConfigArg.fromTrusted({required this.name, required this.value});

  final String name;

  final String value;

  static const ConfigArgLenses lenses = ConfigArgLenses();

  static const ZorphyValueDescriptor<ConfigArg> descriptor =
      _ConfigArgDescriptor._();

  static const String namePointer = '/name';

  static const String valuePointer = '/value';

  ConfigArgCopyWith get copyWith => _ConfigArgCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ConfigArg &&
        this.name == other.name &&
        this.value == other.value;
  }

  @override
  int get hashCode => Object.hashAll([name, value]);

  @override
  String toString() => 'ConfigArg(name: ${name}, value: ${value})';

  static ZorphyBoundaryResult<ConfigArg> fromWire(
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
      return BoundaryErr<ConfigArg>(
        targetType: 'ConfigArg',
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
      return BoundaryErr<ConfigArg>(
        targetType: 'ConfigArg',
        violations: violations,
      );
    }
    return BoundaryOk<ConfigArg>(
      ConfigArg.fromTrusted(name: _name!, value: _value!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ConfigArg',
      );
    }
    final map = <String, Object?>{};
    map['name'] = this.name;
    map['value'] = this.value;
    return map;
  }

  static ZorphyBoundaryResult<ConfigArg> fromJson(Map<String, dynamic> json) {
    return ConfigArg.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ConfigArg].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ConfigArg, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      namePointer => ZorphyLens<ConfigArg, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      valuePointer => ZorphyLens<ConfigArg, Object?>(
        path: valuePointer,
        get: (root) => root.value,
        set: (root, value) => root.copyWith(value: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class ConfigArgCopyWith {
  ConfigArg call({String? name, String? value});
}

final class _ConfigArgCopyWith implements ConfigArgCopyWith {
  const _ConfigArgCopyWith(this._value);

  final ConfigArg _value;

  @override
  ConfigArg call({Object? name, Object? value}) {
    _value;
    return ConfigArg.fromTrusted(
      name: name == null ? _value.name : name as String,
      value: value == null ? _value.value : value as String,
    );
  }
}

class ConfigArgMockData {
  ConfigArgMockData._();

  static ConfigArg single({int seed = 0, int depth = 0}) {
    return ConfigArg.fromTrusted(name: 'name-${seed}', value: 'value-${seed}');
  }

  static ConfigArg? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ConfigArg> list({int count = 10}) {
    return List<ConfigArg>.generate(count, (index) => single(seed: index));
  }
}

class ConfigArgWireFixtures {
  ConfigArgWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ConfigArgMockData.single(seed: seed).toWire();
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

/// Typed lenses over [ConfigArg] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ConfigArg.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ConfigArgLenses {
  const ConfigArgLenses();

  ZorphyLens<ConfigArg, String> get name => const ZorphyLens<ConfigArg, String>(
    path: ConfigArg.namePointer,
    get: _getName,
    set: _setName,
  );

  static String _getName(ConfigArg root) => root.name;

  static ConfigArg _setName(ConfigArg root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<ConfigArg, String> get value =>
      const ZorphyLens<ConfigArg, String>(
        path: ConfigArg.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static String _getValue(ConfigArg root) => root.value;

  static ConfigArg _setValue(ConfigArg root, String value) =>
      root.copyWith(value: value);
}

/// Typed field descriptors over [ConfigArg] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ConfigArgFields.all`.
abstract final class ConfigArgFields {
  static const ZorphyField<ConfigArg, String> name =
      ZorphyField<ConfigArg, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: ConfigArg.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<ConfigArg, String> value =
      ZorphyField<ConfigArg, String>(
        name: 'value',
        jsonKey: 'value',
        pointer: ConfigArg.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static final List<ZorphyField<ConfigArg, Object?>> all = List.unmodifiable([
    name.asObject,
    value.asObject,
  ]);

  static String _getName(ConfigArg root) => root.name;

  static ConfigArg _setName(ConfigArg root, String value) =>
      root.copyWith(name: value);

  static String _getValue(ConfigArg root) => root.value;

  static ConfigArg _setValue(ConfigArg root, String value) =>
      root.copyWith(value: value);
}

/// The reflection-free value descriptor for [ConfigArg] (arrrrny/zorphy#1167).
final class _ConfigArgDescriptor implements ZorphyValueDescriptor<ConfigArg> {
  const _ConfigArgDescriptor._();

  static final List<ZorphyDescriptorField<ConfigArg, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ConfigArg, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<ConfigArg, Object?>(
      'value',
      (entity) => entity.value,
      (entity, value) => entity.copyWith(value: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ConfigArg.namePointer,
    ConfigArg.valuePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ConfigArg.namePointer,
    ConfigArg.valuePointer,
  ];

  String get typeName {
    return 'ConfigArg';
  }

  List<ZorphyDescriptorField<ConfigArg, Object?>> get fields {
    return [
      ZorphyDescriptorField<ConfigArg, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<ConfigArg, Object?>(
        'value',
        (entity) => entity.value,
        (entity, value) => entity.copyWith(value: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(ConfigArg entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ConfigArg> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ConfigArg.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ConfigArg, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<ConfigArg, Object?>? _descriptorByPointer(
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
