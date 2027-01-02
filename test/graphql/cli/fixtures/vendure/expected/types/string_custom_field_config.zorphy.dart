// dart format width=80
part of 'string_custom_field_config.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class StringCustomFieldConfig
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  StringCustomFieldConfig.fromTrusted({
    List<LocalizedString>? description,
    this.internal,
    List<LocalizedString>? label,
    this.length,
    required this.list$,
    required this.name,
    this.nullable,
    List<StringFieldOption>? options,
    this.pattern,
    this.readonly,
    required this.type,
    this.ui,
  }) : description = description == null
           ? null
           : List<LocalizedString>.unmodifiable(description),
       label = label == null ? null : List<LocalizedString>.unmodifiable(label),
       options = options == null
           ? null
           : List<StringFieldOption>.unmodifiable(options);

  final List<LocalizedString>? description;

  final bool? internal;

  final List<LocalizedString>? label;

  final int? length;

  final bool list$;

  final String name;

  final bool? nullable;

  final List<StringFieldOption>? options;

  final String? pattern;

  final bool? readonly;

  final String type;

  final Object? ui;

  static const StringCustomFieldConfigLenses lenses =
      StringCustomFieldConfigLenses();

  static const ZorphyValueDescriptor<StringCustomFieldConfig> descriptor =
      _StringCustomFieldConfigDescriptor._();

  static const String descriptionPointer = '/description';

  static const String internalPointer = '/internal';

  static const String labelPointer = '/label';

  static const String lengthPointer = '/length';

  static const String list$Pointer = '/list';

  static const String namePointer = '/name';

  static const String nullablePointer = '/nullable';

  static const String optionsPointer = '/options';

  static const String patternPointer = '/pattern';

  static const String readonlyPointer = '/readonly';

  static const String typePointer = '/type';

  static const String uiPointer = '/ui';

  StringCustomFieldConfigCopyWith get copyWith =>
      _StringCustomFieldConfigCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is StringCustomFieldConfig &&
        ZorphyCollections.equals(this.description, other.description) &&
        this.internal == other.internal &&
        ZorphyCollections.equals(this.label, other.label) &&
        this.length == other.length &&
        this.list$ == other.list$ &&
        this.name == other.name &&
        this.nullable == other.nullable &&
        ZorphyCollections.equals(this.options, other.options) &&
        this.pattern == other.pattern &&
        this.readonly == other.readonly &&
        this.type == other.type &&
        this.ui == other.ui;
  }

  @override
  int get hashCode => Object.hashAll([
    ZorphyCollections.hash(description),
    internal,
    ZorphyCollections.hash(label),
    length,
    list$,
    name,
    nullable,
    ZorphyCollections.hash(options),
    pattern,
    readonly,
    type,
    ui,
  ]);

  @override
  String toString() =>
      'StringCustomFieldConfig(description: ${description}, internal: ${internal}, label: ${label}, length: ${length}, list\$: ${list$}, name: ${name}, nullable: ${nullable}, options: ${options}, pattern: ${pattern}, readonly: ${readonly}, type: ${type}, ui: ${ui})';

  static ZorphyBoundaryResult<StringCustomFieldConfig> fromWire(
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
      return BoundaryErr<StringCustomFieldConfig>(
        targetType: 'StringCustomFieldConfig',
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
          'length',
          'list',
          'name',
          'nullable',
          'options',
          'pattern',
          'readonly',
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
    final Object? raw_length = rawMap['length'];
    int? _length;
    if (raw_length != null) {
      _length = _boundaryAs<int>(raw_length, lengthPointer, violations);
    }
    final Object? raw_list$ = rawMap['list'];
    final bool? _list$ = _boundaryAs<bool>(raw_list$, list$Pointer, violations);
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
    final Object? raw_options = rawMap['options'];
    List<StringFieldOption>? _options;
    if (raw_options != null) {
      final list_options = _boundaryList(
        raw_options,
        optionsPointer,
        violations,
      );
      if (list_options != null) {
        final decoded_options = <StringFieldOption>[];
        for (var i = 0; i < list_options.length; i++) {
          final path_options = optionsPointer + '[$i]';
          final element_options = _boundaryObject(
            list_options[i],
            path_options,
            violations,
          );
          if (element_options != null) {
            StringFieldOption.fromWire(
              element_options,
              mode: mode,
              depth: depth + 1,
              maxDepth: maxDepth,
            ).fold(
              (value) => decoded_options.add(value),
              (error) => violations.addAll(
                _boundaryPrefix(error.violations, path_options),
              ),
            );
          }
        }
        _options = decoded_options;
      }
    }
    final Object? raw_pattern = rawMap['pattern'];
    String? _pattern;
    if (raw_pattern != null) {
      _pattern = _boundaryAs<String>(raw_pattern, patternPointer, violations);
    }
    final Object? raw_readonly = rawMap['readonly'];
    bool? _readonly;
    if (raw_readonly != null) {
      _readonly = _boundaryAs<bool>(raw_readonly, readonlyPointer, violations);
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
      return BoundaryErr<StringCustomFieldConfig>(
        targetType: 'StringCustomFieldConfig',
        violations: violations,
      );
    }
    return BoundaryOk<StringCustomFieldConfig>(
      StringCustomFieldConfig.fromTrusted(
        description: _description,
        internal: _internal,
        label: _label,
        length: _length,
        list$: _list$!,
        name: _name!,
        nullable: _nullable,
        options: _options,
        pattern: _pattern,
        readonly: _readonly,
        type: _type!,
        ui: _ui,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding StringCustomFieldConfig',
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
    final _length = this.length;
    if (_length != null) {
      map['length'] = _length;
    }
    map['list'] = this.list$;
    map['name'] = this.name;
    final _nullable = this.nullable;
    if (_nullable != null) {
      map['nullable'] = _nullable;
    }
    final _options = this.options;
    if (_options != null) {
      map['options'] = _options
          .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
          .toList();
    }
    final _pattern = this.pattern;
    if (_pattern != null) {
      map['pattern'] = _pattern;
    }
    final _readonly = this.readonly;
    if (_readonly != null) {
      map['readonly'] = _readonly;
    }
    map['type'] = this.type;
    final _ui = this.ui;
    if (_ui != null) {
      map['ui'] = _ui;
    }
    return map;
  }

  static ZorphyBoundaryResult<StringCustomFieldConfig> fromJson(
    Map<String, dynamic> json,
  ) {
    return StringCustomFieldConfig.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [StringCustomFieldConfig].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<StringCustomFieldConfig, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      descriptionPointer => ZorphyLens<StringCustomFieldConfig, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) =>
            root.copyWith(description: value as List<LocalizedString>?),
      ),
      internalPointer => ZorphyLens<StringCustomFieldConfig, Object?>(
        path: internalPointer,
        get: (root) => root.internal,
        set: (root, value) => root.copyWith(internal: value as bool?),
      ),
      labelPointer => ZorphyLens<StringCustomFieldConfig, Object?>(
        path: labelPointer,
        get: (root) => root.label,
        set: (root, value) =>
            root.copyWith(label: value as List<LocalizedString>?),
      ),
      lengthPointer => ZorphyLens<StringCustomFieldConfig, Object?>(
        path: lengthPointer,
        get: (root) => root.length,
        set: (root, value) => root.copyWith(length: value as int?),
      ),
      list$Pointer => ZorphyLens<StringCustomFieldConfig, Object?>(
        path: list$Pointer,
        get: (root) => root.list$,
        set: (root, value) => root.copyWith(list$: value as bool),
      ),
      namePointer => ZorphyLens<StringCustomFieldConfig, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      nullablePointer => ZorphyLens<StringCustomFieldConfig, Object?>(
        path: nullablePointer,
        get: (root) => root.nullable,
        set: (root, value) => root.copyWith(nullable: value as bool?),
      ),
      optionsPointer => ZorphyLens<StringCustomFieldConfig, Object?>(
        path: optionsPointer,
        get: (root) => root.options,
        set: (root, value) =>
            root.copyWith(options: value as List<StringFieldOption>?),
      ),
      patternPointer => ZorphyLens<StringCustomFieldConfig, Object?>(
        path: patternPointer,
        get: (root) => root.pattern,
        set: (root, value) => root.copyWith(pattern: value as String?),
      ),
      readonlyPointer => ZorphyLens<StringCustomFieldConfig, Object?>(
        path: readonlyPointer,
        get: (root) => root.readonly,
        set: (root, value) => root.copyWith(readonly: value as bool?),
      ),
      typePointer => ZorphyLens<StringCustomFieldConfig, Object?>(
        path: typePointer,
        get: (root) => root.type,
        set: (root, value) => root.copyWith(type: value as String),
      ),
      uiPointer => ZorphyLens<StringCustomFieldConfig, Object?>(
        path: uiPointer,
        get: (root) => root.ui,
        set: (root, value) => root.copyWith(ui: value),
      ),
      _ => null,
    };
  }
}

