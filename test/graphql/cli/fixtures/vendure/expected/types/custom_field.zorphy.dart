// dart format width=80
part of 'custom_field.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class CustomField implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  CustomField.fromTrusted({
    List<LocalizedString>? description,
    this.internal,
    List<LocalizedString>? label,
    required this.list$,
    required this.name,
    this.nullable,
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

  final bool list$;

  final String name;

  final bool? nullable;

  final bool? readonly;

  final String type;

  final Object? ui;

  static const CustomFieldLenses lenses = CustomFieldLenses();

  static const ZorphyValueDescriptor<CustomField> descriptor =
      _CustomFieldDescriptor._();

  static const String descriptionPointer = '/description';

  static const String internalPointer = '/internal';

  static const String labelPointer = '/label';

  static const String list$Pointer = '/list';

  static const String namePointer = '/name';

  static const String nullablePointer = '/nullable';

  static const String readonlyPointer = '/readonly';

  static const String typePointer = '/type';

  static const String uiPointer = '/ui';

  CustomFieldCopyWith get copyWith => _CustomFieldCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CustomField &&
        ZorphyCollections.equals(this.description, other.description) &&
        this.internal == other.internal &&
        ZorphyCollections.equals(this.label, other.label) &&
        this.list$ == other.list$ &&
        this.name == other.name &&
        this.nullable == other.nullable &&
        this.readonly == other.readonly &&
        this.type == other.type &&
        this.ui == other.ui;
  }

  @override
  int get hashCode => Object.hashAll([
    ZorphyCollections.hash(description),
    internal,
    ZorphyCollections.hash(label),
    list$,
    name,
    nullable,
    readonly,
    type,
    ui,
  ]);

  @override
  String toString() =>
      'CustomField(description: ${description}, internal: ${internal}, label: ${label}, list\$: ${list$}, name: ${name}, nullable: ${nullable}, readonly: ${readonly}, type: ${type}, ui: ${ui})';

  static ZorphyBoundaryResult<CustomField> fromWire(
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
      return BoundaryErr<CustomField>(
        targetType: 'CustomField',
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
          'name',
          'nullable',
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
      return BoundaryErr<CustomField>(
        targetType: 'CustomField',
        violations: violations,
      );
    }
    return BoundaryOk<CustomField>(
      CustomField.fromTrusted(
        description: _description,
        internal: _internal,
        label: _label,
        list$: _list$!,
        name: _name!,
        nullable: _nullable,
        readonly: _readonly,
        type: _type!,
        ui: _ui,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CustomField',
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
    map['name'] = this.name;
    final _nullable = this.nullable;
    if (_nullable != null) {
      map['nullable'] = _nullable;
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

  static ZorphyBoundaryResult<CustomField> fromJson(Map<String, dynamic> json) {
    return CustomField.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CustomField].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CustomField, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      descriptionPointer => ZorphyLens<CustomField, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) =>
            root.copyWith(description: value as List<LocalizedString>?),
      ),
      internalPointer => ZorphyLens<CustomField, Object?>(
        path: internalPointer,
        get: (root) => root.internal,
        set: (root, value) => root.copyWith(internal: value as bool?),
      ),
      labelPointer => ZorphyLens<CustomField, Object?>(
        path: labelPointer,
        get: (root) => root.label,
        set: (root, value) =>
            root.copyWith(label: value as List<LocalizedString>?),
      ),
      list$Pointer => ZorphyLens<CustomField, Object?>(
        path: list$Pointer,
        get: (root) => root.list$,
        set: (root, value) => root.copyWith(list$: value as bool),
      ),
      namePointer => ZorphyLens<CustomField, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      nullablePointer => ZorphyLens<CustomField, Object?>(
        path: nullablePointer,
        get: (root) => root.nullable,
        set: (root, value) => root.copyWith(nullable: value as bool?),
      ),
      readonlyPointer => ZorphyLens<CustomField, Object?>(
        path: readonlyPointer,
        get: (root) => root.readonly,
        set: (root, value) => root.copyWith(readonly: value as bool?),
      ),
      typePointer => ZorphyLens<CustomField, Object?>(
        path: typePointer,
        get: (root) => root.type,
        set: (root, value) => root.copyWith(type: value as String),
      ),
      uiPointer => ZorphyLens<CustomField, Object?>(
        path: uiPointer,
        get: (root) => root.ui,
        set: (root, value) => root.copyWith(ui: value),
      ),
      _ => null,
    };
  }
}

