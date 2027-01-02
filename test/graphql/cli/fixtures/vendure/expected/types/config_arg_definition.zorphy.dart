// dart format width=80
part of 'config_arg_definition.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class ConfigArgDefinition
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const ConfigArgDefinition.fromTrusted({
    this.defaultValue,
    this.description,
    this.label,
    required this.list$,
    required this.name,
    required this.required$,
    required this.type,
    this.ui,
  });

  final Object? defaultValue;

  final String? description;

  final String? label;

  final bool list$;

  final String name;

  final bool required$;

  final String type;

  final Object? ui;

  static const ConfigArgDefinitionLenses lenses = ConfigArgDefinitionLenses();

  static const ZorphyValueDescriptor<ConfigArgDefinition> descriptor =
      _ConfigArgDefinitionDescriptor._();

  static const String defaultValuePointer = '/defaultValue';

  static const String descriptionPointer = '/description';

  static const String labelPointer = '/label';

  static const String list$Pointer = '/list';

  static const String namePointer = '/name';

  static const String required$Pointer = '/required';

  static const String typePointer = '/type';

  static const String uiPointer = '/ui';

  ConfigArgDefinitionCopyWith get copyWith =>
      _ConfigArgDefinitionCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ConfigArgDefinition &&
        this.defaultValue == other.defaultValue &&
        this.description == other.description &&
        this.label == other.label &&
        this.list$ == other.list$ &&
        this.name == other.name &&
        this.required$ == other.required$ &&
        this.type == other.type &&
        this.ui == other.ui;
  }

  @override
  int get hashCode => Object.hashAll([
    defaultValue,
    description,
    label,
    list$,
    name,
    required$,
    type,
    ui,
  ]);

  @override
  String toString() =>
      'ConfigArgDefinition(defaultValue: ${defaultValue}, description: ${description}, label: ${label}, list\$: ${list$}, name: ${name}, required\$: ${required$}, type: ${type}, ui: ${ui})';

  static ZorphyBoundaryResult<ConfigArgDefinition> fromWire(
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
      return BoundaryErr<ConfigArgDefinition>(
        targetType: 'ConfigArgDefinition',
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
          'defaultValue',
          'description',
          'label',
          'list',
          'name',
          'required',
          'type',
          'ui',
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
    final Object? raw_defaultValue = rawMap['defaultValue'];
    Object? _defaultValue;
    if (raw_defaultValue != null) {
      _defaultValue = _boundaryAs<Object>(
        raw_defaultValue,
        defaultValuePointer,
        violations,
      );
    }
    final Object? raw_description = rawMap['description'];
    String? _description;
    if (raw_description != null) {
      _description = _boundaryAs<String>(
        raw_description,
        descriptionPointer,
        violations,
      );
    }
    final Object? raw_label = rawMap['label'];
    String? _label;
    if (raw_label != null) {
      _label = _boundaryAs<String>(raw_label, labelPointer, violations);
    }
    final Object? raw_list$ = rawMap['list'];
    final bool? _list$ = _boundaryAs<bool>(raw_list$, list$Pointer, violations);
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_required$ = rawMap['required'];
    final bool? _required$ = _boundaryAs<bool>(
      raw_required$,
      required$Pointer,
      violations,
    );
    final Object? raw_type = rawMap['type'];
    final String? _type = _boundaryAs<String>(
      raw_type,
      typePointer,
      violations,
    );
    final Object? raw_ui = rawMap['ui'];
    Object? _ui;
    if (raw_ui != null) {
      _ui = _boundaryAs<Object>(raw_ui, uiPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ConfigArgDefinition>(
        targetType: 'ConfigArgDefinition',
        violations: violations,
      );
    }
    return BoundaryOk<ConfigArgDefinition>(
      ConfigArgDefinition.fromTrusted(
        defaultValue: _defaultValue,
        description: _description,
        label: _label,
        list$: _list$!,
        name: _name!,
        required$: _required$!,
        type: _type!,
        ui: _ui,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ConfigArgDefinition',
      );
    }
    final map = <String, Object?>{};
    final _defaultValue = this.defaultValue;
    if (_defaultValue != null) {
      map['defaultValue'] = _defaultValue;
    }
    final _description = this.description;
    if (_description != null) {
      map['description'] = _description;
    }
    final _label = this.label;
    if (_label != null) {
      map['label'] = _label;
    }
    map['list'] = this.list$;
    map['name'] = this.name;
    map['required'] = this.required$;
    map['type'] = this.type;
    final _ui = this.ui;
    if (_ui != null) {
      map['ui'] = _ui;
    }
    return map;
  }

  static ZorphyBoundaryResult<ConfigArgDefinition> fromJson(
    Map<String, dynamic> json,
  ) {
    return ConfigArgDefinition.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ConfigArgDefinition].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ConfigArgDefinition, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      defaultValuePointer => ZorphyLens<ConfigArgDefinition, Object?>(
        path: defaultValuePointer,
        get: (root) => root.defaultValue,
        set: (root, value) => root.copyWith(defaultValue: value),
      ),
      descriptionPointer => ZorphyLens<ConfigArgDefinition, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) => root.copyWith(description: value as String?),
      ),
      labelPointer => ZorphyLens<ConfigArgDefinition, Object?>(
        path: labelPointer,
        get: (root) => root.label,
        set: (root, value) => root.copyWith(label: value as String?),
      ),
      list$Pointer => ZorphyLens<ConfigArgDefinition, Object?>(
        path: list$Pointer,
        get: (root) => root.list$,
        set: (root, value) => root.copyWith(list$: value as bool),
      ),
      namePointer => ZorphyLens<ConfigArgDefinition, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      required$Pointer => ZorphyLens<ConfigArgDefinition, Object?>(
        path: required$Pointer,
        get: (root) => root.required$,
        set: (root, value) => root.copyWith(required$: value as bool),
      ),
      typePointer => ZorphyLens<ConfigArgDefinition, Object?>(
        path: typePointer,
        get: (root) => root.type,
        set: (root, value) => root.copyWith(type: value as String),
      ),
      uiPointer => ZorphyLens<ConfigArgDefinition, Object?>(
        path: uiPointer,
        get: (root) => root.ui,
        set: (root, value) => root.copyWith(ui: value),
      ),
      _ => null,
    };
  }
}

