// dart format width=80
part of 'relation_custom_field_config.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class RelationCustomFieldConfig
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  RelationCustomFieldConfig.fromTrusted({
    List<LocalizedString>? description,
    required this.entity,
    this.internal,
    List<LocalizedString>? label,
    required this.list$,
    required this.name,
    this.nullable,
    this.readonly,
    required List<String> scalarFields,
    required this.type,
    this.ui,
  }) : description = description == null
           ? null
           : List<LocalizedString>.unmodifiable(description),
       label = label == null ? null : List<LocalizedString>.unmodifiable(label),
       scalarFields = List<String>.unmodifiable(scalarFields);

  final List<LocalizedString>? description;

  final String entity;

  final bool? internal;

  final List<LocalizedString>? label;

  final bool list$;

  final String name;

  final bool? nullable;

  final bool? readonly;

  final List<String> scalarFields;

  final String type;

  final Object? ui;

  static const RelationCustomFieldConfigLenses lenses =
      RelationCustomFieldConfigLenses();

  static const ZorphyValueDescriptor<RelationCustomFieldConfig> descriptor =
      _RelationCustomFieldConfigDescriptor._();

  static const String descriptionPointer = '/description';

  static const String entityPointer = '/entity';

  static const String internalPointer = '/internal';

  static const String labelPointer = '/label';

  static const String list$Pointer = '/list';

  static const String namePointer = '/name';

  static const String nullablePointer = '/nullable';

  static const String readonlyPointer = '/readonly';

  static const String scalarFieldsPointer = '/scalarFields';

  static const String typePointer = '/type';

  static const String uiPointer = '/ui';

  RelationCustomFieldConfigCopyWith get copyWith =>
      _RelationCustomFieldConfigCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RelationCustomFieldConfig &&
        ZorphyCollections.equals(this.description, other.description) &&
        this.entity == other.entity &&
        this.internal == other.internal &&
        ZorphyCollections.equals(this.label, other.label) &&
        this.list$ == other.list$ &&
        this.name == other.name &&
        this.nullable == other.nullable &&
        this.readonly == other.readonly &&
        ZorphyCollections.equals(this.scalarFields, other.scalarFields) &&
        this.type == other.type &&
        this.ui == other.ui;
  }

  @override
  int get hashCode => Object.hashAll([
    ZorphyCollections.hash(description),
    entity,
    internal,
    ZorphyCollections.hash(label),
    list$,
    name,
    nullable,
    readonly,
    ZorphyCollections.hash(scalarFields),
    type,
    ui,
  ]);

  @override
  String toString() =>
      'RelationCustomFieldConfig(description: ${description}, entity: ${entity}, internal: ${internal}, label: ${label}, list\$: ${list$}, name: ${name}, nullable: ${nullable}, readonly: ${readonly}, scalarFields: ${scalarFields}, type: ${type}, ui: ${ui})';

  static ZorphyBoundaryResult<RelationCustomFieldConfig> fromWire(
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
      return BoundaryErr<RelationCustomFieldConfig>(
        targetType: 'RelationCustomFieldConfig',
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
          'entity',
          'internal',
          'label',
          'list',
          'name',
          'nullable',
          'readonly',
          'scalarFields',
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
    final Object? raw_entity = rawMap['entity'];
    final String? _entity = _boundaryAs<String>(
      raw_entity,
      entityPointer,
      violations,
    );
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
    final Object? raw_scalarFields = rawMap['scalarFields'];
    List<String>? _scalarFields;
    final list_scalarFields = _boundaryList(
      raw_scalarFields,
      scalarFieldsPointer,
      violations,
    );
    if (list_scalarFields != null) {
      final decoded_scalarFields = <String>[];
      for (var i = 0; i < list_scalarFields.length; i++) {
        final path_scalarFields = scalarFieldsPointer + '[$i]';
        final element_scalarFields = _boundaryAs<String>(
          list_scalarFields[i],
          path_scalarFields,
          violations,
        );
        if (element_scalarFields != null) {
          decoded_scalarFields.add(element_scalarFields);
        }
      }
      _scalarFields = decoded_scalarFields;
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
      return BoundaryErr<RelationCustomFieldConfig>(
        targetType: 'RelationCustomFieldConfig',
        violations: violations,
      );
    }
    return BoundaryOk<RelationCustomFieldConfig>(
      RelationCustomFieldConfig.fromTrusted(
        description: _description,
        entity: _entity!,
        internal: _internal,
        label: _label,
        list$: _list$!,
        name: _name!,
        nullable: _nullable,
        readonly: _readonly,
        scalarFields: _scalarFields!,
        type: _type!,
        ui: _ui,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding RelationCustomFieldConfig',
      );
    }
    final map = <String, Object?>{};
    final _description = this.description;
    if (_description != null) {
      map['description'] = _description
          .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
          .toList();
    }
    map['entity'] = this.entity;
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
    map['name'] = this.name;
    final _nullable = this.nullable;
    if (_nullable != null) {
      map['nullable'] = _nullable;
    }
    final _readonly = this.readonly;
    if (_readonly != null) {
      map['readonly'] = _readonly;
    }
    map['scalarFields'] = this.scalarFields;
    map['type'] = this.type;
    final _ui = this.ui;
    if (_ui != null) {
      map['ui'] = _ui;
    }
    return map;
  }

  static ZorphyBoundaryResult<RelationCustomFieldConfig> fromJson(
    Map<String, dynamic> json,
  ) {
    return RelationCustomFieldConfig.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RelationCustomFieldConfig].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<RelationCustomFieldConfig, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      descriptionPointer => ZorphyLens<RelationCustomFieldConfig, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) =>
            root.copyWith(description: value as List<LocalizedString>?),
      ),
      entityPointer => ZorphyLens<RelationCustomFieldConfig, Object?>(
        path: entityPointer,
        get: (root) => root.entity,
        set: (root, value) => root.copyWith(entity: value as String),
      ),
      internalPointer => ZorphyLens<RelationCustomFieldConfig, Object?>(
        path: internalPointer,
        get: (root) => root.internal,
        set: (root, value) => root.copyWith(internal: value as bool?),
      ),
      labelPointer => ZorphyLens<RelationCustomFieldConfig, Object?>(
        path: labelPointer,
        get: (root) => root.label,
        set: (root, value) =>
            root.copyWith(label: value as List<LocalizedString>?),
      ),
      list$Pointer => ZorphyLens<RelationCustomFieldConfig, Object?>(
        path: list$Pointer,
        get: (root) => root.list$,
        set: (root, value) => root.copyWith(list$: value as bool),
      ),
      namePointer => ZorphyLens<RelationCustomFieldConfig, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      nullablePointer => ZorphyLens<RelationCustomFieldConfig, Object?>(
        path: nullablePointer,
        get: (root) => root.nullable,
        set: (root, value) => root.copyWith(nullable: value as bool?),
      ),
      readonlyPointer => ZorphyLens<RelationCustomFieldConfig, Object?>(
        path: readonlyPointer,
        get: (root) => root.readonly,
        set: (root, value) => root.copyWith(readonly: value as bool?),
      ),
      scalarFieldsPointer => ZorphyLens<RelationCustomFieldConfig, Object?>(
        path: scalarFieldsPointer,
        get: (root) => root.scalarFields,
        set: (root, value) =>
            root.copyWith(scalarFields: value as List<String>),
      ),
      typePointer => ZorphyLens<RelationCustomFieldConfig, Object?>(
        path: typePointer,
        get: (root) => root.type,
        set: (root, value) => root.copyWith(type: value as String),
      ),
      uiPointer => ZorphyLens<RelationCustomFieldConfig, Object?>(
        path: uiPointer,
        get: (root) => root.ui,
        set: (root, value) => root.copyWith(ui: value),
      ),
      _ => null,
    };
  }
}