abstract interface class CustomFieldCopyWith {
  CustomField call({
    Object? description = _sentinel,
    Object? internal = _sentinel,
    Object? label = _sentinel,
    bool? list$,
    String? name,
    Object? nullable = _sentinel,
    Object? readonly = _sentinel,
    String? type,
    Object? ui = _sentinel,
  });
}

final class _CustomFieldCopyWith implements CustomFieldCopyWith {
  const _CustomFieldCopyWith(this._value);

  final CustomField _value;

  @override
  CustomField call({
    Object? description = _sentinel,
    Object? internal = _sentinel,
    Object? label = _sentinel,
    Object? list$,
    Object? name,
    Object? nullable = _sentinel,
    Object? readonly = _sentinel,
    Object? type,
    Object? ui = _sentinel,
  }) {
    _value;
    return CustomField.fromTrusted(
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
      name: name == null ? _value.name : name as String,
      nullable: _zorphyCopyWithIdentical(nullable, _sentinel)
          ? _value.nullable
          : nullable as bool?,
      readonly: _zorphyCopyWithIdentical(readonly, _sentinel)
          ? _value.readonly
          : readonly as bool?,
      type: type == null ? _value.type : type as String,
      ui: _zorphyCopyWithIdentical(ui, _sentinel) ? _value.ui : ui,
    );
  }
}

class CustomFieldMockData {
  CustomFieldMockData._();

  static CustomField single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'CustomFieldMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return CustomField.fromTrusted(
      description: [
        ?LocalizedStringMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      internal: (seed + 701) % 2 == 0,
      label: [
        ?LocalizedStringMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      list$: seed.isEven,
      name: 'name-${seed}',
      nullable: (seed + 817) % 2 == 0,
      readonly: seed.isEven,
      type: 'type-${seed}',
    );
  }

  static CustomField? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CustomField> list({int count = 10}) {
    return List<CustomField>.generate(count, (index) => single(seed: index));
  }
}

