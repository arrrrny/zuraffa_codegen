// dart format width=80
part of 'float_custom_field_config.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class FloatCustomFieldConfig
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  FloatCustomFieldConfig.fromTrusted({
    List<LocalizedString>? description,
    this.internal,
    List<LocalizedString>? label,
    required this.list$,
    this.max,
    this.min,
    required this.name,
    this.nullable,
    this.readonly,
    this.step,
    required this.type,
    this.ui,
  }) : description = description == null
           ? null
           : List<LocalizedString>.unmodifiable(description),
       label = label == null ? null : List<LocalizedString>.unmodifiable(label);

  final List<LocalizedString>? description;

  final bool? internal;

  final List<LocalizedString>? label;

  final bool list$;

  final double? max;

  final double? min;

  final String name;

  final bool? nullable;

  final bool? readonly;

  final double? step;

  final String type;

  final Object? ui;

  static const FloatCustomFieldConfigLenses lenses =
      FloatCustomFieldConfigLenses();

  static const ZorphyValueDescriptor<FloatCustomFieldConfig> descriptor =
      _FloatCustomFieldConfigDescriptor._();

  static const String descriptionPointer = '/description';

  static const String internalPointer = '/internal';

  static const String labelPointer = '/label';

  static const String list$Pointer = '/list';

  static const String maxPointer = '/max';

  static const String minPointer = '/min';

  static const String namePointer = '/name';

  static const String nullablePointer = '/nullable';

  static const String readonlyPointer = '/readonly';

  static const String stepPointer = '/step';

  static const String typePointer = '/type';

  static const String uiPointer = '/ui';

  FloatCustomFieldConfigCopyWith get copyWith =>
      _FloatCustomFieldConfigCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FloatCustomFieldConfig &&
        ZorphyCollections.equals(this.description, other.description) &&
        this.internal == other.internal &&
        ZorphyCollections.equals(this.label, other.label) &&
        this.list$ == other.list$ &&
        this.max == other.max &&
        this.min == other.min &&
        this.name == other.name &&
        this.nullable == other.nullable &&
        this.readonly == other.readonly &&
        this.step == other.step &&
        this.type == other.type &&
        this.ui == other.ui;
  }

  @override
  int get hashCode => Object.hashAll([
    ZorphyCollections.hash(description),
    internal,
    ZorphyCollections.hash(label),
    list$,
    max,
    min,
    name,
    nullable,
    readonly,
    step,
    type,
    ui,
  ]);

  @override
  String toString() =>
      'FloatCustomFieldConfig(description: ${description}, internal: ${internal}, label: ${label}, list\$: ${list$}, max: ${max}, min: ${min}, name: ${name}, nullable: ${nullable}, readonly: ${readonly}, step: ${step}, type: ${type}, ui: ${ui})';

  static ZorphyBoundaryResult<FloatCustomFieldConfig> fromWire(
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
      return BoundaryErr<FloatCustomFieldConfig>(
        targetType: 'FloatCustomFieldConfig',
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
          'description',
          'internal',
          'label',
          'list',
          'max',
          'min',
          'name',
          'nullable',
          'readonly',
          'step',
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
    final Object? raw_description = rawMap['description'];
    List<LocalizedString>? _description;
    if (raw_description != null) {
      final list_description = _boundaryList(
        raw_description,
        descriptionPointer,
        violations,
      );
      if (list_description != null) {
        final decoded_description = <LocalizedString>[];
        for (var i = 0; i < list_description.length; i++) {
          final path_description = descriptionPointer + '[$i]';
          final element_description = _boundaryObject(
            list_description[i],
            path_description,
            violations,
          );
          if (element_description != null) {
            LocalizedString.fromWire(
              element_description,
              mode: mode,
              depth: depth + 1,
              maxDepth: maxDepth,
            ).fold(
              (value) => decoded_description.add(value),
              (error) => violations.addAll(
                _boundaryPrefix(error.violations, path_description),
              ),
            );
          }
        }
        _description = decoded_description;
      }
    }
    final Object? raw_internal = rawMap['internal'];
    bool? _internal;
    if (raw_internal != null) {
      _internal = _boundaryAs<bool>(raw_internal, internalPointer, violations);
    }
    final Object? raw_label = rawMap['label'];
    List<LocalizedString>? _label;
    if (raw_label != null) {
      final list_label = _boundaryList(raw_label, labelPointer, violations);
      if (list_label != null) {
        final decoded_label = <LocalizedString>[];
        for (var i = 0; i < list_label.length; i++) {
          final path_label = labelPointer + '[$i]';
          final element_label = _boundaryObject(
            list_label[i],
            path_label,
            violations,
          );
          if (element_label != null) {
            LocalizedString.fromWire(
              element_label,
              mode: mode,
              depth: depth + 1,
              maxDepth: maxDepth,
            ).fold(
              (value) => decoded_label.add(value),
              (error) => violations.addAll(
                _boundaryPrefix(error.violations, path_label),
              ),
            );
          }
        }
        _label = decoded_label;
      }
    }
    final Object? raw_list$ = rawMap['list'];
    final bool? _list$ = _boundaryAs<bool>(raw_list$, list$Pointer, violations);
    final Object? raw_max = rawMap['max'];
    double? _max;
    if (raw_max != null) {
      _max = _boundaryDouble(raw_max, maxPointer, violations);
    }
    final Object? raw_min = rawMap['min'];
    double? _min;
    if (raw_min != null) {
      _min = _boundaryDouble(raw_min, minPointer, violations);
    }
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_nullable = rawMap['nullable'];
    bool? _nullable;
    if (raw_nullable != null) {
      _nullable = _boundaryAs<bool>(raw_nullable, nullablePointer, violations);
    }
    final Object? raw_readonly = rawMap['readonly'];
    bool? _readonly;
    if (raw_readonly != null) {
      _readonly = _boundaryAs<bool>(raw_readonly, readonlyPointer, violations);
    }
    final Object? raw_step = rawMap['step'];
    double? _step;
    if (raw_step != null) {
      _step = _boundaryDouble(raw_step, stepPointer, violations);
    }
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
      return BoundaryErr<FloatCustomFieldConfig>(
        targetType: 'FloatCustomFieldConfig',
        violations: violations,
      );
    }
    return BoundaryOk<FloatCustomFieldConfig>(
      FloatCustomFieldConfig.fromTrusted(
        description: _description,
        internal: _internal,
        label: _label,
        list$: _list$!,
        max: _max,
        min: _min,
        name: _name!,
        nullable: _nullable,
        readonly: _readonly,
        step: _step,
        type: _type!,
        ui: _ui,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding FloatCustomFieldConfig',
      );
    }
    final map = <String, Object?>{};
    final _description = this.description;
    if (_description != null) {
      map['description'] = _description
          .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
          .toList();
    }
    final _internal = this.internal;
    if (_internal != null) {
      map['internal'] = _internal;
    }
    final _label = this.label;
    if (_label != null) {
      map['label'] = _label
          .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
          .toList();
    }
    map['list'] = this.list$;
    final _max = this.max;
    if (_max != null) {
      map['max'] = _max;
    }
    final _min = this.min;
    if (_min != null) {
      map['min'] = _min;
    }
    map['name'] = this.name;
    final _nullable = this.nullable;
    if (_nullable != null) {
      map['nullable'] = _nullable;
    }
    final _readonly = this.readonly;
    if (_readonly != null) {
      map['readonly'] = _readonly;
    }
    final _step = this.step;
    if (_step != null) {
      map['step'] = _step;
    }
    map['type'] = this.type;
    final _ui = this.ui;
    if (_ui != null) {
      map['ui'] = _ui;
    }
    return map;
  }

  static ZorphyBoundaryResult<FloatCustomFieldConfig> fromJson(
    Map<String, dynamic> json,
  ) {
    return FloatCustomFieldConfig.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [FloatCustomFieldConfig].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<FloatCustomFieldConfig, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      descriptionPointer => ZorphyLens<FloatCustomFieldConfig, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) =>
            root.copyWith(description: value as List<LocalizedString>?),
      ),
      internalPointer => ZorphyLens<FloatCustomFieldConfig, Object?>(
        path: internalPointer,
        get: (root) => root.internal,
        set: (root, value) => root.copyWith(internal: value as bool?),
      ),
      labelPointer => ZorphyLens<FloatCustomFieldConfig, Object?>(
        path: labelPointer,
        get: (root) => root.label,
        set: (root, value) =>
            root.copyWith(label: value as List<LocalizedString>?),
      ),
      list$Pointer => ZorphyLens<FloatCustomFieldConfig, Object?>(
        path: list$Pointer,
        get: (root) => root.list$,
        set: (root, value) => root.copyWith(list$: value as bool),
      ),
      maxPointer => ZorphyLens<FloatCustomFieldConfig, Object?>(
        path: maxPointer,
        get: (root) => root.max,
        set: (root, value) => root.copyWith(max: value as double?),
      ),
      minPointer => ZorphyLens<FloatCustomFieldConfig, Object?>(
        path: minPointer,
        get: (root) => root.min,
        set: (root, value) => root.copyWith(min: value as double?),
      ),
      namePointer => ZorphyLens<FloatCustomFieldConfig, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      nullablePointer => ZorphyLens<FloatCustomFieldConfig, Object?>(
        path: nullablePointer,
        get: (root) => root.nullable,
        set: (root, value) => root.copyWith(nullable: value as bool?),
      ),
      readonlyPointer => ZorphyLens<FloatCustomFieldConfig, Object?>(
        path: readonlyPointer,
        get: (root) => root.readonly,
        set: (root, value) => root.copyWith(readonly: value as bool?),
      ),
      stepPointer => ZorphyLens<FloatCustomFieldConfig, Object?>(
        path: stepPointer,
        get: (root) => root.step,
        set: (root, value) => root.copyWith(step: value as double?),
      ),
      typePointer => ZorphyLens<FloatCustomFieldConfig, Object?>(
        path: typePointer,
        get: (root) => root.type,
        set: (root, value) => root.copyWith(type: value as String),
      ),
      uiPointer => ZorphyLens<FloatCustomFieldConfig, Object?>(
        path: uiPointer,
        get: (root) => root.ui,
        set: (root, value) => root.copyWith(ui: value),
      ),
      _ => null,
    };
  }
}