abstract interface class ConfigArgDefinitionCopyWith {
  ConfigArgDefinition call({
    Object? defaultValue = _sentinel,
    Object? description = _sentinel,
    Object? label = _sentinel,
    bool? list$,
    String? name,
    bool? required$,
    String? type,
    Object? ui = _sentinel,
  });
}

final class _ConfigArgDefinitionCopyWith
    implements ConfigArgDefinitionCopyWith {
  const _ConfigArgDefinitionCopyWith(this._value);

  final ConfigArgDefinition _value;

  @override
  ConfigArgDefinition call({
    Object? defaultValue = _sentinel,
    Object? description = _sentinel,
    Object? label = _sentinel,
    Object? list$,
    Object? name,
    Object? required$,
    Object? type,
    Object? ui = _sentinel,
  }) {
    _value;
    return ConfigArgDefinition.fromTrusted(
      defaultValue: _zorphyCopyWithIdentical(defaultValue, _sentinel)
          ? _value.defaultValue
          : defaultValue,
      description: _zorphyCopyWithIdentical(description, _sentinel)
          ? _value.description
          : description as String?,
      label: _zorphyCopyWithIdentical(label, _sentinel)
          ? _value.label
          : label as String?,
      list$: list$ == null ? _value.list$ : list$ as bool,
      name: name == null ? _value.name : name as String,
      required$: required$ == null ? _value.required$ : required$ as bool,
      type: type == null ? _value.type : type as String,
      ui: _zorphyCopyWithIdentical(ui, _sentinel) ? _value.ui : ui,
    );
  }
}

class ConfigArgDefinitionMockData {
  ConfigArgDefinitionMockData._();

  static ConfigArgDefinition single({int seed = 0, int depth = 0}) {
    return ConfigArgDefinition.fromTrusted(
      description: 'description-${seed}',
      label: 'label-${seed}',
      list$: seed.isEven,
      name: 'name-${seed}',
      required$: (seed + 181) % 2 == 0,
      type: 'type-${seed}',
    );
  }

