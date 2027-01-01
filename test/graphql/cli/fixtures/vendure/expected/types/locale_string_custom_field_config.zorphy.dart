// dart format width=80
part of 'locale_string_custom_field_config.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class LocaleStringCustomFieldConfig
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  LocaleStringCustomFieldConfig.fromTrusted({
    List<LocalizedString>? description,
    this.internal,
    List<LocalizedString>? label,
    this.length,
    required this.list$,
    required this.name,
    this.nullable,
    this.pattern,
    this.readonly,
    required this.type,
    this.ui,
  }) : description = description == null
           ? null
           : List<LocalizedString>.unmodifiable(description),
       label = label == null ? null : List<LocalizedString>.unmodifiable(label);

  final List<LocalizedString>? description;

  final bool? internal;

  final List<LocalizedString>? label;

  final int? length;

  final bool list$;

  final String name;

  final bool? nullable;

  final String? pattern;

  final bool? readonly;

  final String type;

  final Object? ui;

  static const LocaleStringCustomFieldConfigLenses lenses =
      LocaleStringCustomFieldConfigLenses();

  static const ZorphyValueDescriptor<LocaleStringCustomFieldConfig> descriptor =
      _LocaleStringCustomFieldConfigDescriptor._();

  static const String descriptionPointer = '/description';

  static const String internalPointer = '/internal';

  static const String labelPointer = '/label';

  static const String lengthPointer = '/length';

  static const String list$Pointer = '/list';

  static const String namePointer = '/name';

  static const String nullablePointer = '/nullable';

  static const String patternPointer = '/pattern';

  static const String readonlyPointer = '/readonly';

  static const String typePointer = '/type';

  static const String uiPointer = '/ui';

  LocaleStringCustomFieldConfigCopyWith get copyWith =>
      _LocaleStringCustomFieldConfigCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LocaleStringCustomFieldConfig &&
        ZorphyCollections.equals(this.description, other.description) &&
        this.internal == other.internal &&
        ZorphyCollections.equals(this.label, other.label) &&
        this.length == other.length &&
        this.list$ == other.list$ &&
        this.name == other.name &&
        this.nullable == other.nullable &&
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
    pattern,
    readonly,
    type,
    ui,
  ]);

  @override
  String toString() =>
      'LocaleStringCustomFieldConfig(description: ${description}, internal: ${internal}, label: ${label}, length: ${length}, list\$: ${list$}, name: ${name}, nullable: ${nullable}, pattern: ${pattern}, readonly: ${readonly}, type: ${type}, ui: ${ui})';

  static ZorphyBoundaryResult<LocaleStringCustomFieldConfig> fromWire(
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
      return BoundaryErr<LocaleStringCustomFieldConfig>(
        targetType: 'LocaleStringCustomFieldConfig',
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
      return BoundaryErr<LocaleStringCustomFieldConfig>(
        targetType: 'LocaleStringCustomFieldConfig',
        violations: violations,
      );
    }
    return BoundaryOk<LocaleStringCustomFieldConfig>(
      LocaleStringCustomFieldConfig.fromTrusted(
        description: _description,
        internal: _internal,
        label: _label,
        length: _length,
        list$: _list$!,
        name: _name!,
        nullable: _nullable,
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding LocaleStringCustomFieldConfig',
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

  static ZorphyBoundaryResult<LocaleStringCustomFieldConfig> fromJson(
    Map<String, dynamic> json,
  ) {
    return LocaleStringCustomFieldConfig.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [LocaleStringCustomFieldConfig].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<LocaleStringCustomFieldConfig, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      descriptionPointer => ZorphyLens<LocaleStringCustomFieldConfig, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) =>
            root.copyWith(description: value as List<LocalizedString>?),
      ),
      internalPointer => ZorphyLens<LocaleStringCustomFieldConfig, Object?>(
        path: internalPointer,
        get: (root) => root.internal,
        set: (root, value) => root.copyWith(internal: value as bool?),
      ),
      labelPointer => ZorphyLens<LocaleStringCustomFieldConfig, Object?>(
        path: labelPointer,
        get: (root) => root.label,
        set: (root, value) =>
            root.copyWith(label: value as List<LocalizedString>?),
      ),
      lengthPointer => ZorphyLens<LocaleStringCustomFieldConfig, Object?>(
        path: lengthPointer,
        get: (root) => root.length,
        set: (root, value) => root.copyWith(length: value as int?),
      ),
      list$Pointer => ZorphyLens<LocaleStringCustomFieldConfig, Object?>(
        path: list$Pointer,
        get: (root) => root.list$,
        set: (root, value) => root.copyWith(list$: value as bool),
      ),
      namePointer => ZorphyLens<LocaleStringCustomFieldConfig, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      nullablePointer => ZorphyLens<LocaleStringCustomFieldConfig, Object?>(
        path: nullablePointer,
        get: (root) => root.nullable,
        set: (root, value) => root.copyWith(nullable: value as bool?),
      ),
      patternPointer => ZorphyLens<LocaleStringCustomFieldConfig, Object?>(
        path: patternPointer,
        get: (root) => root.pattern,
        set: (root, value) => root.copyWith(pattern: value as String?),
      ),
      readonlyPointer => ZorphyLens<LocaleStringCustomFieldConfig, Object?>(
        path: readonlyPointer,
        get: (root) => root.readonly,
        set: (root, value) => root.copyWith(readonly: value as bool?),
      ),
      typePointer => ZorphyLens<LocaleStringCustomFieldConfig, Object?>(
        path: typePointer,
        get: (root) => root.type,
        set: (root, value) => root.copyWith(type: value as String),
      ),
      uiPointer => ZorphyLens<LocaleStringCustomFieldConfig, Object?>(
        path: uiPointer,
        get: (root) => root.ui,
        set: (root, value) => root.copyWith(ui: value),
      ),
      _ => null,
    };
  }
}