abstract interface class FloatCustomFieldConfigCopyWith {
  FloatCustomFieldConfig call({
    Object? description = _sentinel,
    Object? internal = _sentinel,
    Object? label = _sentinel,
    bool? list$,
    Object? max = _sentinel,
    Object? min = _sentinel,
    String? name,
    Object? nullable = _sentinel,
    Object? readonly = _sentinel,
    Object? step = _sentinel,
    String? type,
    Object? ui = _sentinel,
  });
}

final class _FloatCustomFieldConfigCopyWith
    implements FloatCustomFieldConfigCopyWith {
  const _FloatCustomFieldConfigCopyWith(this._value);

  final FloatCustomFieldConfig _value;

  @override
  FloatCustomFieldConfig call({
    Object? description = _sentinel,
    Object? internal = _sentinel,
    Object? label = _sentinel,
    Object? list$,
    Object? max = _sentinel,
    Object? min = _sentinel,
    Object? name,
    Object? nullable = _sentinel,
    Object? readonly = _sentinel,
    Object? step = _sentinel,
    Object? type,
    Object? ui = _sentinel,
  }) {
    _value;
    return FloatCustomFieldConfig.fromTrusted(
      description: _zorphyCopyWithIdentical(description, _sentinel)
          ? _value.description
          : description as List<LocalizedString>?,
      internal: _zorphyCopyWithIdentical(internal, _sentinel)
          ? _value.internal
          : internal as bool?,
      label: _zorphyCopyWithIdentical(label, _sentinel)
          ? _value.label
          : label as List<LocalizedString>?,
      list$: list$ == null ? _value.list$ : list$ as bool,
      max: _zorphyCopyWithIdentical(max, _sentinel)
          ? _value.max
          : max as double?,
      min: _zorphyCopyWithIdentical(min, _sentinel)
          ? _value.min
          : min as double?,
      name: name == null ? _value.name : name as String,
      nullable: _zorphyCopyWithIdentical(nullable, _sentinel)
          ? _value.nullable
          : nullable as bool?,
      readonly: _zorphyCopyWithIdentical(readonly, _sentinel)
          ? _value.readonly
          : readonly as bool?,
      step: _zorphyCopyWithIdentical(step, _sentinel)
          ? _value.step
          : step as double?,
      type: type == null ? _value.type : type as String,
      ui: _zorphyCopyWithIdentical(ui, _sentinel) ? _value.ui : ui,
    );
  }
}