  static ConfigArgDefinition? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ConfigArgDefinition> list({int count = 10}) {
    return List<ConfigArgDefinition>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ConfigArgDefinitionWireFixtures {
  ConfigArgDefinitionWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ConfigArgDefinitionMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..['description'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['label'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('list'));
    maps.add(Map<String, Object?>.of(base)..['list'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('required'));
    maps.add(Map<String, Object?>.of(base)..['required'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..remove('type'));
    maps.add(Map<String, Object?>.of(base)..['type'] = 12345);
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

/// Typed lenses over [ConfigArgDefinition] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ConfigArgDefinition.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ConfigArgDefinitionLenses {
  const ConfigArgDefinitionLenses();

  ZorphyLens<ConfigArgDefinition, Object?> get defaultValue =>
      const ZorphyLens<ConfigArgDefinition, Object?>(
        path: ConfigArgDefinition.defaultValuePointer,
        get: _getDefaultValue,
        set: _setDefaultValue,
      );

  static Object? _getDefaultValue(ConfigArgDefinition root) =>
      root.defaultValue;

  static ConfigArgDefinition _setDefaultValue(
    ConfigArgDefinition root,
    Object? value,
  ) => root.copyWith(defaultValue: value);

  ZorphyLens<ConfigArgDefinition, String?> get description =>
      const ZorphyLens<ConfigArgDefinition, String?>(
        path: ConfigArgDefinition.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static String? _getDescription(ConfigArgDefinition root) => root.description;

  static ConfigArgDefinition _setDescription(
    ConfigArgDefinition root,
    String? value,
  ) => root.copyWith(description: value);

  ZorphyLens<ConfigArgDefinition, String?> get label =>
      const ZorphyLens<ConfigArgDefinition, String?>(
        path: ConfigArgDefinition.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static String? _getLabel(ConfigArgDefinition root) => root.label;

  static ConfigArgDefinition _setLabel(
    ConfigArgDefinition root,
    String? value,
  ) => root.copyWith(label: value);

  ZorphyLens<ConfigArgDefinition, bool> get list$ =>
      const ZorphyLens<ConfigArgDefinition, bool>(
        path: ConfigArgDefinition.list$Pointer,
        get: _getList$,
        set: _setList$,
      );

  static bool _getList$(ConfigArgDefinition root) => root.list$;

  static ConfigArgDefinition _setList$(ConfigArgDefinition root, bool value) =>
      root.copyWith(list$: value);

  ZorphyLens<ConfigArgDefinition, String> get name =>
      const ZorphyLens<ConfigArgDefinition, String>(
        path: ConfigArgDefinition.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(ConfigArgDefinition root) => root.name;

  static ConfigArgDefinition _setName(ConfigArgDefinition root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<ConfigArgDefinition, bool> get required$ =>
      const ZorphyLens<ConfigArgDefinition, bool>(
        path: ConfigArgDefinition.required$Pointer,
        get: _getRequired$,
        set: _setRequired$,
      );

  static bool _getRequired$(ConfigArgDefinition root) => root.required$;

  static ConfigArgDefinition _setRequired$(
    ConfigArgDefinition root,
    bool value,
  ) => root.copyWith(required$: value);

  ZorphyLens<ConfigArgDefinition, String> get type =>
      const ZorphyLens<ConfigArgDefinition, String>(
        path: ConfigArgDefinition.typePointer,
        get: _getType,
        set: _setType,
      );

  static String _getType(ConfigArgDefinition root) => root.type;

  static ConfigArgDefinition _setType(ConfigArgDefinition root, String value) =>
      root.copyWith(type: value);

  ZorphyLens<ConfigArgDefinition, Object?> get ui =>
      const ZorphyLens<ConfigArgDefinition, Object?>(
        path: ConfigArgDefinition.uiPointer,
        get: _getUi,
        set: _setUi,
      );

  static Object? _getUi(ConfigArgDefinition root) => root.ui;

  static ConfigArgDefinition _setUi(ConfigArgDefinition root, Object? value) =>
      root.copyWith(ui: value);
}

/// Typed field descriptors over [ConfigArgDefinition] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ConfigArgDefinitionFields.all`.
abstract final class ConfigArgDefinitionFields {
  static const ZorphyField<ConfigArgDefinition, Object?> defaultValue =
      ZorphyField<ConfigArgDefinition, Object?>(
        name: 'defaultValue',
        jsonKey: 'defaultValue',
        pointer: ConfigArgDefinition.defaultValuePointer,
        get: _getDefaultValue,
        set: _setDefaultValue,
      );

  static const ZorphyField<ConfigArgDefinition, String?> description =
      ZorphyField<ConfigArgDefinition, String?>(
        name: 'description',
        jsonKey: 'description',
        pointer: ConfigArgDefinition.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static const ZorphyField<ConfigArgDefinition, String?> label =
      ZorphyField<ConfigArgDefinition, String?>(
        name: 'label',
        jsonKey: 'label',
        pointer: ConfigArgDefinition.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static const ZorphyField<ConfigArgDefinition, bool> list$ =
      ZorphyField<ConfigArgDefinition, bool>(
        name: 'list\$',
        jsonKey: 'list',
        pointer: ConfigArgDefinition.list$Pointer,
        wireName: 'list',
        get: _getList$,
        set: _setList$,
      );

  static const ZorphyField<ConfigArgDefinition, String> name =
      ZorphyField<ConfigArgDefinition, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: ConfigArgDefinition.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<ConfigArgDefinition, bool> required$ =
      ZorphyField<ConfigArgDefinition, bool>(
        name: 'required\$',
        jsonKey: 'required',
        pointer: ConfigArgDefinition.required$Pointer,
        wireName: 'required',
        get: _getRequired$,
        set: _setRequired$,
      );

  static const ZorphyField<ConfigArgDefinition, String> type =
      ZorphyField<ConfigArgDefinition, String>(
        name: 'type',
        jsonKey: 'type',
        pointer: ConfigArgDefinition.typePointer,
        get: _getType,
        set: _setType,
      );

  static const ZorphyField<ConfigArgDefinition, Object?> ui =
      ZorphyField<ConfigArgDefinition, Object?>(
        name: 'ui',
        jsonKey: 'ui',
        pointer: ConfigArgDefinition.uiPointer,
        get: _getUi,
        set: _setUi,
      );

  static final List<ZorphyField<ConfigArgDefinition, Object?>> all =
      List.unmodifiable([
        defaultValue.asObject,
        description.asObject,
        label.asObject,
        list$.asObject,
        name.asObject,
        required$.asObject,
        type.asObject,
        ui.asObject,
      ]);

  static Object? _getDefaultValue(ConfigArgDefinition root) =>
      root.defaultValue;

  static ConfigArgDefinition _setDefaultValue(
    ConfigArgDefinition root,
    Object? value,
  ) => root.copyWith(defaultValue: value);

  static String? _getDescription(ConfigArgDefinition root) => root.description;

  static ConfigArgDefinition _setDescription(
    ConfigArgDefinition root,
    String? value,
  ) => root.copyWith(description: value);

  static String? _getLabel(ConfigArgDefinition root) => root.label;

  static ConfigArgDefinition _setLabel(
    ConfigArgDefinition root,
    String? value,
  ) => root.copyWith(label: value);

  static bool _getList$(ConfigArgDefinition root) => root.list$;

  static ConfigArgDefinition _setList$(ConfigArgDefinition root, bool value) =>
      root.copyWith(list$: value);

  static String _getName(ConfigArgDefinition root) => root.name;

  static ConfigArgDefinition _setName(ConfigArgDefinition root, String value) =>
      root.copyWith(name: value);

  static bool _getRequired$(ConfigArgDefinition root) => root.required$;

  static ConfigArgDefinition _setRequired$(
    ConfigArgDefinition root,
    bool value,
  ) => root.copyWith(required$: value);

  static String _getType(ConfigArgDefinition root) => root.type;

  static ConfigArgDefinition _setType(ConfigArgDefinition root, String value) =>
      root.copyWith(type: value);

  static Object? _getUi(ConfigArgDefinition root) => root.ui;

  static ConfigArgDefinition _setUi(ConfigArgDefinition root, Object? value) =>
      root.copyWith(ui: value);
}

/// The reflection-free value descriptor for [ConfigArgDefinition] (arrrrny/zorphy#1167).
final class _ConfigArgDefinitionDescriptor
    implements ZorphyValueDescriptor<ConfigArgDefinition> {
  const _ConfigArgDefinitionDescriptor._();

  static final List<ZorphyDescriptorField<ConfigArgDefinition, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ConfigArgDefinition, Object?>(
      'defaultValue',
      (entity) => entity.defaultValue,
      (entity, value) => entity.copyWith(defaultValue: value),
    )),
    (ZorphyDescriptorField<ConfigArgDefinition, Object?>(
      'description',
      (entity) => entity.description,
      (entity, value) => entity.copyWith(description: value as String?),
    )),
    (ZorphyDescriptorField<ConfigArgDefinition, Object?>(
      'label',
      (entity) => entity.label,
      (entity, value) => entity.copyWith(label: value as String?),
    )),
    (ZorphyDescriptorField<ConfigArgDefinition, Object?>(
      'list\$',
      (entity) => entity.list$,
      (entity, value) => entity.copyWith(list$: value as bool),
    )),
    (ZorphyDescriptorField<ConfigArgDefinition, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<ConfigArgDefinition, Object?>(
      'required\$',
      (entity) => entity.required$,
      (entity, value) => entity.copyWith(required$: value as bool),
    )),
    (ZorphyDescriptorField<ConfigArgDefinition, Object?>(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as String),
    )),
    (ZorphyDescriptorField<ConfigArgDefinition, Object?>(
      'ui',
      (entity) => entity.ui,
      (entity, value) => entity.copyWith(ui: value),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ConfigArgDefinition.defaultValuePointer,
    ConfigArgDefinition.descriptionPointer,
    ConfigArgDefinition.labelPointer,
    ConfigArgDefinition.list$Pointer,
    ConfigArgDefinition.namePointer,
    ConfigArgDefinition.required$Pointer,
    ConfigArgDefinition.typePointer,
    ConfigArgDefinition.uiPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ConfigArgDefinition.defaultValuePointer,
    ConfigArgDefinition.descriptionPointer,
    ConfigArgDefinition.labelPointer,
    '/list',
    ConfigArgDefinition.namePointer,
    '/required',
    ConfigArgDefinition.typePointer,
    ConfigArgDefinition.uiPointer,
  ];

  String get typeName {
    return 'ConfigArgDefinition';
  }

  List<ZorphyDescriptorField<ConfigArgDefinition, Object?>> get fields {
    return [
      ZorphyDescriptorField<ConfigArgDefinition, Object?>(
        'defaultValue',
        (entity) => entity.defaultValue,
        (entity, value) => entity.copyWith(defaultValue: value),
      ),
      ZorphyDescriptorField<ConfigArgDefinition, Object?>(
        'description',
        (entity) => entity.description,
        (entity, value) => entity.copyWith(description: value as String?),
      ),
      ZorphyDescriptorField<ConfigArgDefinition, Object?>(
        'label',
        (entity) => entity.label,
        (entity, value) => entity.copyWith(label: value as String?),
      ),
      ZorphyDescriptorField<ConfigArgDefinition, Object?>(
        'list\$',
        (entity) => entity.list$,
        (entity, value) => entity.copyWith(list$: value as bool),
      ),
      ZorphyDescriptorField<ConfigArgDefinition, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<ConfigArgDefinition, Object?>(
        'required\$',
        (entity) => entity.required$,
        (entity, value) => entity.copyWith(required$: value as bool),
      ),
      ZorphyDescriptorField<ConfigArgDefinition, Object?>(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as String),
      ),
      ZorphyDescriptorField<ConfigArgDefinition, Object?>(
        'ui',
        (entity) => entity.ui,
        (entity, value) => entity.copyWith(ui: value),
      ),
    ];
  }

  Map<String, Object?> toWire(ConfigArgDefinition entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ConfigArgDefinition> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ConfigArgDefinition.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ConfigArgDefinition, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<ConfigArgDefinition, Object?>?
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