abstract interface class StringCustomFieldConfigCopyWith {
  StringCustomFieldConfig call({
    Object? description = _sentinel,
    Object? internal = _sentinel,
    Object? label = _sentinel,
    Object? length = _sentinel,
    bool? list$,
    String? name,
    Object? nullable = _sentinel,
    Object? options = _sentinel,
    Object? pattern = _sentinel,
    Object? readonly = _sentinel,
    String? type,
    Object? ui = _sentinel,
  });
}

final class _StringCustomFieldConfigCopyWith
    implements StringCustomFieldConfigCopyWith {
  const _StringCustomFieldConfigCopyWith(this._value);

  final StringCustomFieldConfig _value;

  @override
  StringCustomFieldConfig call({
    Object? description = _sentinel,
    Object? internal = _sentinel,
    Object? label = _sentinel,
    Object? length = _sentinel,
    Object? list$,
    Object? name,
    Object? nullable = _sentinel,
    Object? options = _sentinel,
    Object? pattern = _sentinel,
    Object? readonly = _sentinel,
    Object? type,
    Object? ui = _sentinel,
  }) {
    _value;
    return StringCustomFieldConfig.fromTrusted(
      description: _zorphyCopyWithIdentical(description, _sentinel)
          ? _value.description
          : description as List<LocalizedString>?,
      internal: _zorphyCopyWithIdentical(internal, _sentinel)
          ? _value.internal
          : internal as bool?,
      label: _zorphyCopyWithIdentical(label, _sentinel)
          ? _value.label
          : label as List<LocalizedString>?,
      length: _zorphyCopyWithIdentical(length, _sentinel)
          ? _value.length
          : length as int?,
      list$: list$ == null ? _value.list$ : list$ as bool,
      name: name == null ? _value.name : name as String,
      nullable: _zorphyCopyWithIdentical(nullable, _sentinel)
          ? _value.nullable
          : nullable as bool?,
      options: _zorphyCopyWithIdentical(options, _sentinel)
          ? _value.options
          : options as List<StringFieldOption>?,
      pattern: _zorphyCopyWithIdentical(pattern, _sentinel)
          ? _value.pattern
          : pattern as String?,
      readonly: _zorphyCopyWithIdentical(readonly, _sentinel)
          ? _value.readonly
          : readonly as bool?,
      type: type == null ? _value.type : type as String,
      ui: _zorphyCopyWithIdentical(ui, _sentinel) ? _value.ui : ui,
    );
  }
}