class FloatCustomFieldConfigMockData {
  FloatCustomFieldConfigMockData._();

  static FloatCustomFieldConfig single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'FloatCustomFieldConfigMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return FloatCustomFieldConfig.fromTrusted(
      description: [
        ?LocalizedStringMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      internal: (seed + 701) % 2 == 0,
      label: [
        ?LocalizedStringMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      list$: seed.isEven,
      max: (seed % 97 + 876).toDouble() + 0.5,
      min: (seed % 97 + 114).toDouble() + 0.5,
      name: 'name-${seed}',
      nullable: (seed + 817) % 2 == 0,
      readonly: seed.isEven,
      step: (seed % 97 + 684).toDouble() + 0.5,
      type: 'type-${seed}',
    );
  }

  static FloatCustomFieldConfig? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<FloatCustomFieldConfig> list({int count = 10}) {
    return List<FloatCustomFieldConfig>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class FloatCustomFieldConfigWireFixtures {
  FloatCustomFieldConfigWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return FloatCustomFieldConfigMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..['description'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..['internal'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['label'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('list'));
    maps.add(Map<String, Object?>.of(base)..['list'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['max'] = 'not-a-number');
    maps.add(Map<String, Object?>.of(base)..['min'] = 'not-a-number');
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['nullable'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['readonly'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['step'] = 'not-a-number');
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

double? _boundaryDouble(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is double) {
    return value;
  }
  if (value is num) {
    return value.toDouble();
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'double',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [FloatCustomFieldConfig] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `FloatCustomFieldConfig.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class FloatCustomFieldConfigLenses {
  const FloatCustomFieldConfigLenses();

  ZorphyLens<FloatCustomFieldConfig, List<LocalizedString>?> get description =>
      const ZorphyLens<FloatCustomFieldConfig, List<LocalizedString>?>(
        path: FloatCustomFieldConfig.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static List<LocalizedString>? _getDescription(FloatCustomFieldConfig root) =>
      root.description;

  static FloatCustomFieldConfig _setDescription(
    FloatCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(description: value);

  ZorphyLens<FloatCustomFieldConfig, bool?> get internal =>
      const ZorphyLens<FloatCustomFieldConfig, bool?>(
        path: FloatCustomFieldConfig.internalPointer,
        get: _getInternal,
        set: _setInternal,
      );

  static bool? _getInternal(FloatCustomFieldConfig root) => root.internal;

  static FloatCustomFieldConfig _setInternal(
    FloatCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(internal: value);

  ZorphyLens<FloatCustomFieldConfig, List<LocalizedString>?> get label =>
      const ZorphyLens<FloatCustomFieldConfig, List<LocalizedString>?>(
        path: FloatCustomFieldConfig.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static List<LocalizedString>? _getLabel(FloatCustomFieldConfig root) =>
      root.label;

  static FloatCustomFieldConfig _setLabel(
    FloatCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(label: value);

  ZorphyLens<FloatCustomFieldConfig, bool> get list$ =>
      const ZorphyLens<FloatCustomFieldConfig, bool>(
        path: FloatCustomFieldConfig.list$Pointer,
        get: _getList$,
        set: _setList$,
      );

  static bool _getList$(FloatCustomFieldConfig root) => root.list$;

  static FloatCustomFieldConfig _setList$(
    FloatCustomFieldConfig root,
    bool value,
  ) => root.copyWith(list$: value);

  ZorphyLens<FloatCustomFieldConfig, double?> get max =>
      const ZorphyLens<FloatCustomFieldConfig, double?>(
        path: FloatCustomFieldConfig.maxPointer,
        get: _getMax,
        set: _setMax,
      );

  static double? _getMax(FloatCustomFieldConfig root) => root.max;

  static FloatCustomFieldConfig _setMax(
    FloatCustomFieldConfig root,
    double? value,
  ) => root.copyWith(max: value);

  ZorphyLens<FloatCustomFieldConfig, double?> get min =>
      const ZorphyLens<FloatCustomFieldConfig, double?>(
        path: FloatCustomFieldConfig.minPointer,
        get: _getMin,
        set: _setMin,
      );

  static double? _getMin(FloatCustomFieldConfig root) => root.min;

  static FloatCustomFieldConfig _setMin(
    FloatCustomFieldConfig root,
    double? value,
  ) => root.copyWith(min: value);

  ZorphyLens<FloatCustomFieldConfig, String> get name =>
      const ZorphyLens<FloatCustomFieldConfig, String>(
        path: FloatCustomFieldConfig.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(FloatCustomFieldConfig root) => root.name;

  static FloatCustomFieldConfig _setName(
    FloatCustomFieldConfig root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<FloatCustomFieldConfig, bool?> get nullable =>
      const ZorphyLens<FloatCustomFieldConfig, bool?>(
        path: FloatCustomFieldConfig.nullablePointer,
        get: _getNullable,
        set: _setNullable,
      );

  static bool? _getNullable(FloatCustomFieldConfig root) => root.nullable;

  static FloatCustomFieldConfig _setNullable(
    FloatCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(nullable: value);

  ZorphyLens<FloatCustomFieldConfig, bool?> get readonly =>
      const ZorphyLens<FloatCustomFieldConfig, bool?>(
        path: FloatCustomFieldConfig.readonlyPointer,
        get: _getReadonly,
        set: _setReadonly,
      );

  static bool? _getReadonly(FloatCustomFieldConfig root) => root.readonly;

  static FloatCustomFieldConfig _setReadonly(
    FloatCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(readonly: value);

  ZorphyLens<FloatCustomFieldConfig, double?> get step =>
      const ZorphyLens<FloatCustomFieldConfig, double?>(
        path: FloatCustomFieldConfig.stepPointer,
        get: _getStep,
        set: _setStep,
      );

  static double? _getStep(FloatCustomFieldConfig root) => root.step;

  static FloatCustomFieldConfig _setStep(
    FloatCustomFieldConfig root,
    double? value,
  ) => root.copyWith(step: value);

  ZorphyLens<FloatCustomFieldConfig, String> get type =>
      const ZorphyLens<FloatCustomFieldConfig, String>(
        path: FloatCustomFieldConfig.typePointer,
        get: _getType,
        set: _setType,
      );

  static String _getType(FloatCustomFieldConfig root) => root.type;

  static FloatCustomFieldConfig _setType(
    FloatCustomFieldConfig root,
    String value,
  ) => root.copyWith(type: value);

  ZorphyLens<FloatCustomFieldConfig, Object?> get ui =>
      const ZorphyLens<FloatCustomFieldConfig, Object?>(
        path: FloatCustomFieldConfig.uiPointer,
        get: _getUi,
        set: _setUi,
      );

  static Object? _getUi(FloatCustomFieldConfig root) => root.ui;

  static FloatCustomFieldConfig _setUi(
    FloatCustomFieldConfig root,
    Object? value,
  ) => root.copyWith(ui: value);
}

/// Typed field descriptors over [FloatCustomFieldConfig] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `FloatCustomFieldConfigFields.all`.
abstract final class FloatCustomFieldConfigFields {
  static const ZorphyField<FloatCustomFieldConfig, List<LocalizedString>?>
  description = ZorphyField<FloatCustomFieldConfig, List<LocalizedString>?>(
    name: 'description',
    jsonKey: 'description',
    pointer: FloatCustomFieldConfig.descriptionPointer,
    get: _getDescription,
    set: _setDescription,
  );

  static const ZorphyField<FloatCustomFieldConfig, bool?> internal =
      ZorphyField<FloatCustomFieldConfig, bool?>(
        name: 'internal',
        jsonKey: 'internal',
        pointer: FloatCustomFieldConfig.internalPointer,
        get: _getInternal,
        set: _setInternal,
      );

  static const ZorphyField<FloatCustomFieldConfig, List<LocalizedString>?>
  label = ZorphyField<FloatCustomFieldConfig, List<LocalizedString>?>(
    name: 'label',
    jsonKey: 'label',
    pointer: FloatCustomFieldConfig.labelPointer,
    get: _getLabel,
    set: _setLabel,
  );

  static const ZorphyField<FloatCustomFieldConfig, bool> list$ =
      ZorphyField<FloatCustomFieldConfig, bool>(
        name: 'list\$',
        jsonKey: 'list',
        pointer: FloatCustomFieldConfig.list$Pointer,
        wireName: 'list',
        get: _getList$,
        set: _setList$,
      );

  static const ZorphyField<FloatCustomFieldConfig, double?> max =
      ZorphyField<FloatCustomFieldConfig, double?>(
        name: 'max',
        jsonKey: 'max',
        pointer: FloatCustomFieldConfig.maxPointer,
        get: _getMax,
        set: _setMax,
      );

  static const ZorphyField<FloatCustomFieldConfig, double?> min =
      ZorphyField<FloatCustomFieldConfig, double?>(
        name: 'min',
        jsonKey: 'min',
        pointer: FloatCustomFieldConfig.minPointer,
        get: _getMin,
        set: _setMin,
      );

  static const ZorphyField<FloatCustomFieldConfig, String> name =
      ZorphyField<FloatCustomFieldConfig, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: FloatCustomFieldConfig.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<FloatCustomFieldConfig, bool?> nullable =
      ZorphyField<FloatCustomFieldConfig, bool?>(
        name: 'nullable',
        jsonKey: 'nullable',
        pointer: FloatCustomFieldConfig.nullablePointer,
        get: _getNullable,
        set: _setNullable,
      );

  static const ZorphyField<FloatCustomFieldConfig, bool?> readonly =
      ZorphyField<FloatCustomFieldConfig, bool?>(
        name: 'readonly',
        jsonKey: 'readonly',
        pointer: FloatCustomFieldConfig.readonlyPointer,
        get: _getReadonly,
        set: _setReadonly,
      );

  static const ZorphyField<FloatCustomFieldConfig, double?> step =
      ZorphyField<FloatCustomFieldConfig, double?>(
        name: 'step',
        jsonKey: 'step',
        pointer: FloatCustomFieldConfig.stepPointer,
        get: _getStep,
        set: _setStep,
      );

  static const ZorphyField<FloatCustomFieldConfig, String> type =
      ZorphyField<FloatCustomFieldConfig, String>(
        name: 'type',
        jsonKey: 'type',
        pointer: FloatCustomFieldConfig.typePointer,
        get: _getType,
        set: _setType,
      );

  static const ZorphyField<FloatCustomFieldConfig, Object?> ui =
      ZorphyField<FloatCustomFieldConfig, Object?>(
        name: 'ui',
        jsonKey: 'ui',
        pointer: FloatCustomFieldConfig.uiPointer,
        get: _getUi,
        set: _setUi,
      );

  static final List<ZorphyField<FloatCustomFieldConfig, Object?>> all =
      List.unmodifiable([
        description.asObject,
        internal.asObject,
        label.asObject,
        list$.asObject,
        max.asObject,
        min.asObject,
        name.asObject,
        nullable.asObject,
        readonly.asObject,
        step.asObject,
        type.asObject,
        ui.asObject,
      ]);

  static List<LocalizedString>? _getDescription(FloatCustomFieldConfig root) =>
      root.description;

  static FloatCustomFieldConfig _setDescription(
    FloatCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(description: value);

  static bool? _getInternal(FloatCustomFieldConfig root) => root.internal;

  static FloatCustomFieldConfig _setInternal(
    FloatCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(internal: value);

  static List<LocalizedString>? _getLabel(FloatCustomFieldConfig root) =>
      root.label;

  static FloatCustomFieldConfig _setLabel(
    FloatCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(label: value);

  static bool _getList$(FloatCustomFieldConfig root) => root.list$;

  static FloatCustomFieldConfig _setList$(
    FloatCustomFieldConfig root,
    bool value,
  ) => root.copyWith(list$: value);

  static double? _getMax(FloatCustomFieldConfig root) => root.max;

  static FloatCustomFieldConfig _setMax(
    FloatCustomFieldConfig root,
    double? value,
  ) => root.copyWith(max: value);

  static double? _getMin(FloatCustomFieldConfig root) => root.min;

  static FloatCustomFieldConfig _setMin(
    FloatCustomFieldConfig root,
    double? value,
  ) => root.copyWith(min: value);

  static String _getName(FloatCustomFieldConfig root) => root.name;

  static FloatCustomFieldConfig _setName(
    FloatCustomFieldConfig root,
    String value,
  ) => root.copyWith(name: value);

  static bool? _getNullable(FloatCustomFieldConfig root) => root.nullable;

  static FloatCustomFieldConfig _setNullable(
    FloatCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(nullable: value);

  static bool? _getReadonly(FloatCustomFieldConfig root) => root.readonly;

  static FloatCustomFieldConfig _setReadonly(
    FloatCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(readonly: value);

  static double? _getStep(FloatCustomFieldConfig root) => root.step;

  static FloatCustomFieldConfig _setStep(
    FloatCustomFieldConfig root,
    double? value,
  ) => root.copyWith(step: value);

  static String _getType(FloatCustomFieldConfig root) => root.type;

  static FloatCustomFieldConfig _setType(
    FloatCustomFieldConfig root,
    String value,
  ) => root.copyWith(type: value);

  static Object? _getUi(FloatCustomFieldConfig root) => root.ui;

  static FloatCustomFieldConfig _setUi(
    FloatCustomFieldConfig root,
    Object? value,
  ) => root.copyWith(ui: value);
}

/// The reflection-free value descriptor for [FloatCustomFieldConfig] (arrrrny/zorphy#1167).
final class _FloatCustomFieldConfigDescriptor
    implements ZorphyValueDescriptor<FloatCustomFieldConfig> {
  const _FloatCustomFieldConfigDescriptor._();

  static final List<ZorphyDescriptorField<FloatCustomFieldConfig, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<FloatCustomFieldConfig, Object?>(
      'description',
      (entity) => entity.description,
      (entity, value) =>
          entity.copyWith(description: value as List<LocalizedString>?),
    )),
    (ZorphyDescriptorField<FloatCustomFieldConfig, Object?>(
      'internal',
      (entity) => entity.internal,
      (entity, value) => entity.copyWith(internal: value as bool?),
    )),
    (ZorphyDescriptorField<FloatCustomFieldConfig, Object?>(
      'label',
      (entity) => entity.label,
      (entity, value) =>
          entity.copyWith(label: value as List<LocalizedString>?),
    )),
    (ZorphyDescriptorField<FloatCustomFieldConfig, Object?>(
      'list\$',
      (entity) => entity.list$,
      (entity, value) => entity.copyWith(list$: value as bool),
    )),
    (ZorphyDescriptorField<FloatCustomFieldConfig, Object?>(
      'max',
      (entity) => entity.max,
      (entity, value) => entity.copyWith(max: value as double?),
    )),
    (ZorphyDescriptorField<FloatCustomFieldConfig, Object?>(
      'min',
      (entity) => entity.min,
      (entity, value) => entity.copyWith(min: value as double?),
    )),
    (ZorphyDescriptorField<FloatCustomFieldConfig, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<FloatCustomFieldConfig, Object?>(
      'nullable',
      (entity) => entity.nullable,
      (entity, value) => entity.copyWith(nullable: value as bool?),
    )),
    (ZorphyDescriptorField<FloatCustomFieldConfig, Object?>(
      'readonly',
      (entity) => entity.readonly,
      (entity, value) => entity.copyWith(readonly: value as bool?),
    )),
    (ZorphyDescriptorField<FloatCustomFieldConfig, Object?>(
      'step',
      (entity) => entity.step,
      (entity, value) => entity.copyWith(step: value as double?),
    )),
    (ZorphyDescriptorField<FloatCustomFieldConfig, Object?>(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as String),
    )),
    (ZorphyDescriptorField<FloatCustomFieldConfig, Object?>(
      'ui',
      (entity) => entity.ui,
      (entity, value) => entity.copyWith(ui: value),
    )),
  ];

  static final List<String> _descriptorPointers = [
    FloatCustomFieldConfig.descriptionPointer,
    FloatCustomFieldConfig.internalPointer,
    FloatCustomFieldConfig.labelPointer,
    FloatCustomFieldConfig.list$Pointer,
    FloatCustomFieldConfig.maxPointer,
    FloatCustomFieldConfig.minPointer,
    FloatCustomFieldConfig.namePointer,
    FloatCustomFieldConfig.nullablePointer,
    FloatCustomFieldConfig.readonlyPointer,
    FloatCustomFieldConfig.stepPointer,
    FloatCustomFieldConfig.typePointer,
    FloatCustomFieldConfig.uiPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    FloatCustomFieldConfig.descriptionPointer,
    FloatCustomFieldConfig.internalPointer,
    FloatCustomFieldConfig.labelPointer,
    '/list',
    FloatCustomFieldConfig.maxPointer,
    FloatCustomFieldConfig.minPointer,
    FloatCustomFieldConfig.namePointer,
    FloatCustomFieldConfig.nullablePointer,
    FloatCustomFieldConfig.readonlyPointer,
    FloatCustomFieldConfig.stepPointer,
    FloatCustomFieldConfig.typePointer,
    FloatCustomFieldConfig.uiPointer,
  ];

  String get typeName {
    return 'FloatCustomFieldConfig';
  }

  List<ZorphyDescriptorField<FloatCustomFieldConfig, Object?>> get fields {
    return [
      ZorphyDescriptorField<FloatCustomFieldConfig, Object?>(
        'description',
        (entity) => entity.description,
        (entity, value) =>
            entity.copyWith(description: value as List<LocalizedString>?),
      ),
      ZorphyDescriptorField<FloatCustomFieldConfig, Object?>(
        'internal',
        (entity) => entity.internal,
        (entity, value) => entity.copyWith(internal: value as bool?),
      ),
      ZorphyDescriptorField<FloatCustomFieldConfig, Object?>(
        'label',
        (entity) => entity.label,
        (entity, value) =>
            entity.copyWith(label: value as List<LocalizedString>?),
      ),
      ZorphyDescriptorField<FloatCustomFieldConfig, Object?>(
        'list\$',
        (entity) => entity.list$,
        (entity, value) => entity.copyWith(list$: value as bool),
      ),
      ZorphyDescriptorField<FloatCustomFieldConfig, Object?>(
        'max',
        (entity) => entity.max,
        (entity, value) => entity.copyWith(max: value as double?),
      ),
      ZorphyDescriptorField<FloatCustomFieldConfig, Object?>(
        'min',
        (entity) => entity.min,
        (entity, value) => entity.copyWith(min: value as double?),
      ),
      ZorphyDescriptorField<FloatCustomFieldConfig, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<FloatCustomFieldConfig, Object?>(
        'nullable',
        (entity) => entity.nullable,
        (entity, value) => entity.copyWith(nullable: value as bool?),
      ),
      ZorphyDescriptorField<FloatCustomFieldConfig, Object?>(
        'readonly',
        (entity) => entity.readonly,
        (entity, value) => entity.copyWith(readonly: value as bool?),
      ),
      ZorphyDescriptorField<FloatCustomFieldConfig, Object?>(
        'step',
        (entity) => entity.step,
        (entity, value) => entity.copyWith(step: value as double?),
      ),
      ZorphyDescriptorField<FloatCustomFieldConfig, Object?>(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as String),
      ),
      ZorphyDescriptorField<FloatCustomFieldConfig, Object?>(
        'ui',
        (entity) => entity.ui,
        (entity, value) => entity.copyWith(ui: value),
      ),
    ];
  }

  Map<String, Object?> toWire(FloatCustomFieldConfig entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<FloatCustomFieldConfig> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return FloatCustomFieldConfig.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<FloatCustomFieldConfig, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<FloatCustomFieldConfig, Object?>?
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