abstract interface class RelationCustomFieldConfigCopyWith {
  RelationCustomFieldConfig call({
    Object? description = _sentinel,
    String? entity,
    Object? internal = _sentinel,
    Object? label = _sentinel,
    bool? list$,
    String? name,
    Object? nullable = _sentinel,
    Object? readonly = _sentinel,
    List<String>? scalarFields,
    String? type,
    Object? ui = _sentinel,
  });
}

final class _RelationCustomFieldConfigCopyWith
    implements RelationCustomFieldConfigCopyWith {
  const _RelationCustomFieldConfigCopyWith(this._value);

  final RelationCustomFieldConfig _value;

  @override
  RelationCustomFieldConfig call({
    Object? description = _sentinel,
    Object? entity,
    Object? internal = _sentinel,
    Object? label = _sentinel,
    Object? list$,
    Object? name,
    Object? nullable = _sentinel,
    Object? readonly = _sentinel,
    Object? scalarFields,
    Object? type,
    Object? ui = _sentinel,
  }) {
    _value;
    return RelationCustomFieldConfig.fromTrusted(
      description: _zorphyCopyWithIdentical(description, _sentinel)
          ? _value.description
          : description as List<LocalizedString>?,
      entity: entity == null ? _value.entity : entity as String,
      internal: _zorphyCopyWithIdentical(internal, _sentinel)
          ? _value.internal
          : internal as bool?,
      label: _zorphyCopyWithIdentical(label, _sentinel)
          ? _value.label
          : label as List<LocalizedString>?,
      list$: list$ == null ? _value.list$ : list$ as bool,
      name: name == null ? _value.name : name as String,
      nullable: _zorphyCopyWithIdentical(nullable, _sentinel)
          ? _value.nullable
          : nullable as bool?,
      readonly: _zorphyCopyWithIdentical(readonly, _sentinel)
          ? _value.readonly
          : readonly as bool?,
      scalarFields: scalarFields == null
          ? _value.scalarFields
          : scalarFields as List<String>,
      type: type == null ? _value.type : type as String,
      ui: _zorphyCopyWithIdentical(ui, _sentinel) ? _value.ui : ui,
    );
  }
}