abstract interface class LocaleStringCustomFieldConfigCopyWith {
  LocaleStringCustomFieldConfig call({
    Object? description = _sentinel,
    Object? internal = _sentinel,
    Object? label = _sentinel,
    Object? length = _sentinel,
    bool? list$,
    String? name,
    Object? nullable = _sentinel,
    Object? pattern = _sentinel,
    Object? readonly = _sentinel,
    String? type,
    Object? ui = _sentinel,
  });
}

final class _LocaleStringCustomFieldConfigCopyWith
    implements LocaleStringCustomFieldConfigCopyWith {
  const _LocaleStringCustomFieldConfigCopyWith(this._value);

  final LocaleStringCustomFieldConfig _value;

  @override
  LocaleStringCustomFieldConfig call({
    Object? description = _sentinel,
    Object? internal = _sentinel,
    Object? label = _sentinel,
    Object? length = _sentinel,
    Object? list$,
    Object? name,
    Object? nullable = _sentinel,
    Object? pattern = _sentinel,
    Object? readonly = _sentinel,
    Object? type,
    Object? ui = _sentinel,
  }) {
    _value;
    return LocaleStringCustomFieldConfig.fromTrusted(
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

class LocaleStringCustomFieldConfigMockData {
  LocaleStringCustomFieldConfigMockData._();

  static LocaleStringCustomFieldConfig single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'LocaleStringCustomFieldConfigMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return LocaleStringCustomFieldConfig.fromTrusted(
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
      pattern: 'pattern-${seed}',
      readonly: seed.isEven,
      type: 'type-${seed}',
    );
  }

  static LocaleStringCustomFieldConfig? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<LocaleStringCustomFieldConfig> list({int count = 10}) {
    return List<LocaleStringCustomFieldConfig>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class LocaleStringCustomFieldConfigWireFixtures {
  LocaleStringCustomFieldConfigWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return LocaleStringCustomFieldConfigMockData.single(seed: seed).toWire();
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

/// Typed lenses over [LocaleStringCustomFieldConfig] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `LocaleStringCustomFieldConfig.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class LocaleStringCustomFieldConfigLenses {
  const LocaleStringCustomFieldConfigLenses();

  ZorphyLens<LocaleStringCustomFieldConfig, List<LocalizedString>?>
  get description =>
      const ZorphyLens<LocaleStringCustomFieldConfig, List<LocalizedString>?>(
        path: LocaleStringCustomFieldConfig.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static List<LocalizedString>? _getDescription(
    LocaleStringCustomFieldConfig root,
  ) => root.description;

  static LocaleStringCustomFieldConfig _setDescription(
    LocaleStringCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(description: value);

  ZorphyLens<LocaleStringCustomFieldConfig, bool?> get internal =>
      const ZorphyLens<LocaleStringCustomFieldConfig, bool?>(
        path: LocaleStringCustomFieldConfig.internalPointer,
        get: _getInternal,
        set: _setInternal,
      );

  static bool? _getInternal(LocaleStringCustomFieldConfig root) =>
      root.internal;

  static LocaleStringCustomFieldConfig _setInternal(
    LocaleStringCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(internal: value);

  ZorphyLens<LocaleStringCustomFieldConfig, List<LocalizedString>?> get label =>
      const ZorphyLens<LocaleStringCustomFieldConfig, List<LocalizedString>?>(
        path: LocaleStringCustomFieldConfig.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static List<LocalizedString>? _getLabel(LocaleStringCustomFieldConfig root) =>
      root.label;

  static LocaleStringCustomFieldConfig _setLabel(
    LocaleStringCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(label: value);

  ZorphyLens<LocaleStringCustomFieldConfig, int?> get length =>
      const ZorphyLens<LocaleStringCustomFieldConfig, int?>(
        path: LocaleStringCustomFieldConfig.lengthPointer,
        get: _getLength,
        set: _setLength,
      );

  static int? _getLength(LocaleStringCustomFieldConfig root) => root.length;

  static LocaleStringCustomFieldConfig _setLength(
    LocaleStringCustomFieldConfig root,
    int? value,
  ) => root.copyWith(length: value);

  ZorphyLens<LocaleStringCustomFieldConfig, bool> get list$ =>
      const ZorphyLens<LocaleStringCustomFieldConfig, bool>(
        path: LocaleStringCustomFieldConfig.list$Pointer,
        get: _getList$,
        set: _setList$,
      );

  static bool _getList$(LocaleStringCustomFieldConfig root) => root.list$;

  static LocaleStringCustomFieldConfig _setList$(
    LocaleStringCustomFieldConfig root,
    bool value,
  ) => root.copyWith(list$: value);

  ZorphyLens<LocaleStringCustomFieldConfig, String> get name =>
      const ZorphyLens<LocaleStringCustomFieldConfig, String>(
        path: LocaleStringCustomFieldConfig.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(LocaleStringCustomFieldConfig root) => root.name;

  static LocaleStringCustomFieldConfig _setName(
    LocaleStringCustomFieldConfig root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<LocaleStringCustomFieldConfig, bool?> get nullable =>
      const ZorphyLens<LocaleStringCustomFieldConfig, bool?>(
        path: LocaleStringCustomFieldConfig.nullablePointer,
        get: _getNullable,
        set: _setNullable,
      );

  static bool? _getNullable(LocaleStringCustomFieldConfig root) =>
      root.nullable;

  static LocaleStringCustomFieldConfig _setNullable(
    LocaleStringCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(nullable: value);

  ZorphyLens<LocaleStringCustomFieldConfig, String?> get pattern =>
      const ZorphyLens<LocaleStringCustomFieldConfig, String?>(
        path: LocaleStringCustomFieldConfig.patternPointer,
        get: _getPattern,
        set: _setPattern,
      );

  static String? _getPattern(LocaleStringCustomFieldConfig root) =>
      root.pattern;

  static LocaleStringCustomFieldConfig _setPattern(
    LocaleStringCustomFieldConfig root,
    String? value,
  ) => root.copyWith(pattern: value);

  ZorphyLens<LocaleStringCustomFieldConfig, bool?> get readonly =>
      const ZorphyLens<LocaleStringCustomFieldConfig, bool?>(
        path: LocaleStringCustomFieldConfig.readonlyPointer,
        get: _getReadonly,
        set: _setReadonly,
      );

  static bool? _getReadonly(LocaleStringCustomFieldConfig root) =>
      root.readonly;

  static LocaleStringCustomFieldConfig _setReadonly(
    LocaleStringCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(readonly: value);

  ZorphyLens<LocaleStringCustomFieldConfig, String> get type =>
      const ZorphyLens<LocaleStringCustomFieldConfig, String>(
        path: LocaleStringCustomFieldConfig.typePointer,
        get: _getType,
        set: _setType,
      );

  static String _getType(LocaleStringCustomFieldConfig root) => root.type;

  static LocaleStringCustomFieldConfig _setType(
    LocaleStringCustomFieldConfig root,
    String value,
  ) => root.copyWith(type: value);

  ZorphyLens<LocaleStringCustomFieldConfig, Object?> get ui =>
      const ZorphyLens<LocaleStringCustomFieldConfig, Object?>(
        path: LocaleStringCustomFieldConfig.uiPointer,
        get: _getUi,
        set: _setUi,
      );

  static Object? _getUi(LocaleStringCustomFieldConfig root) => root.ui;

  static LocaleStringCustomFieldConfig _setUi(
    LocaleStringCustomFieldConfig root,
    Object? value,
  ) => root.copyWith(ui: value);
}

/// Typed field descriptors over [LocaleStringCustomFieldConfig] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `LocaleStringCustomFieldConfigFields.all`.
abstract final class LocaleStringCustomFieldConfigFields {
  static const ZorphyField<
    LocaleStringCustomFieldConfig,
    List<LocalizedString>?
  >
  description =
      ZorphyField<LocaleStringCustomFieldConfig, List<LocalizedString>?>(
        name: 'description',
        jsonKey: 'description',
        pointer: LocaleStringCustomFieldConfig.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static const ZorphyField<LocaleStringCustomFieldConfig, bool?> internal =
      ZorphyField<LocaleStringCustomFieldConfig, bool?>(
        name: 'internal',
        jsonKey: 'internal',
        pointer: LocaleStringCustomFieldConfig.internalPointer,
        get: _getInternal,
        set: _setInternal,
      );

  static const ZorphyField<
    LocaleStringCustomFieldConfig,
    List<LocalizedString>?
  >
  label = ZorphyField<LocaleStringCustomFieldConfig, List<LocalizedString>?>(
    name: 'label',
    jsonKey: 'label',
    pointer: LocaleStringCustomFieldConfig.labelPointer,
    get: _getLabel,
    set: _setLabel,
  );

  static const ZorphyField<LocaleStringCustomFieldConfig, int?> length =
      ZorphyField<LocaleStringCustomFieldConfig, int?>(
        name: 'length',
        jsonKey: 'length',
        pointer: LocaleStringCustomFieldConfig.lengthPointer,
        get: _getLength,
        set: _setLength,
      );

  static const ZorphyField<LocaleStringCustomFieldConfig, bool> list$ =
      ZorphyField<LocaleStringCustomFieldConfig, bool>(
        name: 'list\$',
        jsonKey: 'list',
        pointer: LocaleStringCustomFieldConfig.list$Pointer,
        wireName: 'list',
        get: _getList$,
        set: _setList$,
      );

  static const ZorphyField<LocaleStringCustomFieldConfig, String> name =
      ZorphyField<LocaleStringCustomFieldConfig, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: LocaleStringCustomFieldConfig.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<LocaleStringCustomFieldConfig, bool?> nullable =
      ZorphyField<LocaleStringCustomFieldConfig, bool?>(
        name: 'nullable',
        jsonKey: 'nullable',
        pointer: LocaleStringCustomFieldConfig.nullablePointer,
        get: _getNullable,
        set: _setNullable,
      );

  static const ZorphyField<LocaleStringCustomFieldConfig, String?> pattern =
      ZorphyField<LocaleStringCustomFieldConfig, String?>(
        name: 'pattern',
        jsonKey: 'pattern',
        pointer: LocaleStringCustomFieldConfig.patternPointer,
        get: _getPattern,
        set: _setPattern,
      );

  static const ZorphyField<LocaleStringCustomFieldConfig, bool?> readonly =
      ZorphyField<LocaleStringCustomFieldConfig, bool?>(
        name: 'readonly',
        jsonKey: 'readonly',
        pointer: LocaleStringCustomFieldConfig.readonlyPointer,
        get: _getReadonly,
        set: _setReadonly,
      );

  static const ZorphyField<LocaleStringCustomFieldConfig, String> type =
      ZorphyField<LocaleStringCustomFieldConfig, String>(
        name: 'type',
        jsonKey: 'type',
        pointer: LocaleStringCustomFieldConfig.typePointer,
        get: _getType,
        set: _setType,
      );

  static const ZorphyField<LocaleStringCustomFieldConfig, Object?> ui =
      ZorphyField<LocaleStringCustomFieldConfig, Object?>(
        name: 'ui',
        jsonKey: 'ui',
        pointer: LocaleStringCustomFieldConfig.uiPointer,
        get: _getUi,
        set: _setUi,
      );

  static final List<ZorphyField<LocaleStringCustomFieldConfig, Object?>> all =
      List.unmodifiable([
        description.asObject,
        internal.asObject,
        label.asObject,
        length.asObject,
        list$.asObject,
        name.asObject,
        nullable.asObject,
        pattern.asObject,
        readonly.asObject,
        type.asObject,
        ui.asObject,
      ]);

  static List<LocalizedString>? _getDescription(
    LocaleStringCustomFieldConfig root,
  ) => root.description;

  static LocaleStringCustomFieldConfig _setDescription(
    LocaleStringCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(description: value);

  static bool? _getInternal(LocaleStringCustomFieldConfig root) =>
      root.internal;

  static LocaleStringCustomFieldConfig _setInternal(
    LocaleStringCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(internal: value);

  static List<LocalizedString>? _getLabel(LocaleStringCustomFieldConfig root) =>
      root.label;

  static LocaleStringCustomFieldConfig _setLabel(
    LocaleStringCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(label: value);

  static int? _getLength(LocaleStringCustomFieldConfig root) => root.length;

  static LocaleStringCustomFieldConfig _setLength(
    LocaleStringCustomFieldConfig root,
    int? value,
  ) => root.copyWith(length: value);

  static bool _getList$(LocaleStringCustomFieldConfig root) => root.list$;

  static LocaleStringCustomFieldConfig _setList$(
    LocaleStringCustomFieldConfig root,
    bool value,
  ) => root.copyWith(list$: value);

  static String _getName(LocaleStringCustomFieldConfig root) => root.name;

  static LocaleStringCustomFieldConfig _setName(
    LocaleStringCustomFieldConfig root,
    String value,
  ) => root.copyWith(name: value);

  static bool? _getNullable(LocaleStringCustomFieldConfig root) =>
      root.nullable;

  static LocaleStringCustomFieldConfig _setNullable(
    LocaleStringCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(nullable: value);

  static String? _getPattern(LocaleStringCustomFieldConfig root) =>
      root.pattern;

  static LocaleStringCustomFieldConfig _setPattern(
    LocaleStringCustomFieldConfig root,
    String? value,
  ) => root.copyWith(pattern: value);

  static bool? _getReadonly(LocaleStringCustomFieldConfig root) =>
      root.readonly;

  static LocaleStringCustomFieldConfig _setReadonly(
    LocaleStringCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(readonly: value);

  static String _getType(LocaleStringCustomFieldConfig root) => root.type;

  static LocaleStringCustomFieldConfig _setType(
    LocaleStringCustomFieldConfig root,
    String value,
  ) => root.copyWith(type: value);

  static Object? _getUi(LocaleStringCustomFieldConfig root) => root.ui;

  static LocaleStringCustomFieldConfig _setUi(
    LocaleStringCustomFieldConfig root,
    Object? value,
  ) => root.copyWith(ui: value);
}

/// The reflection-free value descriptor for [LocaleStringCustomFieldConfig] (arrrrny/zorphy#1167).
final class _LocaleStringCustomFieldConfigDescriptor
    implements ZorphyValueDescriptor<LocaleStringCustomFieldConfig> {
  const _LocaleStringCustomFieldConfigDescriptor._();

  static final List<
    ZorphyDescriptorField<LocaleStringCustomFieldConfig, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<LocaleStringCustomFieldConfig, Object?>(
      'description',
      (entity) => entity.description,
      (entity, value) =>
          entity.copyWith(description: value as List<LocalizedString>?),
    )),
    (ZorphyDescriptorField<LocaleStringCustomFieldConfig, Object?>(
      'internal',
      (entity) => entity.internal,
      (entity, value) => entity.copyWith(internal: value as bool?),
    )),
    (ZorphyDescriptorField<LocaleStringCustomFieldConfig, Object?>(
      'label',
      (entity) => entity.label,
      (entity, value) =>
          entity.copyWith(label: value as List<LocalizedString>?),
    )),
    (ZorphyDescriptorField<LocaleStringCustomFieldConfig, Object?>(
      'length',
      (entity) => entity.length,
      (entity, value) => entity.copyWith(length: value as int?),
    )),
    (ZorphyDescriptorField<LocaleStringCustomFieldConfig, Object?>(
      'list\$',
      (entity) => entity.list$,
      (entity, value) => entity.copyWith(list$: value as bool),
    )),
    (ZorphyDescriptorField<LocaleStringCustomFieldConfig, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<LocaleStringCustomFieldConfig, Object?>(
      'nullable',
      (entity) => entity.nullable,
      (entity, value) => entity.copyWith(nullable: value as bool?),
    )),
    (ZorphyDescriptorField<LocaleStringCustomFieldConfig, Object?>(
      'pattern',
      (entity) => entity.pattern,
      (entity, value) => entity.copyWith(pattern: value as String?),
    )),
    (ZorphyDescriptorField<LocaleStringCustomFieldConfig, Object?>(
      'readonly',
      (entity) => entity.readonly,
      (entity, value) => entity.copyWith(readonly: value as bool?),
    )),
    (ZorphyDescriptorField<LocaleStringCustomFieldConfig, Object?>(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as String),
    )),
    (ZorphyDescriptorField<LocaleStringCustomFieldConfig, Object?>(
      'ui',
      (entity) => entity.ui,
      (entity, value) => entity.copyWith(ui: value),
    )),
  ];

  static final List<String> _descriptorPointers = [
    LocaleStringCustomFieldConfig.descriptionPointer,
    LocaleStringCustomFieldConfig.internalPointer,
    LocaleStringCustomFieldConfig.labelPointer,
    LocaleStringCustomFieldConfig.lengthPointer,
    LocaleStringCustomFieldConfig.list$Pointer,
    LocaleStringCustomFieldConfig.namePointer,
    LocaleStringCustomFieldConfig.nullablePointer,
    LocaleStringCustomFieldConfig.patternPointer,
    LocaleStringCustomFieldConfig.readonlyPointer,
    LocaleStringCustomFieldConfig.typePointer,
    LocaleStringCustomFieldConfig.uiPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    LocaleStringCustomFieldConfig.descriptionPointer,
    LocaleStringCustomFieldConfig.internalPointer,
    LocaleStringCustomFieldConfig.labelPointer,
    LocaleStringCustomFieldConfig.lengthPointer,
    '/list',
    LocaleStringCustomFieldConfig.namePointer,
    LocaleStringCustomFieldConfig.nullablePointer,
    LocaleStringCustomFieldConfig.patternPointer,
    LocaleStringCustomFieldConfig.readonlyPointer,
    LocaleStringCustomFieldConfig.typePointer,
    LocaleStringCustomFieldConfig.uiPointer,
  ];

  String get typeName {
    return 'LocaleStringCustomFieldConfig';
  }

  List<ZorphyDescriptorField<LocaleStringCustomFieldConfig, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<LocaleStringCustomFieldConfig, Object?>(
        'description',
        (entity) => entity.description,
        (entity, value) =>
            entity.copyWith(description: value as List<LocalizedString>?),
      ),
      ZorphyDescriptorField<LocaleStringCustomFieldConfig, Object?>(
        'internal',
        (entity) => entity.internal,
        (entity, value) => entity.copyWith(internal: value as bool?),
      ),
      ZorphyDescriptorField<LocaleStringCustomFieldConfig, Object?>(
        'label',
        (entity) => entity.label,
        (entity, value) =>
            entity.copyWith(label: value as List<LocalizedString>?),
      ),
      ZorphyDescriptorField<LocaleStringCustomFieldConfig, Object?>(
        'length',
        (entity) => entity.length,
        (entity, value) => entity.copyWith(length: value as int?),
      ),
      ZorphyDescriptorField<LocaleStringCustomFieldConfig, Object?>(
        'list\$',
        (entity) => entity.list$,
        (entity, value) => entity.copyWith(list$: value as bool),
      ),
      ZorphyDescriptorField<LocaleStringCustomFieldConfig, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<LocaleStringCustomFieldConfig, Object?>(
        'nullable',
        (entity) => entity.nullable,
        (entity, value) => entity.copyWith(nullable: value as bool?),
      ),
      ZorphyDescriptorField<LocaleStringCustomFieldConfig, Object?>(
        'pattern',
        (entity) => entity.pattern,
        (entity, value) => entity.copyWith(pattern: value as String?),
      ),
      ZorphyDescriptorField<LocaleStringCustomFieldConfig, Object?>(
        'readonly',
        (entity) => entity.readonly,
        (entity, value) => entity.copyWith(readonly: value as bool?),
      ),
      ZorphyDescriptorField<LocaleStringCustomFieldConfig, Object?>(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as String),
      ),
      ZorphyDescriptorField<LocaleStringCustomFieldConfig, Object?>(
        'ui',
        (entity) => entity.ui,
        (entity, value) => entity.copyWith(ui: value),
      ),
    ];
  }

  Map<String, Object?> toWire(LocaleStringCustomFieldConfig entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<LocaleStringCustomFieldConfig> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return LocaleStringCustomFieldConfig.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<LocaleStringCustomFieldConfig, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<LocaleStringCustomFieldConfig, Object?>?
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