class StringCustomFieldConfigMockData {
  StringCustomFieldConfigMockData._();

  static StringCustomFieldConfig single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'StringCustomFieldConfigMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return StringCustomFieldConfig.fromTrusted(
      description: [
        ?LocalizedStringMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      internal: (seed + 701) % 2 == 0,
      label: [
        ?LocalizedStringMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      length: seed % 97 + 622,
      list$: seed.isEven,
      name: 'name-${seed}',
      nullable: (seed + 817) % 2 == 0,
      options: [
        ?StringFieldOptionMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      pattern: 'pattern-${seed}',
      readonly: seed.isEven,
      type: 'type-${seed}',
    );
  }

  static StringCustomFieldConfig? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<StringCustomFieldConfig> list({int count = 10}) {
    return List<StringCustomFieldConfig>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class StringCustomFieldConfigWireFixtures {
  StringCustomFieldConfigWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return StringCustomFieldConfigMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..['description'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..['internal'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['label'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..['length'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('list'));
    maps.add(Map<String, Object?>.of(base)..['list'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['nullable'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['options'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..['pattern'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['readonly'] = 'not-a-bool');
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

/// Typed lenses over [StringCustomFieldConfig] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `StringCustomFieldConfig.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class StringCustomFieldConfigLenses {
  const StringCustomFieldConfigLenses();

  ZorphyLens<StringCustomFieldConfig, List<LocalizedString>?> get description =>
      const ZorphyLens<StringCustomFieldConfig, List<LocalizedString>?>(
        path: StringCustomFieldConfig.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static List<LocalizedString>? _getDescription(StringCustomFieldConfig root) =>
      root.description;

  static StringCustomFieldConfig _setDescription(
    StringCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(description: value);

  ZorphyLens<StringCustomFieldConfig, bool?> get internal =>
      const ZorphyLens<StringCustomFieldConfig, bool?>(
        path: StringCustomFieldConfig.internalPointer,
        get: _getInternal,
        set: _setInternal,
      );

  static bool? _getInternal(StringCustomFieldConfig root) => root.internal;

  static StringCustomFieldConfig _setInternal(
    StringCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(internal: value);

  ZorphyLens<StringCustomFieldConfig, List<LocalizedString>?> get label =>
      const ZorphyLens<StringCustomFieldConfig, List<LocalizedString>?>(
        path: StringCustomFieldConfig.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static List<LocalizedString>? _getLabel(StringCustomFieldConfig root) =>
      root.label;

  static StringCustomFieldConfig _setLabel(
    StringCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(label: value);

  ZorphyLens<StringCustomFieldConfig, int?> get length =>
      const ZorphyLens<StringCustomFieldConfig, int?>(
        path: StringCustomFieldConfig.lengthPointer,
        get: _getLength,
        set: _setLength,
      );

  static int? _getLength(StringCustomFieldConfig root) => root.length;

  static StringCustomFieldConfig _setLength(
    StringCustomFieldConfig root,
    int? value,
  ) => root.copyWith(length: value);

  ZorphyLens<StringCustomFieldConfig, bool> get list$ =>
      const ZorphyLens<StringCustomFieldConfig, bool>(
        path: StringCustomFieldConfig.list$Pointer,
        get: _getList$,
        set: _setList$,
      );

  static bool _getList$(StringCustomFieldConfig root) => root.list$;

  static StringCustomFieldConfig _setList$(
    StringCustomFieldConfig root,
    bool value,
  ) => root.copyWith(list$: value);

  ZorphyLens<StringCustomFieldConfig, String> get name =>
      const ZorphyLens<StringCustomFieldConfig, String>(
        path: StringCustomFieldConfig.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(StringCustomFieldConfig root) => root.name;

  static StringCustomFieldConfig _setName(
    StringCustomFieldConfig root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<StringCustomFieldConfig, bool?> get nullable =>
      const ZorphyLens<StringCustomFieldConfig, bool?>(
        path: StringCustomFieldConfig.nullablePointer,
        get: _getNullable,
        set: _setNullable,
      );

  static bool? _getNullable(StringCustomFieldConfig root) => root.nullable;

  static StringCustomFieldConfig _setNullable(
    StringCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(nullable: value);

  ZorphyLens<StringCustomFieldConfig, List<StringFieldOption>?> get options =>
      const ZorphyLens<StringCustomFieldConfig, List<StringFieldOption>?>(
        path: StringCustomFieldConfig.optionsPointer,
        get: _getOptions,
        set: _setOptions,
      );

  static List<StringFieldOption>? _getOptions(StringCustomFieldConfig root) =>
      root.options;

  static StringCustomFieldConfig _setOptions(
    StringCustomFieldConfig root,
    List<StringFieldOption>? value,
  ) => root.copyWith(options: value);

  ZorphyLens<StringCustomFieldConfig, String?> get pattern =>
      const ZorphyLens<StringCustomFieldConfig, String?>(
        path: StringCustomFieldConfig.patternPointer,
        get: _getPattern,
        set: _setPattern,
      );

  static String? _getPattern(StringCustomFieldConfig root) => root.pattern;

  static StringCustomFieldConfig _setPattern(
    StringCustomFieldConfig root,
    String? value,
  ) => root.copyWith(pattern: value);

  ZorphyLens<StringCustomFieldConfig, bool?> get readonly =>
      const ZorphyLens<StringCustomFieldConfig, bool?>(
        path: StringCustomFieldConfig.readonlyPointer,
        get: _getReadonly,
        set: _setReadonly,
      );

  static bool? _getReadonly(StringCustomFieldConfig root) => root.readonly;

  static StringCustomFieldConfig _setReadonly(
    StringCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(readonly: value);

  ZorphyLens<StringCustomFieldConfig, String> get type =>
      const ZorphyLens<StringCustomFieldConfig, String>(
        path: StringCustomFieldConfig.typePointer,
        get: _getType,
        set: _setType,
      );

  static String _getType(StringCustomFieldConfig root) => root.type;

  static StringCustomFieldConfig _setType(
    StringCustomFieldConfig root,
    String value,
  ) => root.copyWith(type: value);

  ZorphyLens<StringCustomFieldConfig, Object?> get ui =>
      const ZorphyLens<StringCustomFieldConfig, Object?>(
        path: StringCustomFieldConfig.uiPointer,
        get: _getUi,
        set: _setUi,
      );

  static Object? _getUi(StringCustomFieldConfig root) => root.ui;

  static StringCustomFieldConfig _setUi(
    StringCustomFieldConfig root,
    Object? value,
  ) => root.copyWith(ui: value);
}

/// Typed field descriptors over [StringCustomFieldConfig] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `StringCustomFieldConfigFields.all`.
abstract final class StringCustomFieldConfigFields {
  static const ZorphyField<StringCustomFieldConfig, List<LocalizedString>?>
  description = ZorphyField<StringCustomFieldConfig, List<LocalizedString>?>(
    name: 'description',
    jsonKey: 'description',
    pointer: StringCustomFieldConfig.descriptionPointer,
    get: _getDescription,
    set: _setDescription,
  );

  static const ZorphyField<StringCustomFieldConfig, bool?> internal =
      ZorphyField<StringCustomFieldConfig, bool?>(
        name: 'internal',
        jsonKey: 'internal',
        pointer: StringCustomFieldConfig.internalPointer,
        get: _getInternal,
        set: _setInternal,
      );

  static const ZorphyField<StringCustomFieldConfig, List<LocalizedString>?>
  label = ZorphyField<StringCustomFieldConfig, List<LocalizedString>?>(
    name: 'label',
    jsonKey: 'label',
    pointer: StringCustomFieldConfig.labelPointer,
    get: _getLabel,
    set: _setLabel,
  );

  static const ZorphyField<StringCustomFieldConfig, int?> length =
      ZorphyField<StringCustomFieldConfig, int?>(
        name: 'length',
        jsonKey: 'length',
        pointer: StringCustomFieldConfig.lengthPointer,
        get: _getLength,
        set: _setLength,
      );

  static const ZorphyField<StringCustomFieldConfig, bool> list$ =
      ZorphyField<StringCustomFieldConfig, bool>(
        name: 'list\$',
        jsonKey: 'list',
        pointer: StringCustomFieldConfig.list$Pointer,
        wireName: 'list',
        get: _getList$,
        set: _setList$,
      );

  static const ZorphyField<StringCustomFieldConfig, String> name =
      ZorphyField<StringCustomFieldConfig, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: StringCustomFieldConfig.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<StringCustomFieldConfig, bool?> nullable =
      ZorphyField<StringCustomFieldConfig, bool?>(
        name: 'nullable',
        jsonKey: 'nullable',
        pointer: StringCustomFieldConfig.nullablePointer,
        get: _getNullable,
        set: _setNullable,
      );

  static const ZorphyField<StringCustomFieldConfig, List<StringFieldOption>?>
  options = ZorphyField<StringCustomFieldConfig, List<StringFieldOption>?>(
    name: 'options',
    jsonKey: 'options',
    pointer: StringCustomFieldConfig.optionsPointer,
    get: _getOptions,
    set: _setOptions,
  );

  static const ZorphyField<StringCustomFieldConfig, String?> pattern =
      ZorphyField<StringCustomFieldConfig, String?>(
        name: 'pattern',
        jsonKey: 'pattern',
        pointer: StringCustomFieldConfig.patternPointer,
        get: _getPattern,
        set: _setPattern,
      );

  static const ZorphyField<StringCustomFieldConfig, bool?> readonly =
      ZorphyField<StringCustomFieldConfig, bool?>(
        name: 'readonly',
        jsonKey: 'readonly',
        pointer: StringCustomFieldConfig.readonlyPointer,
        get: _getReadonly,
        set: _setReadonly,
      );

  static const ZorphyField<StringCustomFieldConfig, String> type =
      ZorphyField<StringCustomFieldConfig, String>(
        name: 'type',
        jsonKey: 'type',
        pointer: StringCustomFieldConfig.typePointer,
        get: _getType,
        set: _setType,
      );

  static const ZorphyField<StringCustomFieldConfig, Object?> ui =
      ZorphyField<StringCustomFieldConfig, Object?>(
        name: 'ui',
        jsonKey: 'ui',
        pointer: StringCustomFieldConfig.uiPointer,
        get: _getUi,
        set: _setUi,
      );

  static final List<ZorphyField<StringCustomFieldConfig, Object?>> all =
      List.unmodifiable([
        description.asObject,
        internal.asObject,
        label.asObject,
        length.asObject,
        list$.asObject,
        name.asObject,
        nullable.asObject,
        options.asObject,
        pattern.asObject,
        readonly.asObject,
        type.asObject,
        ui.asObject,
      ]);

  static List<LocalizedString>? _getDescription(StringCustomFieldConfig root) =>
      root.description;

  static StringCustomFieldConfig _setDescription(
    StringCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(description: value);

  static bool? _getInternal(StringCustomFieldConfig root) => root.internal;

  static StringCustomFieldConfig _setInternal(
    StringCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(internal: value);

  static List<LocalizedString>? _getLabel(StringCustomFieldConfig root) =>
      root.label;

  static StringCustomFieldConfig _setLabel(
    StringCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(label: value);

  static int? _getLength(StringCustomFieldConfig root) => root.length;

  static StringCustomFieldConfig _setLength(
    StringCustomFieldConfig root,
    int? value,
  ) => root.copyWith(length: value);

  static bool _getList$(StringCustomFieldConfig root) => root.list$;

  static StringCustomFieldConfig _setList$(
    StringCustomFieldConfig root,
    bool value,
  ) => root.copyWith(list$: value);

  static String _getName(StringCustomFieldConfig root) => root.name;

  static StringCustomFieldConfig _setName(
    StringCustomFieldConfig root,
    String value,
  ) => root.copyWith(name: value);

  static bool? _getNullable(StringCustomFieldConfig root) => root.nullable;

  static StringCustomFieldConfig _setNullable(
    StringCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(nullable: value);

  static List<StringFieldOption>? _getOptions(StringCustomFieldConfig root) =>
      root.options;

  static StringCustomFieldConfig _setOptions(
    StringCustomFieldConfig root,
    List<StringFieldOption>? value,
  ) => root.copyWith(options: value);

  static String? _getPattern(StringCustomFieldConfig root) => root.pattern;

  static StringCustomFieldConfig _setPattern(
    StringCustomFieldConfig root,
    String? value,
  ) => root.copyWith(pattern: value);

  static bool? _getReadonly(StringCustomFieldConfig root) => root.readonly;

  static StringCustomFieldConfig _setReadonly(
    StringCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(readonly: value);

  static String _getType(StringCustomFieldConfig root) => root.type;

  static StringCustomFieldConfig _setType(
    StringCustomFieldConfig root,
    String value,
  ) => root.copyWith(type: value);

  static Object? _getUi(StringCustomFieldConfig root) => root.ui;

  static StringCustomFieldConfig _setUi(
    StringCustomFieldConfig root,
    Object? value,
  ) => root.copyWith(ui: value);
}

/// The reflection-free value descriptor for [StringCustomFieldConfig] (arrrrny/zorphy#1167).
final class _StringCustomFieldConfigDescriptor
    implements ZorphyValueDescriptor<StringCustomFieldConfig> {
  const _StringCustomFieldConfigDescriptor._();

  static final List<ZorphyDescriptorField<StringCustomFieldConfig, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<StringCustomFieldConfig, Object?>(
      'description',
      (entity) => entity.description,
      (entity, value) =>
          entity.copyWith(description: value as List<LocalizedString>?),
    )),
    (ZorphyDescriptorField<StringCustomFieldConfig, Object?>(
      'internal',
      (entity) => entity.internal,
      (entity, value) => entity.copyWith(internal: value as bool?),
    )),
    (ZorphyDescriptorField<StringCustomFieldConfig, Object?>(
      'label',
      (entity) => entity.label,
      (entity, value) =>
          entity.copyWith(label: value as List<LocalizedString>?),
    )),
    (ZorphyDescriptorField<StringCustomFieldConfig, Object?>(
      'length',
      (entity) => entity.length,
      (entity, value) => entity.copyWith(length: value as int?),
    )),
    (ZorphyDescriptorField<StringCustomFieldConfig, Object?>(
      'list\$',
      (entity) => entity.list$,
      (entity, value) => entity.copyWith(list$: value as bool),
    )),
    (ZorphyDescriptorField<StringCustomFieldConfig, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<StringCustomFieldConfig, Object?>(
      'nullable',
      (entity) => entity.nullable,
      (entity, value) => entity.copyWith(nullable: value as bool?),
    )),
    (ZorphyDescriptorField<StringCustomFieldConfig, Object?>(
      'options',
      (entity) => entity.options,
      (entity, value) =>
          entity.copyWith(options: value as List<StringFieldOption>?),
    )),
    (ZorphyDescriptorField<StringCustomFieldConfig, Object?>(
      'pattern',
      (entity) => entity.pattern,
      (entity, value) => entity.copyWith(pattern: value as String?),
    )),
    (ZorphyDescriptorField<StringCustomFieldConfig, Object?>(
      'readonly',
      (entity) => entity.readonly,
      (entity, value) => entity.copyWith(readonly: value as bool?),
    )),
    (ZorphyDescriptorField<StringCustomFieldConfig, Object?>(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as String),
    )),
    (ZorphyDescriptorField<StringCustomFieldConfig, Object?>(
      'ui',
      (entity) => entity.ui,
      (entity, value) => entity.copyWith(ui: value),
    )),
  ];

  static final List<String> _descriptorPointers = [
    StringCustomFieldConfig.descriptionPointer,
    StringCustomFieldConfig.internalPointer,
    StringCustomFieldConfig.labelPointer,
    StringCustomFieldConfig.lengthPointer,
    StringCustomFieldConfig.list$Pointer,
    StringCustomFieldConfig.namePointer,
    StringCustomFieldConfig.nullablePointer,
    StringCustomFieldConfig.optionsPointer,
    StringCustomFieldConfig.patternPointer,
    StringCustomFieldConfig.readonlyPointer,
    StringCustomFieldConfig.typePointer,
    StringCustomFieldConfig.uiPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    StringCustomFieldConfig.descriptionPointer,
    StringCustomFieldConfig.internalPointer,
    StringCustomFieldConfig.labelPointer,
    StringCustomFieldConfig.lengthPointer,
    '/list',
    StringCustomFieldConfig.namePointer,
    StringCustomFieldConfig.nullablePointer,
    StringCustomFieldConfig.optionsPointer,
    StringCustomFieldConfig.patternPointer,
    StringCustomFieldConfig.readonlyPointer,
    StringCustomFieldConfig.typePointer,
    StringCustomFieldConfig.uiPointer,
  ];

  String get typeName {
    return 'StringCustomFieldConfig';
  }

  List<ZorphyDescriptorField<StringCustomFieldConfig, Object?>> get fields {
    return [
      ZorphyDescriptorField<StringCustomFieldConfig, Object?>(
        'description',
        (entity) => entity.description,
        (entity, value) =>
            entity.copyWith(description: value as List<LocalizedString>?),
      ),
      ZorphyDescriptorField<StringCustomFieldConfig, Object?>(
        'internal',
        (entity) => entity.internal,
        (entity, value) => entity.copyWith(internal: value as bool?),
      ),
      ZorphyDescriptorField<StringCustomFieldConfig, Object?>(
        'label',
        (entity) => entity.label,
        (entity, value) =>
            entity.copyWith(label: value as List<LocalizedString>?),
      ),
      ZorphyDescriptorField<StringCustomFieldConfig, Object?>(
        'length',
        (entity) => entity.length,
        (entity, value) => entity.copyWith(length: value as int?),
      ),
      ZorphyDescriptorField<StringCustomFieldConfig, Object?>(
        'list\$',
        (entity) => entity.list$,
        (entity, value) => entity.copyWith(list$: value as bool),
      ),
      ZorphyDescriptorField<StringCustomFieldConfig, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<StringCustomFieldConfig, Object?>(
        'nullable',
        (entity) => entity.nullable,
        (entity, value) => entity.copyWith(nullable: value as bool?),
      ),
      ZorphyDescriptorField<StringCustomFieldConfig, Object?>(
        'options',
        (entity) => entity.options,
        (entity, value) =>
            entity.copyWith(options: value as List<StringFieldOption>?),
      ),
      ZorphyDescriptorField<StringCustomFieldConfig, Object?>(
        'pattern',
        (entity) => entity.pattern,
        (entity, value) => entity.copyWith(pattern: value as String?),
      ),
      ZorphyDescriptorField<StringCustomFieldConfig, Object?>(
        'readonly',
        (entity) => entity.readonly,
        (entity, value) => entity.copyWith(readonly: value as bool?),
      ),
      ZorphyDescriptorField<StringCustomFieldConfig, Object?>(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as String),
      ),
      ZorphyDescriptorField<StringCustomFieldConfig, Object?>(
        'ui',
        (entity) => entity.ui,
        (entity, value) => entity.copyWith(ui: value),
      ),
    ];
  }

  Map<String, Object?> toWire(StringCustomFieldConfig entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<StringCustomFieldConfig> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return StringCustomFieldConfig.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<StringCustomFieldConfig, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<StringCustomFieldConfig, Object?>?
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