class CustomFieldWireFixtures {
  CustomFieldWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CustomFieldMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..['description'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..['internal'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['label'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('list'));
    maps.add(Map<String, Object?>.of(base)..['list'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['nullable'] = 'not-a-bool');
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

/// Typed lenses over [CustomField] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CustomField.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CustomFieldLenses {
  const CustomFieldLenses();

  ZorphyLens<CustomField, List<LocalizedString>?> get description =>
      const ZorphyLens<CustomField, List<LocalizedString>?>(
        path: CustomField.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static List<LocalizedString>? _getDescription(CustomField root) =>
      root.description;

  static CustomField _setDescription(
    CustomField root,
    List<LocalizedString>? value,
  ) => root.copyWith(description: value);

  ZorphyLens<CustomField, bool?> get internal =>
      const ZorphyLens<CustomField, bool?>(
        path: CustomField.internalPointer,
        get: _getInternal,
        set: _setInternal,
      );

  static bool? _getInternal(CustomField root) => root.internal;

  static CustomField _setInternal(CustomField root, bool? value) =>
      root.copyWith(internal: value);

  ZorphyLens<CustomField, List<LocalizedString>?> get label =>
      const ZorphyLens<CustomField, List<LocalizedString>?>(
        path: CustomField.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static List<LocalizedString>? _getLabel(CustomField root) => root.label;

  static CustomField _setLabel(
    CustomField root,
    List<LocalizedString>? value,
  ) => root.copyWith(label: value);

  ZorphyLens<CustomField, bool> get list$ =>
      const ZorphyLens<CustomField, bool>(
        path: CustomField.list$Pointer,
        get: _getList$,
        set: _setList$,
      );

  static bool _getList$(CustomField root) => root.list$;

  static CustomField _setList$(CustomField root, bool value) =>
      root.copyWith(list$: value);

  ZorphyLens<CustomField, String> get name =>
      const ZorphyLens<CustomField, String>(
        path: CustomField.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(CustomField root) => root.name;

  static CustomField _setName(CustomField root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<CustomField, bool?> get nullable =>
      const ZorphyLens<CustomField, bool?>(
        path: CustomField.nullablePointer,
        get: _getNullable,
        set: _setNullable,
      );

  static bool? _getNullable(CustomField root) => root.nullable;

  static CustomField _setNullable(CustomField root, bool? value) =>
      root.copyWith(nullable: value);

  ZorphyLens<CustomField, bool?> get readonly =>
      const ZorphyLens<CustomField, bool?>(
        path: CustomField.readonlyPointer,
        get: _getReadonly,
        set: _setReadonly,
      );

  static bool? _getReadonly(CustomField root) => root.readonly;

  static CustomField _setReadonly(CustomField root, bool? value) =>
      root.copyWith(readonly: value);

  ZorphyLens<CustomField, String> get type =>
      const ZorphyLens<CustomField, String>(
        path: CustomField.typePointer,
        get: _getType,
        set: _setType,
      );

  static String _getType(CustomField root) => root.type;

  static CustomField _setType(CustomField root, String value) =>
      root.copyWith(type: value);

  ZorphyLens<CustomField, Object?> get ui =>
      const ZorphyLens<CustomField, Object?>(
        path: CustomField.uiPointer,
        get: _getUi,
        set: _setUi,
      );

  static Object? _getUi(CustomField root) => root.ui;

  static CustomField _setUi(CustomField root, Object? value) =>
      root.copyWith(ui: value);
}

/// Typed field descriptors over [CustomField] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CustomFieldFields.all`.
abstract final class CustomFieldFields {
  static const ZorphyField<CustomField, List<LocalizedString>?> description =
      ZorphyField<CustomField, List<LocalizedString>?>(
        name: 'description',
        jsonKey: 'description',
        pointer: CustomField.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static const ZorphyField<CustomField, bool?> internal =
      ZorphyField<CustomField, bool?>(
        name: 'internal',
        jsonKey: 'internal',
        pointer: CustomField.internalPointer,
        get: _getInternal,
        set: _setInternal,
      );

  static const ZorphyField<CustomField, List<LocalizedString>?> label =
      ZorphyField<CustomField, List<LocalizedString>?>(
        name: 'label',
        jsonKey: 'label',
        pointer: CustomField.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static const ZorphyField<CustomField, bool> list$ =
      ZorphyField<CustomField, bool>(
        name: 'list\$',
        jsonKey: 'list',
        pointer: CustomField.list$Pointer,
        wireName: 'list',
        get: _getList$,
        set: _setList$,
      );

  static const ZorphyField<CustomField, String> name =
      ZorphyField<CustomField, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: CustomField.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<CustomField, bool?> nullable =
      ZorphyField<CustomField, bool?>(
        name: 'nullable',
        jsonKey: 'nullable',
        pointer: CustomField.nullablePointer,
        get: _getNullable,
        set: _setNullable,
      );

  static const ZorphyField<CustomField, bool?> readonly =
      ZorphyField<CustomField, bool?>(
        name: 'readonly',
        jsonKey: 'readonly',
        pointer: CustomField.readonlyPointer,
        get: _getReadonly,
        set: _setReadonly,
      );

  static const ZorphyField<CustomField, String> type =
      ZorphyField<CustomField, String>(
        name: 'type',
        jsonKey: 'type',
        pointer: CustomField.typePointer,
        get: _getType,
        set: _setType,
      );

  static const ZorphyField<CustomField, Object?> ui =
      ZorphyField<CustomField, Object?>(
        name: 'ui',
        jsonKey: 'ui',
        pointer: CustomField.uiPointer,
        get: _getUi,
        set: _setUi,
      );

  static final List<ZorphyField<CustomField, Object?>> all = List.unmodifiable([
    description.asObject,
    internal.asObject,
    label.asObject,
    list$.asObject,
    name.asObject,
    nullable.asObject,
    readonly.asObject,
    type.asObject,
    ui.asObject,
  ]);

  static List<LocalizedString>? _getDescription(CustomField root) =>
      root.description;

  static CustomField _setDescription(
    CustomField root,
    List<LocalizedString>? value,
  ) => root.copyWith(description: value);

  static bool? _getInternal(CustomField root) => root.internal;

  static CustomField _setInternal(CustomField root, bool? value) =>
      root.copyWith(internal: value);

  static List<LocalizedString>? _getLabel(CustomField root) => root.label;

  static CustomField _setLabel(
    CustomField root,
    List<LocalizedString>? value,
  ) => root.copyWith(label: value);

  static bool _getList$(CustomField root) => root.list$;

  static CustomField _setList$(CustomField root, bool value) =>
      root.copyWith(list$: value);

  static String _getName(CustomField root) => root.name;

  static CustomField _setName(CustomField root, String value) =>
      root.copyWith(name: value);

  static bool? _getNullable(CustomField root) => root.nullable;

  static CustomField _setNullable(CustomField root, bool? value) =>
      root.copyWith(nullable: value);

  static bool? _getReadonly(CustomField root) => root.readonly;

  static CustomField _setReadonly(CustomField root, bool? value) =>
      root.copyWith(readonly: value);

  static String _getType(CustomField root) => root.type;

  static CustomField _setType(CustomField root, String value) =>
      root.copyWith(type: value);

  static Object? _getUi(CustomField root) => root.ui;

  static CustomField _setUi(CustomField root, Object? value) =>
      root.copyWith(ui: value);
}

/// The reflection-free value descriptor for [CustomField] (arrrrny/zorphy#1167).
final class _CustomFieldDescriptor
    implements ZorphyValueDescriptor<CustomField> {
  const _CustomFieldDescriptor._();

  static final List<ZorphyDescriptorField<CustomField, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<CustomField, Object?>(
      'description',
      (entity) => entity.description,
      (entity, value) =>
          entity.copyWith(description: value as List<LocalizedString>?),
    )),
    (ZorphyDescriptorField<CustomField, Object?>(
      'internal',
      (entity) => entity.internal,
      (entity, value) => entity.copyWith(internal: value as bool?),
    )),
    (ZorphyDescriptorField<CustomField, Object?>(
      'label',
      (entity) => entity.label,
      (entity, value) =>
          entity.copyWith(label: value as List<LocalizedString>?),
    )),
    (ZorphyDescriptorField<CustomField, Object?>(
      'list\$',
      (entity) => entity.list$,
      (entity, value) => entity.copyWith(list$: value as bool),
    )),
    (ZorphyDescriptorField<CustomField, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<CustomField, Object?>(
      'nullable',
      (entity) => entity.nullable,
      (entity, value) => entity.copyWith(nullable: value as bool?),
    )),
    (ZorphyDescriptorField<CustomField, Object?>(
      'readonly',
      (entity) => entity.readonly,
      (entity, value) => entity.copyWith(readonly: value as bool?),
    )),
    (ZorphyDescriptorField<CustomField, Object?>(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as String),
    )),
    (ZorphyDescriptorField<CustomField, Object?>(
      'ui',
      (entity) => entity.ui,
      (entity, value) => entity.copyWith(ui: value),
    )),
  ];

  static final List<String> _descriptorPointers = [
    CustomField.descriptionPointer,
    CustomField.internalPointer,
    CustomField.labelPointer,
    CustomField.list$Pointer,
    CustomField.namePointer,
    CustomField.nullablePointer,
    CustomField.readonlyPointer,
    CustomField.typePointer,
    CustomField.uiPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    CustomField.descriptionPointer,
    CustomField.internalPointer,
    CustomField.labelPointer,
    '/list',
    CustomField.namePointer,
    CustomField.nullablePointer,
    CustomField.readonlyPointer,
    CustomField.typePointer,
    CustomField.uiPointer,
  ];

  String get typeName {
    return 'CustomField';
  }

  List<ZorphyDescriptorField<CustomField, Object?>> get fields {
    return [
      ZorphyDescriptorField<CustomField, Object?>(
        'description',
        (entity) => entity.description,
        (entity, value) =>
            entity.copyWith(description: value as List<LocalizedString>?),
      ),
      ZorphyDescriptorField<CustomField, Object?>(
        'internal',
        (entity) => entity.internal,
        (entity, value) => entity.copyWith(internal: value as bool?),
      ),
      ZorphyDescriptorField<CustomField, Object?>(
        'label',
        (entity) => entity.label,
        (entity, value) =>
            entity.copyWith(label: value as List<LocalizedString>?),
      ),
      ZorphyDescriptorField<CustomField, Object?>(
        'list\$',
        (entity) => entity.list$,
        (entity, value) => entity.copyWith(list$: value as bool),
      ),
      ZorphyDescriptorField<CustomField, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<CustomField, Object?>(
        'nullable',
        (entity) => entity.nullable,
        (entity, value) => entity.copyWith(nullable: value as bool?),
      ),
      ZorphyDescriptorField<CustomField, Object?>(
        'readonly',
        (entity) => entity.readonly,
        (entity, value) => entity.copyWith(readonly: value as bool?),
      ),
      ZorphyDescriptorField<CustomField, Object?>(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as String),
      ),
      ZorphyDescriptorField<CustomField, Object?>(
        'ui',
        (entity) => entity.ui,
        (entity, value) => entity.copyWith(ui: value),
      ),
    ];
  }

  Map<String, Object?> toWire(CustomField entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CustomField> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CustomField.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<CustomField, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<CustomField, Object?>? _descriptorByPointer(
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