class RelationCustomFieldConfigMockData {
  RelationCustomFieldConfigMockData._();

  static RelationCustomFieldConfig single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'RelationCustomFieldConfigMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return RelationCustomFieldConfig.fromTrusted(
      description: [
        ?LocalizedStringMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      entity: 'entity-${seed}',
      internal: (seed + 701) % 2 == 0,
      label: [
        ?LocalizedStringMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      list$: seed.isEven,
      name: 'name-${seed}',
      nullable: (seed + 817) % 2 == 0,
      readonly: seed.isEven,
      scalarFields: ['scalarfields-${seed}'],
      type: 'type-${seed}',
    );
  }

  static RelationCustomFieldConfig? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RelationCustomFieldConfig> list({int count = 10}) {
    return List<RelationCustomFieldConfig>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class RelationCustomFieldConfigWireFixtures {
  RelationCustomFieldConfigWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return RelationCustomFieldConfigMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..['description'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('entity'));
    maps.add(Map<String, Object?>.of(base)..['entity'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['internal'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['label'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('list'));
    maps.add(Map<String, Object?>.of(base)..['list'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['nullable'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['readonly'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..remove('scalarFields'));
    maps.add(Map<String, Object?>.of(base)..['scalarFields'] = 'not-a-list');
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

/// Typed lenses over [RelationCustomFieldConfig] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `RelationCustomFieldConfig.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RelationCustomFieldConfigLenses {
  const RelationCustomFieldConfigLenses();

  ZorphyLens<RelationCustomFieldConfig, List<LocalizedString>?>
  get description =>
      const ZorphyLens<RelationCustomFieldConfig, List<LocalizedString>?>(
        path: RelationCustomFieldConfig.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static List<LocalizedString>? _getDescription(
    RelationCustomFieldConfig root,
  ) => root.description;

  static RelationCustomFieldConfig _setDescription(
    RelationCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(description: value);

  ZorphyLens<RelationCustomFieldConfig, String> get entity =>
      const ZorphyLens<RelationCustomFieldConfig, String>(
        path: RelationCustomFieldConfig.entityPointer,
        get: _getEntity,
        set: _setEntity,
      );

  static String _getEntity(RelationCustomFieldConfig root) => root.entity;

  static RelationCustomFieldConfig _setEntity(
    RelationCustomFieldConfig root,
    String value,
  ) => root.copyWith(entity: value);

  ZorphyLens<RelationCustomFieldConfig, bool?> get internal =>
      const ZorphyLens<RelationCustomFieldConfig, bool?>(
        path: RelationCustomFieldConfig.internalPointer,
        get: _getInternal,
        set: _setInternal,
      );

  static bool? _getInternal(RelationCustomFieldConfig root) => root.internal;

  static RelationCustomFieldConfig _setInternal(
    RelationCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(internal: value);

  ZorphyLens<RelationCustomFieldConfig, List<LocalizedString>?> get label =>
      const ZorphyLens<RelationCustomFieldConfig, List<LocalizedString>?>(
        path: RelationCustomFieldConfig.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static List<LocalizedString>? _getLabel(RelationCustomFieldConfig root) =>
      root.label;

  static RelationCustomFieldConfig _setLabel(
    RelationCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(label: value);

  ZorphyLens<RelationCustomFieldConfig, bool> get list$ =>
      const ZorphyLens<RelationCustomFieldConfig, bool>(
        path: RelationCustomFieldConfig.list$Pointer,
        get: _getList$,
        set: _setList$,
      );

  static bool _getList$(RelationCustomFieldConfig root) => root.list$;

  static RelationCustomFieldConfig _setList$(
    RelationCustomFieldConfig root,
    bool value,
  ) => root.copyWith(list$: value);

  ZorphyLens<RelationCustomFieldConfig, String> get name =>
      const ZorphyLens<RelationCustomFieldConfig, String>(
        path: RelationCustomFieldConfig.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(RelationCustomFieldConfig root) => root.name;

  static RelationCustomFieldConfig _setName(
    RelationCustomFieldConfig root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<RelationCustomFieldConfig, bool?> get nullable =>
      const ZorphyLens<RelationCustomFieldConfig, bool?>(
        path: RelationCustomFieldConfig.nullablePointer,
        get: _getNullable,
        set: _setNullable,
      );

  static bool? _getNullable(RelationCustomFieldConfig root) => root.nullable;

  static RelationCustomFieldConfig _setNullable(
    RelationCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(nullable: value);

  ZorphyLens<RelationCustomFieldConfig, bool?> get readonly =>
      const ZorphyLens<RelationCustomFieldConfig, bool?>(
        path: RelationCustomFieldConfig.readonlyPointer,
        get: _getReadonly,
        set: _setReadonly,
      );

  static bool? _getReadonly(RelationCustomFieldConfig root) => root.readonly;

  static RelationCustomFieldConfig _setReadonly(
    RelationCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(readonly: value);

  ZorphyLens<RelationCustomFieldConfig, List<String>> get scalarFields =>
      const ZorphyLens<RelationCustomFieldConfig, List<String>>(
        path: RelationCustomFieldConfig.scalarFieldsPointer,
        get: _getScalarFields,
        set: _setScalarFields,
      );

  static List<String> _getScalarFields(RelationCustomFieldConfig root) =>
      root.scalarFields;

  static RelationCustomFieldConfig _setScalarFields(
    RelationCustomFieldConfig root,
    List<String> value,
  ) => root.copyWith(scalarFields: value);

  ZorphyLens<RelationCustomFieldConfig, String> get type =>
      const ZorphyLens<RelationCustomFieldConfig, String>(
        path: RelationCustomFieldConfig.typePointer,
        get: _getType,
        set: _setType,
      );

  static String _getType(RelationCustomFieldConfig root) => root.type;

  static RelationCustomFieldConfig _setType(
    RelationCustomFieldConfig root,
    String value,
  ) => root.copyWith(type: value);

  ZorphyLens<RelationCustomFieldConfig, Object?> get ui =>
      const ZorphyLens<RelationCustomFieldConfig, Object?>(
        path: RelationCustomFieldConfig.uiPointer,
        get: _getUi,
        set: _setUi,
      );

  static Object? _getUi(RelationCustomFieldConfig root) => root.ui;

  static RelationCustomFieldConfig _setUi(
    RelationCustomFieldConfig root,
    Object? value,
  ) => root.copyWith(ui: value);
}

/// Typed field descriptors over [RelationCustomFieldConfig] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RelationCustomFieldConfigFields.all`.
abstract final class RelationCustomFieldConfigFields {
  static const ZorphyField<RelationCustomFieldConfig, List<LocalizedString>?>
  description = ZorphyField<RelationCustomFieldConfig, List<LocalizedString>?>(
    name: 'description',
    jsonKey: 'description',
    pointer: RelationCustomFieldConfig.descriptionPointer,
    get: _getDescription,
    set: _setDescription,
  );

  static const ZorphyField<RelationCustomFieldConfig, String> entity =
      ZorphyField<RelationCustomFieldConfig, String>(
        name: 'entity',
        jsonKey: 'entity',
        pointer: RelationCustomFieldConfig.entityPointer,
        get: _getEntity,
        set: _setEntity,
      );

  static const ZorphyField<RelationCustomFieldConfig, bool?> internal =
      ZorphyField<RelationCustomFieldConfig, bool?>(
        name: 'internal',
        jsonKey: 'internal',
        pointer: RelationCustomFieldConfig.internalPointer,
        get: _getInternal,
        set: _setInternal,
      );

  static const ZorphyField<RelationCustomFieldConfig, List<LocalizedString>?>
  label = ZorphyField<RelationCustomFieldConfig, List<LocalizedString>?>(
    name: 'label',
    jsonKey: 'label',
    pointer: RelationCustomFieldConfig.labelPointer,
    get: _getLabel,
    set: _setLabel,
  );

  static const ZorphyField<RelationCustomFieldConfig, bool> list$ =
      ZorphyField<RelationCustomFieldConfig, bool>(
        name: 'list\$',
        jsonKey: 'list',
        pointer: RelationCustomFieldConfig.list$Pointer,
        wireName: 'list',
        get: _getList$,
        set: _setList$,
      );

  static const ZorphyField<RelationCustomFieldConfig, String> name =
      ZorphyField<RelationCustomFieldConfig, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: RelationCustomFieldConfig.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<RelationCustomFieldConfig, bool?> nullable =
      ZorphyField<RelationCustomFieldConfig, bool?>(
        name: 'nullable',
        jsonKey: 'nullable',
        pointer: RelationCustomFieldConfig.nullablePointer,
        get: _getNullable,
        set: _setNullable,
      );

  static const ZorphyField<RelationCustomFieldConfig, bool?> readonly =
      ZorphyField<RelationCustomFieldConfig, bool?>(
        name: 'readonly',
        jsonKey: 'readonly',
        pointer: RelationCustomFieldConfig.readonlyPointer,
        get: _getReadonly,
        set: _setReadonly,
      );

  static const ZorphyField<RelationCustomFieldConfig, List<String>>
  scalarFields = ZorphyField<RelationCustomFieldConfig, List<String>>(
    name: 'scalarFields',
    jsonKey: 'scalarFields',
    pointer: RelationCustomFieldConfig.scalarFieldsPointer,
    get: _getScalarFields,
    set: _setScalarFields,
  );

  static const ZorphyField<RelationCustomFieldConfig, String> type =
      ZorphyField<RelationCustomFieldConfig, String>(
        name: 'type',
        jsonKey: 'type',
        pointer: RelationCustomFieldConfig.typePointer,
        get: _getType,
        set: _setType,
      );

  static const ZorphyField<RelationCustomFieldConfig, Object?> ui =
      ZorphyField<RelationCustomFieldConfig, Object?>(
        name: 'ui',
        jsonKey: 'ui',
        pointer: RelationCustomFieldConfig.uiPointer,
        get: _getUi,
        set: _setUi,
      );

  static final List<ZorphyField<RelationCustomFieldConfig, Object?>> all =
      List.unmodifiable([
        description.asObject,
        entity.asObject,
        internal.asObject,
        label.asObject,
        list$.asObject,
        name.asObject,
        nullable.asObject,
        readonly.asObject,
        scalarFields.asObject,
        type.asObject,
        ui.asObject,
      ]);

  static List<LocalizedString>? _getDescription(
    RelationCustomFieldConfig root,
  ) => root.description;

  static RelationCustomFieldConfig _setDescription(
    RelationCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(description: value);

  static String _getEntity(RelationCustomFieldConfig root) => root.entity;

  static RelationCustomFieldConfig _setEntity(
    RelationCustomFieldConfig root,
    String value,
  ) => root.copyWith(entity: value);

  static bool? _getInternal(RelationCustomFieldConfig root) => root.internal;

  static RelationCustomFieldConfig _setInternal(
    RelationCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(internal: value);

  static List<LocalizedString>? _getLabel(RelationCustomFieldConfig root) =>
      root.label;

  static RelationCustomFieldConfig _setLabel(
    RelationCustomFieldConfig root,
    List<LocalizedString>? value,
  ) => root.copyWith(label: value);

  static bool _getList$(RelationCustomFieldConfig root) => root.list$;

  static RelationCustomFieldConfig _setList$(
    RelationCustomFieldConfig root,
    bool value,
  ) => root.copyWith(list$: value);

  static String _getName(RelationCustomFieldConfig root) => root.name;

  static RelationCustomFieldConfig _setName(
    RelationCustomFieldConfig root,
    String value,
  ) => root.copyWith(name: value);

  static bool? _getNullable(RelationCustomFieldConfig root) => root.nullable;

  static RelationCustomFieldConfig _setNullable(
    RelationCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(nullable: value);

  static bool? _getReadonly(RelationCustomFieldConfig root) => root.readonly;

  static RelationCustomFieldConfig _setReadonly(
    RelationCustomFieldConfig root,
    bool? value,
  ) => root.copyWith(readonly: value);

  static List<String> _getScalarFields(RelationCustomFieldConfig root) =>
      root.scalarFields;

  static RelationCustomFieldConfig _setScalarFields(
    RelationCustomFieldConfig root,
    List<String> value,
  ) => root.copyWith(scalarFields: value);

  static String _getType(RelationCustomFieldConfig root) => root.type;

  static RelationCustomFieldConfig _setType(
    RelationCustomFieldConfig root,
    String value,
  ) => root.copyWith(type: value);

  static Object? _getUi(RelationCustomFieldConfig root) => root.ui;

  static RelationCustomFieldConfig _setUi(
    RelationCustomFieldConfig root,
    Object? value,
  ) => root.copyWith(ui: value);
}

/// The reflection-free value descriptor for [RelationCustomFieldConfig] (arrrrny/zorphy#1167).
final class _RelationCustomFieldConfigDescriptor
    implements ZorphyValueDescriptor<RelationCustomFieldConfig> {
  const _RelationCustomFieldConfigDescriptor._();

  static final List<ZorphyDescriptorField<RelationCustomFieldConfig, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<RelationCustomFieldConfig, Object?>(
      'description',
      (entity) => entity.description,
      (entity, value) =>
          entity.copyWith(description: value as List<LocalizedString>?),
    )),
    (ZorphyDescriptorField<RelationCustomFieldConfig, Object?>(
      'entity',
      (entity) => entity.entity,
      (entity, value) => entity.copyWith(entity: value as String),
    )),
    (ZorphyDescriptorField<RelationCustomFieldConfig, Object?>(
      'internal',
      (entity) => entity.internal,
      (entity, value) => entity.copyWith(internal: value as bool?),
    )),
    (ZorphyDescriptorField<RelationCustomFieldConfig, Object?>(
      'label',
      (entity) => entity.label,
      (entity, value) =>
          entity.copyWith(label: value as List<LocalizedString>?),
    )),
    (ZorphyDescriptorField<RelationCustomFieldConfig, Object?>(
      'list\$',
      (entity) => entity.list$,
      (entity, value) => entity.copyWith(list$: value as bool),
    )),
    (ZorphyDescriptorField<RelationCustomFieldConfig, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<RelationCustomFieldConfig, Object?>(
      'nullable',
      (entity) => entity.nullable,
      (entity, value) => entity.copyWith(nullable: value as bool?),
    )),
    (ZorphyDescriptorField<RelationCustomFieldConfig, Object?>(
      'readonly',
      (entity) => entity.readonly,
      (entity, value) => entity.copyWith(readonly: value as bool?),
    )),
    (ZorphyDescriptorField<RelationCustomFieldConfig, Object?>(
      'scalarFields',
      (entity) => entity.scalarFields,
      (entity, value) => entity.copyWith(scalarFields: value as List<String>),
    )),
    (ZorphyDescriptorField<RelationCustomFieldConfig, Object?>(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as String),
    )),
    (ZorphyDescriptorField<RelationCustomFieldConfig, Object?>(
      'ui',
      (entity) => entity.ui,
      (entity, value) => entity.copyWith(ui: value),
    )),
  ];

  static final List<String> _descriptorPointers = [
    RelationCustomFieldConfig.descriptionPointer,
    RelationCustomFieldConfig.entityPointer,
    RelationCustomFieldConfig.internalPointer,
    RelationCustomFieldConfig.labelPointer,
    RelationCustomFieldConfig.list$Pointer,
    RelationCustomFieldConfig.namePointer,
    RelationCustomFieldConfig.nullablePointer,
    RelationCustomFieldConfig.readonlyPointer,
    RelationCustomFieldConfig.scalarFieldsPointer,
    RelationCustomFieldConfig.typePointer,
    RelationCustomFieldConfig.uiPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    RelationCustomFieldConfig.descriptionPointer,
    RelationCustomFieldConfig.entityPointer,
    RelationCustomFieldConfig.internalPointer,
    RelationCustomFieldConfig.labelPointer,
    '/list',
    RelationCustomFieldConfig.namePointer,
    RelationCustomFieldConfig.nullablePointer,
    RelationCustomFieldConfig.readonlyPointer,
    RelationCustomFieldConfig.scalarFieldsPointer,
    RelationCustomFieldConfig.typePointer,
    RelationCustomFieldConfig.uiPointer,
  ];

  String get typeName {
    return 'RelationCustomFieldConfig';
  }

  List<ZorphyDescriptorField<RelationCustomFieldConfig, Object?>> get fields {
    return [
      ZorphyDescriptorField<RelationCustomFieldConfig, Object?>(
        'description',
        (entity) => entity.description,
        (entity, value) =>
            entity.copyWith(description: value as List<LocalizedString>?),
      ),
      ZorphyDescriptorField<RelationCustomFieldConfig, Object?>(
        'entity',
        (entity) => entity.entity,
        (entity, value) => entity.copyWith(entity: value as String),
      ),
      ZorphyDescriptorField<RelationCustomFieldConfig, Object?>(
        'internal',
        (entity) => entity.internal,
        (entity, value) => entity.copyWith(internal: value as bool?),
      ),
      ZorphyDescriptorField<RelationCustomFieldConfig, Object?>(
        'label',
        (entity) => entity.label,
        (entity, value) =>
            entity.copyWith(label: value as List<LocalizedString>?),
      ),
      ZorphyDescriptorField<RelationCustomFieldConfig, Object?>(
        'list\$',
        (entity) => entity.list$,
        (entity, value) => entity.copyWith(list$: value as bool),
      ),
      ZorphyDescriptorField<RelationCustomFieldConfig, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<RelationCustomFieldConfig, Object?>(
        'nullable',
        (entity) => entity.nullable,
        (entity, value) => entity.copyWith(nullable: value as bool?),
      ),
      ZorphyDescriptorField<RelationCustomFieldConfig, Object?>(
        'readonly',
        (entity) => entity.readonly,
        (entity, value) => entity.copyWith(readonly: value as bool?),
      ),
      ZorphyDescriptorField<RelationCustomFieldConfig, Object?>(
        'scalarFields',
        (entity) => entity.scalarFields,
        (entity, value) => entity.copyWith(scalarFields: value as List<String>),
      ),
      ZorphyDescriptorField<RelationCustomFieldConfig, Object?>(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as String),
      ),
      ZorphyDescriptorField<RelationCustomFieldConfig, Object?>(
        'ui',
        (entity) => entity.ui,
        (entity, value) => entity.copyWith(ui: value),
      ),
    ];
  }

  Map<String, Object?> toWire(RelationCustomFieldConfig entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<RelationCustomFieldConfig> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return RelationCustomFieldConfig.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<RelationCustomFieldConfig, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<RelationCustomFieldConfig, Object?>?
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
