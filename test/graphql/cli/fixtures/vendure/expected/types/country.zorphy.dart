// dart format width=80
part of 'country.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class Country
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  Country.fromTrusted({
    required this.code,
    required this.createdAt,
    this.customFields,
    required this.enabled,
    required this.id,
    required this.languageCode,
    required this.name,
    this.parent,
    this.parentId,
    required List<RegionTranslation> translations,
    required this.type,
    required this.updatedAt,
  }) : translations = List<RegionTranslation>.unmodifiable(translations);

  final String code;

  final DateTime createdAt;

  final Object? customFields;

  final bool enabled;

  final String id;

  final LanguageCode languageCode;

  final String name;

  final Region? parent;

  final String? parentId;

  final List<RegionTranslation> translations;

  final String type;

  final DateTime updatedAt;

  static const CountryLenses lenses = CountryLenses();

  static const ZorphySingleKeyDescriptor<Country> descriptor =
      _CountryDescriptor._();

  static const String codePointer = '/code';

  static const String createdAtPointer = '/createdAt';

  static const String customFieldsPointer = '/customFields';

  static const String enabledPointer = '/enabled';

  static const String idPointer = '/id';

  static const String languageCodePointer = '/languageCode';

  static const String namePointer = '/name';

  static const String parentPointer = '/parent';

  static const String parentIdPointer = '/parentId';

  static const String translationsPointer = '/translations';

  static const String typePointer = '/type';

  static const String updatedAtPointer = '/updatedAt';

  CountryCopyWith get copyWith => _CountryCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Country &&
        this.code == other.code &&
        this.createdAt == other.createdAt &&
        this.customFields == other.customFields &&
        this.enabled == other.enabled &&
        this.id == other.id &&
        this.languageCode == other.languageCode &&
        this.name == other.name &&
        this.parent == other.parent &&
        this.parentId == other.parentId &&
        ZorphyCollections.equals(this.translations, other.translations) &&
        this.type == other.type &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([
    code,
    createdAt,
    customFields,
    enabled,
    id,
    languageCode,
    name,
    parent,
    parentId,
    ZorphyCollections.hash(translations),
    type,
    updatedAt,
  ]);

  @override
  String toString() =>
      'Country(code: ${code}, createdAt: ${createdAt}, customFields: ${customFields}, enabled: ${enabled}, id: ${id}, languageCode: ${languageCode}, name: ${name}, parent: ${parent}, parentId: ${parentId}, translations: ${translations}, type: ${type}, updatedAt: ${updatedAt})';

  String get principalKey => id;

  static ZorphyBoundaryResult<Country> fromWire(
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
      return BoundaryErr<Country>(
        targetType: 'Country',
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
          'code',
          'createdAt',
          'customFields',
          'enabled',
          'id',
          'languageCode',
          'name',
          'parent',
          'parentId',
          'translations',
          'type',
          'updatedAt',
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
    final Object? raw_code = rawMap['code'];
    final String? _code = _boundaryAs<String>(
      raw_code,
      codePointer,
      violations,
    );
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_customFields = rawMap['customFields'];
    Object? _customFields;
    if (raw_customFields != null) {
      _customFields = _boundaryAs<Object>(
        raw_customFields,
        customFieldsPointer,
        violations,
      );
    }
    final Object? raw_enabled = rawMap['enabled'];
    final bool? _enabled = _boundaryAs<bool>(
      raw_enabled,
      enabledPointer,
      violations,
    );
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_languageCode = rawMap['languageCode'];
    final LanguageCode? _languageCode = _boundaryEnumFromWire<LanguageCode>(
      LanguageCode.values,
      raw_languageCode,
      (v) => LanguageCode.fromWire(v),
      languageCodePointer,
      violations,
      mode: mode,
    );
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_parent = rawMap['parent'];
    Region? _parent;
    if (raw_parent != null) {
      final map_parent = _boundaryObject(raw_parent, parentPointer, violations);
      if (map_parent != null) {
        Region.fromWire(
          map_parent,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _parent = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, parentPointer),
          ),
        );
      }
    }
    final Object? raw_parentId = rawMap['parentId'];
    String? _parentId;
    if (raw_parentId != null) {
      _parentId = _boundaryAs<String>(
        raw_parentId,
        parentIdPointer,
        violations,
      );
    }
    final Object? raw_translations = rawMap['translations'];
    List<RegionTranslation>? _translations;
    final list_translations = _boundaryList(
      raw_translations,
      translationsPointer,
      violations,
    );
    if (list_translations != null) {
      final decoded_translations = <RegionTranslation>[];
      for (var i = 0; i < list_translations.length; i++) {
        final path_translations = translationsPointer + '[$i]';
        final element_translations = _boundaryObject(
          list_translations[i],
          path_translations,
          violations,
        );
        if (element_translations != null) {
          RegionTranslation.fromWire(
            element_translations,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_translations.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_translations),
            ),
          );
        }
      }
      _translations = decoded_translations;
    }
    final Object? raw_type = rawMap['type'];
    final String? _type = _boundaryAs<String>(
      raw_type,
      typePointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<Country>(
        targetType: 'Country',
        violations: violations,
      );
    }
    return BoundaryOk<Country>(
      Country.fromTrusted(
        code: _code!,
        createdAt: _createdAt!,
        customFields: _customFields,
        enabled: _enabled!,
        id: _id!,
        languageCode: _languageCode!,
        name: _name!,
        parent: _parent,
        parentId: _parentId,
        translations: _translations!,
        type: _type!,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding Country',
      );
    }
    final map = <String, Object?>{};
    map['code'] = this.code;
    map['createdAt'] = this.createdAt.toIso8601String();
    final _customFields = this.customFields;
    if (_customFields != null) {
      map['customFields'] = _customFields;
    }
    map['enabled'] = this.enabled;
    map['id'] = this.id;
    map['languageCode'] = this.languageCode.toWire();
    map['name'] = this.name;
    final _parent = this.parent;
    if (_parent != null) {
      map['parent'] = _parent.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _parentId = this.parentId;
    if (_parentId != null) {
      map['parentId'] = _parentId;
    }
    map['translations'] = this.translations
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['type'] = this.type;
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<Country> fromJson(Map<String, dynamic> json) {
    return Country.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [Country].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<Country, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      codePointer => ZorphyLens<Country, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as String),
      ),
      createdAtPointer => ZorphyLens<Country, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      customFieldsPointer => ZorphyLens<Country, Object?>(
        path: customFieldsPointer,
        get: (root) => root.customFields,
        set: (root, value) => root.copyWith(customFields: value),
      ),
      enabledPointer => ZorphyLens<Country, Object?>(
        path: enabledPointer,
        get: (root) => root.enabled,
        set: (root, value) => root.copyWith(enabled: value as bool),
      ),
      idPointer => ZorphyLens<Country, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      languageCodePointer => ZorphyLens<Country, Object?>(
        path: languageCodePointer,
        get: (root) => root.languageCode,
        set: (root, value) =>
            root.copyWith(languageCode: value as LanguageCode),
      ),
      namePointer => ZorphyLens<Country, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      parentPointer => ZorphyLens<Country, Object?>(
        path: parentPointer,
        get: (root) => root.parent,
        set: (root, value) => root.copyWith(parent: value as Region?),
      ),
      parentIdPointer => ZorphyLens<Country, Object?>(
        path: parentIdPointer,
        get: (root) => root.parentId,
        set: (root, value) => root.copyWith(parentId: value as String?),
      ),
      translationsPointer => ZorphyLens<Country, Object?>(
        path: translationsPointer,
        get: (root) => root.translations,
        set: (root, value) =>
            root.copyWith(translations: value as List<RegionTranslation>),
      ),
      typePointer => ZorphyLens<Country, Object?>(
        path: typePointer,
        get: (root) => root.type,
        set: (root, value) => root.copyWith(type: value as String),
      ),
      updatedAtPointer => ZorphyLens<Country, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class CountryCopyWith {
  Country call({
    String? code,
    DateTime? createdAt,
    Object? customFields = _sentinel,
    bool? enabled,
    String? id,
    LanguageCode? languageCode,
    String? name,
    Object? parent = _sentinel,
    Object? parentId = _sentinel,
    List<RegionTranslation>? translations,
    String? type,
    DateTime? updatedAt,
  });
}

final class _CountryCopyWith implements CountryCopyWith {
  const _CountryCopyWith(this._value);

  final Country _value;

  @override
  Country call({
    Object? code,
    Object? createdAt,
    Object? customFields = _sentinel,
    Object? enabled,
    Object? id,
    Object? languageCode,
    Object? name,
    Object? parent = _sentinel,
    Object? parentId = _sentinel,
    Object? translations,
    Object? type,
    Object? updatedAt,
  }) {
    _value;
    return Country.fromTrusted(
      code: code == null ? _value.code : code as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      customFields: _zorphyCopyWithIdentical(customFields, _sentinel)
          ? _value.customFields
          : customFields,
      enabled: enabled == null ? _value.enabled : enabled as bool,
      id: id == null ? _value.id : id as String,
      languageCode: languageCode == null
          ? _value.languageCode
          : languageCode as LanguageCode,
      name: name == null ? _value.name : name as String,
      parent: _zorphyCopyWithIdentical(parent, _sentinel)
          ? _value.parent
          : parent as Region?,
      parentId: _zorphyCopyWithIdentical(parentId, _sentinel)
          ? _value.parentId
          : parentId as String?,
      translations: translations == null
          ? _value.translations
          : translations as List<RegionTranslation>,
      type: type == null ? _value.type : type as String,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

final class CountryPatch implements ZorphyPatch<Country> {
  CountryPatch({
    PatchValue<String> code = const PatchValue.unchanged(),
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<Object?> customFields = const PatchValue.unchanged(),
    PatchValue<bool> enabled = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<LanguageCode> languageCode = const PatchValue.unchanged(),
    PatchValue<String> name = const PatchValue.unchanged(),
    PatchValue<Region?> parent = const PatchValue.unchanged(),
    PatchValue<String?> parentId = const PatchValue.unchanged(),
    PatchValue<List<RegionTranslation>> translations =
        const PatchValue.unchanged(),
    PatchValue<String> type = const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
  }) : code = code,
       createdAt = createdAt,
       customFields = customFields,
       enabled = enabled,
       id = id,
       languageCode = languageCode,
       name = name,
       parent = parent,
       parentId = parentId,
       translations = translations,
       type = type,
       updatedAt = updatedAt;

  final PatchValue<String> code;

  final PatchValue<DateTime> createdAt;

  final PatchValue<Object?> customFields;

  final PatchValue<bool> enabled;

  final PatchValue<String> id;

  final PatchValue<LanguageCode> languageCode;

  final PatchValue<String> name;

  final PatchValue<Region?> parent;

  final PatchValue<String?> parentId;

  final PatchValue<List<RegionTranslation>> translations;

  final PatchValue<String> type;

  final PatchValue<DateTime> updatedAt;

  CountryPatch withCode(String value) {
    return CountryPatch(
      code: PatchValue.set(value),
      createdAt: this.createdAt,
      customFields: this.customFields,
      enabled: this.enabled,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      parent: this.parent,
      parentId: this.parentId,
      translations: this.translations,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  CountryPatch withCreatedAt(DateTime value) {
    return CountryPatch(
      code: this.code,
      createdAt: PatchValue.set(value),
      customFields: this.customFields,
      enabled: this.enabled,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      parent: this.parent,
      parentId: this.parentId,
      translations: this.translations,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  CountryPatch withCustomFields(Object? value) {
    return CountryPatch(
      code: this.code,
      createdAt: this.createdAt,
      customFields: PatchValue.set(value),
      enabled: this.enabled,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      parent: this.parent,
      parentId: this.parentId,
      translations: this.translations,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  CountryPatch withEnabled(bool value) {
    return CountryPatch(
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      enabled: PatchValue.set(value),
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      parent: this.parent,
      parentId: this.parentId,
      translations: this.translations,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  CountryPatch withId(String value) {
    return CountryPatch(
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      enabled: this.enabled,
      id: PatchValue.set(value),
      languageCode: this.languageCode,
      name: this.name,
      parent: this.parent,
      parentId: this.parentId,
      translations: this.translations,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  CountryPatch withLanguageCode(LanguageCode value) {
    return CountryPatch(
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      enabled: this.enabled,
      id: this.id,
      languageCode: PatchValue.set(value),
      name: this.name,
      parent: this.parent,
      parentId: this.parentId,
      translations: this.translations,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  CountryPatch withName(String value) {
    return CountryPatch(
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      enabled: this.enabled,
      id: this.id,
      languageCode: this.languageCode,
      name: PatchValue.set(value),
      parent: this.parent,
      parentId: this.parentId,
      translations: this.translations,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  CountryPatch withParent(Region? value) {
    return CountryPatch(
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      enabled: this.enabled,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      parent: PatchValue.set(value),
      parentId: this.parentId,
      translations: this.translations,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  CountryPatch withParentId(String? value) {
    return CountryPatch(
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      enabled: this.enabled,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      parent: this.parent,
      parentId: PatchValue.set(value),
      translations: this.translations,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  CountryPatch withTranslations(List<RegionTranslation> value) {
    return CountryPatch(
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      enabled: this.enabled,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      parent: this.parent,
      parentId: this.parentId,
      translations: PatchValue.set(value),
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  CountryPatch withType(String value) {
    return CountryPatch(
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      enabled: this.enabled,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      parent: this.parent,
      parentId: this.parentId,
      translations: this.translations,
      type: PatchValue.set(value),
      updatedAt: this.updatedAt,
    );
  }

  CountryPatch withUpdatedAt(DateTime value) {
    return CountryPatch(
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      enabled: this.enabled,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      parent: this.parent,
      parentId: this.parentId,
      translations: this.translations,
      type: this.type,
      updatedAt: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return code.isUnchanged &&
        createdAt.isUnchanged &&
        customFields.isUnchanged &&
        enabled.isUnchanged &&
        id.isUnchanged &&
        languageCode.isUnchanged &&
        name.isUnchanged &&
        parent.isUnchanged &&
        parentId.isUnchanged &&
        translations.isUnchanged &&
        type.isUnchanged &&
        updatedAt.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.code.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Country.codePointer
            : '${Country.codePointer}$pointer',
      );
    }
    for (final pointer in this.createdAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Country.createdAtPointer
            : '${Country.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.customFields.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Country.customFieldsPointer
            : '${Country.customFieldsPointer}$pointer',
      );
    }
    for (final pointer in this.enabled.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Country.enabledPointer
            : '${Country.enabledPointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty ? Country.idPointer : '${Country.idPointer}$pointer',
      );
    }
    for (final pointer in this.languageCode.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Country.languageCodePointer
            : '${Country.languageCodePointer}$pointer',
      );
    }
    for (final pointer in this.name.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Country.namePointer
            : '${Country.namePointer}$pointer',
      );
    }
    for (final pointer in this.parent.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Country.parentPointer
            : '${Country.parentPointer}$pointer',
      );
    }
    for (final pointer in this.parentId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Country.parentIdPointer
            : '${Country.parentIdPointer}$pointer',
      );
    }
    for (final pointer in this.translations.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Country.translationsPointer
            : '${Country.translationsPointer}$pointer',
      );
    }
    for (final pointer in this.type.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Country.typePointer
            : '${Country.typePointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Country.updatedAtPointer
            : '${Country.updatedAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  Country apply(covariant Country target) {
    if (isEmpty) return target;
    return target.copyWith(
      code: this.code.isUnchanged ? target.code : this.code.valueOrNull,
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
      customFields: this.customFields.isUnchanged
          ? target.customFields
          : this.customFields.valueOrNull,
      enabled: this.enabled.isUnchanged
          ? target.enabled
          : this.enabled.valueOrNull,
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      languageCode: this.languageCode.isUnchanged
          ? target.languageCode
          : this.languageCode.valueOrNull,
      name: this.name.isUnchanged ? target.name : this.name.valueOrNull,
      parent: this.parent.isUnchanged ? target.parent : this.parent.valueOrNull,
      parentId: this.parentId.isUnchanged
          ? target.parentId
          : this.parentId.valueOrNull,
      translations: this.translations.isUnchanged
          ? target.translations
          : this.translations.valueOrNull,
      type: this.type.isUnchanged ? target.type : this.type.valueOrNull,
      updatedAt: this.updatedAt.isUnchanged
          ? target.updatedAt
          : this.updatedAt.valueOrNull,
    );
  }

  @override
  CountryPatch compose(ZorphyPatch<Country> next) {
    if (next.isEmpty) return this;
    if (next is! CountryPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'CountryPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return CountryPatch(
      code: next.code.isUnchanged ? this.code : next.code,
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      customFields: next.customFields.isUnchanged
          ? this.customFields
          : next.customFields,
      enabled: next.enabled.isUnchanged ? this.enabled : next.enabled,
      id: next.id.isUnchanged ? this.id : next.id,
      languageCode: next.languageCode.isUnchanged
          ? this.languageCode
          : next.languageCode,
      name: next.name.isUnchanged ? this.name : next.name,
      parent: next.parent.isUnchanged ? this.parent : next.parent,
      parentId: next.parentId.isUnchanged ? this.parentId : next.parentId,
      translations: next.translations.isUnchanged
          ? this.translations
          : next.translations,
      type: next.type.isUnchanged ? this.type : next.type,
      updatedAt: next.updatedAt.isUnchanged ? this.updatedAt : next.updatedAt,
    );
  }

  @override
  CountryPatch invert(Country before) {
    return CountryPatch(
      code: this.code.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.code),
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
      customFields: this.customFields.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.customFields),
      enabled: this.enabled.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.enabled),
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      languageCode: this.languageCode.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.languageCode),
      name: this.name.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.name),
      parent: this.parent.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.parent),
      parentId: this.parentId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.parentId),
      translations: this.translations.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.translations),
      type: this.type.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.type),
      updatedAt: this.updatedAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.updatedAt),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.code.isSet) wire['code'] = this.code.valueOrNull;
    if (this.createdAt.isSet)
      wire['createdAt'] = this.createdAt.valueOrNull?.toIso8601String();
    if (this.customFields.isSet)
      wire['customFields'] = this.customFields.valueOrNull;
    if (this.enabled.isSet) wire['enabled'] = this.enabled.valueOrNull;
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.languageCode.isSet)
      wire['languageCode'] = this.languageCode.valueOrNull == null
          ? null
          : EnumName(this.languageCode.valueOrNull!).name;
    if (this.name.isSet) wire['name'] = this.name.valueOrNull;
    if (this.parent.isSet) wire['parent'] = this.parent.valueOrNull?.toWire();
    if (this.parentId.isSet) wire['parentId'] = this.parentId.valueOrNull;
    if (this.translations.isSet)
      wire['translations'] = this.translations.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.type.isSet) wire['type'] = this.type.valueOrNull;
    if (this.updatedAt.isSet)
      wire['updatedAt'] = this.updatedAt.valueOrNull?.toIso8601String();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'Country',
      'patchKind': 'Country',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static CountryPatch diff(Country previous, Country next) {
    if (identical(previous, next)) return CountryPatch();
    final patch_code = previous.code != next.code
        ? PatchValue<String>.set(next.code)
        : const PatchValue<String>.unchanged();
    final patch_createdAt = previous.createdAt != next.createdAt
        ? PatchValue<DateTime>.set(next.createdAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_customFields = previous.customFields != next.customFields
        ? PatchValue<Object?>.set(next.customFields)
        : const PatchValue<Object?>.unchanged();
    final patch_enabled = previous.enabled != next.enabled
        ? PatchValue<bool>.set(next.enabled)
        : const PatchValue<bool>.unchanged();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_languageCode = previous.languageCode != next.languageCode
        ? PatchValue<LanguageCode>.set(next.languageCode)
        : const PatchValue<LanguageCode>.unchanged();
    final patch_name = previous.name != next.name
        ? PatchValue<String>.set(next.name)
        : const PatchValue<String>.unchanged();
    final patch_parent = previous.parent != next.parent
        ? PatchValue<Region?>.set(next.parent)
        : const PatchValue<Region?>.unchanged();
    final patch_parentId = previous.parentId != next.parentId
        ? PatchValue<String?>.set(next.parentId)
        : const PatchValue<String?>.unchanged();
    final patch_translations =
        !zorphyCollectionEquals(previous.translations, next.translations)
        ? PatchValue<List<RegionTranslation>>.set(next.translations)
        : const PatchValue<List<RegionTranslation>>.unchanged();
    final patch_type = previous.type != next.type
        ? PatchValue<String>.set(next.type)
        : const PatchValue<String>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    return CountryPatch(
      code: patch_code,
      createdAt: patch_createdAt,
      customFields: patch_customFields,
      enabled: patch_enabled,
      id: patch_id,
      languageCode: patch_languageCode,
      name: patch_name,
      parent: patch_parent,
      parentId: patch_parentId,
      translations: patch_translations,
      type: patch_type,
      updatedAt: patch_updatedAt,
    );
  }

  static ZorphyBoundaryResult<CountryPatch> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<String>? codeValue;
    if (ops != null && ops.containsKey('code')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['code'],
        '$prefix/code',
        violations,
      );
      codeValue = (() {
        final codeDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/code',
          violations,
        );
        return codeDecoded == null ? null : PatchValue<String>.set(codeDecoded);
      })();
    }
    PatchValue<DateTime>? createdAtValue;
    if (ops != null && ops.containsKey('createdAt')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['createdAt'],
        '$prefix/createdAt',
        violations,
      );
      createdAtValue = (() {
        final createdAtDecoded = ZorphyPatchWire.asDateTime(
          rawValue,
          '$prefix/createdAt',
          violations,
        );
        return createdAtDecoded == null
            ? null
            : PatchValue<DateTime>.set(createdAtDecoded);
      })();
    }
    PatchValue<Object?>? customFieldsValue;
    if (ops != null && ops.containsKey('customFields')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['customFields'],
        '$prefix/customFields',
        violations,
      );
      customFieldsValue = (() {
        if (rawValue == null) return PatchValue<Object?>.set(null);
        final customFieldsDecoded = ZorphyPatchWire.as<Object>(
          rawValue,
          '$prefix/customFields',
          violations,
        );
        return customFieldsDecoded == null
            ? null
            : PatchValue<Object?>.set(customFieldsDecoded);
      })();
    }
    PatchValue<bool>? enabledValue;
    if (ops != null && ops.containsKey('enabled')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['enabled'],
        '$prefix/enabled',
        violations,
      );
      enabledValue = (() {
        final enabledDecoded = ZorphyPatchWire.as<bool>(
          rawValue,
          '$prefix/enabled',
          violations,
        );
        return enabledDecoded == null
            ? null
            : PatchValue<bool>.set(enabledDecoded);
      })();
    }
    PatchValue<String>? idValue;
    if (ops != null && ops.containsKey('id')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['id'],
        '$prefix/id',
        violations,
      );
      idValue = (() {
        final idDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/id',
          violations,
        );
        return idDecoded == null ? null : PatchValue<String>.set(idDecoded);
      })();
    }
    PatchValue<LanguageCode>? languageCodeValue;
    if (ops != null && ops.containsKey('languageCode')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['languageCode'],
        '$prefix/languageCode',
        violations,
      );
      languageCodeValue = (() {
        final languageCodeDecoded = ZorphyPatchWire.enumByName<LanguageCode>(
          LanguageCode.values,
          rawValue,
          '$prefix/languageCode',
          violations,
          mode: mode,
        );
        return languageCodeDecoded == null
            ? null
            : PatchValue<LanguageCode>.set(languageCodeDecoded);
      })();
    }
    PatchValue<String>? nameValue;
    if (ops != null && ops.containsKey('name')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['name'],
        '$prefix/name',
        violations,
      );
      nameValue = (() {
        final nameDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/name',
          violations,
        );
        return nameDecoded == null ? null : PatchValue<String>.set(nameDecoded);
      })();
    }
    PatchValue<Region?>? parentValue;
    if (ops != null && ops.containsKey('parent')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['parent'],
        '$prefix/parent',
        violations,
      );
      parentValue = (() {
        if (rawValue == null) return PatchValue<Region?>.set(null);
        final parentDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/parent',
            violations,
          );
          return map == null
              ? null
              : Region.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<Region?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(error.violations, '$prefix/parent'),
                  );
                  return null;
                });
        })();
        return parentDecoded == null
            ? null
            : PatchValue<Region?>.set(parentDecoded);
      })();
    }
    PatchValue<String?>? parentIdValue;
    if (ops != null && ops.containsKey('parentId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['parentId'],
        '$prefix/parentId',
        violations,
      );
      parentIdValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final parentIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/parentId',
          violations,
        );
        return parentIdDecoded == null
            ? null
            : PatchValue<String?>.set(parentIdDecoded);
      })();
    }
    PatchValue<List<RegionTranslation>>? translationsValue;
    if (ops != null && ops.containsKey('translations')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['translations'],
        '$prefix/translations',
        violations,
      );
      translationsValue = (() {
        final translationsDecoded =
            ZorphyPatchWire.listValue<RegionTranslation>(
              rawValue,
              '$prefix/translations',
              violations,
              (element, elementPath, violations) => (() {
                final map = ZorphyPatchWire.asObject(
                  element,
                  elementPath,
                  violations,
                );
                return map == null
                    ? null
                    : RegionTranslation.fromWire(
                        map,
                        mode: mode,
                        maxDepth: maxDepth,
                        depth: (depth) + 1,
                      ).fold<RegionTranslation?>((decoded) => decoded, (error) {
                        violations.addAll(
                          ZorphyPatchWire.prefix(error.violations, elementPath),
                        );
                        return null;
                      });
              })(),
            );
        return translationsDecoded == null
            ? null
            : PatchValue<List<RegionTranslation>>.set(translationsDecoded);
      })();
    }
    PatchValue<String>? typeValue;
    if (ops != null && ops.containsKey('type')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['type'],
        '$prefix/type',
        violations,
      );
      typeValue = (() {
        final typeDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/type',
          violations,
        );
        return typeDecoded == null ? null : PatchValue<String>.set(typeDecoded);
      })();
    }
    PatchValue<DateTime>? updatedAtValue;
    if (ops != null && ops.containsKey('updatedAt')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['updatedAt'],
        '$prefix/updatedAt',
        violations,
      );
      updatedAtValue = (() {
        final updatedAtDecoded = ZorphyPatchWire.asDateTime(
          rawValue,
          '$prefix/updatedAt',
          violations,
        );
        return updatedAtDecoded == null
            ? null
            : PatchValue<DateTime>.set(updatedAtDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CountryPatch>(
        targetType: 'CountryPatch',
        violations: violations,
      );
    }
    return BoundaryOk<CountryPatch>(
      CountryPatch(
        code: codeValue ?? const PatchValue<String>.unchanged(),
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        customFields:
            customFieldsValue ?? const PatchValue<Object?>.unchanged(),
        enabled: enabledValue ?? const PatchValue<bool>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        languageCode:
            languageCodeValue ?? const PatchValue<LanguageCode>.unchanged(),
        name: nameValue ?? const PatchValue<String>.unchanged(),
        parent: parentValue ?? const PatchValue<Region?>.unchanged(),
        parentId: parentIdValue ?? const PatchValue<String?>.unchanged(),
        translations:
            translationsValue ??
            const PatchValue<List<RegionTranslation>>.unchanged(),
        type: typeValue ?? const PatchValue<String>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
      ),
    );
  }
}

class CountryMockData {
  CountryMockData._();

  static Country single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'CountryMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return Country.fromTrusted(
      code: 'code-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      enabled: (seed + 465) % 2 == 0,
      id: 'id-${seed}',
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      name: 'name-${seed}',
      parent: RegionMockData.maybeSingle(seed: seed, depth: depth + 1),
      parentId: 'parentid-${seed}',
      translations: [
        ?RegionTranslationMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      type: 'type-${seed}',
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static Country? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<Country> list({int count = 10}) {
    return List<Country>.generate(count, (index) => single(seed: index));
  }

  static CountryPatch samplePatch() {
    var patch = CountryPatch();
    patch = patch.withCode('code-${0}');
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withEnabled((0 + 465) % 2 == 0);
    patch = patch.withId('id-${0}');
    patch = patch.withLanguageCode(
      LanguageCode.values[0 % LanguageCode.values.length],
    );
    patch = patch.withName('name-${0}');
    patch = patch.withParentId('parentid-${0}');
    patch = patch.withType('type-${0}');
    patch = patch.withUpdatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 334)),
    );
    return patch;
  }
}

class CountryWireFixtures {
  CountryWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CountryMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('code'));
    maps.add(Map<String, Object?>.of(base)..['code'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('enabled'));
    maps.add(Map<String, Object?>.of(base)..['enabled'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('languageCode'));
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['parentId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('translations'));
    maps.add(Map<String, Object?>.of(base)..['translations'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('type'));
    maps.add(Map<String, Object?>.of(base)..['type'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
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

DateTime? _boundaryDateTime(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is DateTime) {
    return value;
  }
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) {
      return parsed;
    }
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'DateTime (ISO-8601 String)',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

T? _boundaryEnumFromWire<T extends Enum>(
  List<T> values,
  Object? raw,
  T? Function(String) parse,
  String path,
  List<FieldViolation> violations, {
  T? unknownValue = null,
  ZorphyWireMode mode = ZorphyWireMode.tolerant,
}) {
  if (raw is String) {
    try {
      final parsed = parse(raw);
      if (parsed != null) {
        return parsed;
      }
    } on Object {
      return ZorphyPatchWire.enumByName<T>(
        values,
        raw,
        path,
        violations,
        unknownValue: unknownValue,
        mode: mode,
      );
    }
  }
  return ZorphyPatchWire.enumByName<T>(
    values,
    raw,
    path,
    violations,
    unknownValue: unknownValue,
    mode: mode,
  );
}

/// Typed lenses over [Country] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `Country.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CountryLenses {
  const CountryLenses();

  ZorphyLens<Country, String> get code => const ZorphyLens<Country, String>(
    path: Country.codePointer,
    get: _getCode,
    set: _setCode,
  );

  static String _getCode(Country root) => root.code;

  static Country _setCode(Country root, String value) =>
      root.copyWith(code: value);

  ZorphyLens<Country, DateTime> get createdAt =>
      const ZorphyLens<Country, DateTime>(
        path: Country.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(Country root) => root.createdAt;

  static Country _setCreatedAt(Country root, DateTime value) =>
      root.copyWith(createdAt: value);

  ZorphyLens<Country, Object?> get customFields =>
      const ZorphyLens<Country, Object?>(
        path: Country.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static Object? _getCustomFields(Country root) => root.customFields;

  static Country _setCustomFields(Country root, Object? value) =>
      root.copyWith(customFields: value);

  ZorphyLens<Country, bool> get enabled => const ZorphyLens<Country, bool>(
    path: Country.enabledPointer,
    get: _getEnabled,
    set: _setEnabled,
  );

  static bool _getEnabled(Country root) => root.enabled;

  static Country _setEnabled(Country root, bool value) =>
      root.copyWith(enabled: value);

  ZorphyLens<Country, String> get id => const ZorphyLens<Country, String>(
    path: Country.idPointer,
    get: _getId,
    set: _setId,
  );

  static String _getId(Country root) => root.id;

  static Country _setId(Country root, String value) => root.copyWith(id: value);

  ZorphyLens<Country, LanguageCode> get languageCode =>
      const ZorphyLens<Country, LanguageCode>(
        path: Country.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(Country root) => root.languageCode;

  static Country _setLanguageCode(Country root, LanguageCode value) =>
      root.copyWith(languageCode: value);

  ZorphyLens<Country, String> get name => const ZorphyLens<Country, String>(
    path: Country.namePointer,
    get: _getName,
    set: _setName,
  );

  static String _getName(Country root) => root.name;

  static Country _setName(Country root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<Country, Region?> get parent => const ZorphyLens<Country, Region?>(
    path: Country.parentPointer,
    get: _getParent,
    set: _setParent,
  );

  static Region? _getParent(Country root) => root.parent;

  static Country _setParent(Country root, Region? value) =>
      root.copyWith(parent: value);

  ZorphyLens<Country, String?> get parentId =>
      const ZorphyLens<Country, String?>(
        path: Country.parentIdPointer,
        get: _getParentId,
        set: _setParentId,
      );

  static String? _getParentId(Country root) => root.parentId;

  static Country _setParentId(Country root, String? value) =>
      root.copyWith(parentId: value);

  ZorphyLens<Country, List<RegionTranslation>> get translations =>
      const ZorphyLens<Country, List<RegionTranslation>>(
        path: Country.translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static List<RegionTranslation> _getTranslations(Country root) =>
      root.translations;

  static Country _setTranslations(
    Country root,
    List<RegionTranslation> value,
  ) => root.copyWith(translations: value);

  ZorphyLens<Country, String> get type => const ZorphyLens<Country, String>(
    path: Country.typePointer,
    get: _getType,
    set: _setType,
  );

  static String _getType(Country root) => root.type;

  static Country _setType(Country root, String value) =>
      root.copyWith(type: value);

  ZorphyLens<Country, DateTime> get updatedAt =>
      const ZorphyLens<Country, DateTime>(
        path: Country.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(Country root) => root.updatedAt;

  static Country _setUpdatedAt(Country root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [Country] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CountryFields.all`.
abstract final class CountryFields {
  static const ZorphyField<Country, String> code = ZorphyField<Country, String>(
    name: 'code',
    jsonKey: 'code',
    pointer: Country.codePointer,
    get: _getCode,
    set: _setCode,
  );

  static const ZorphyField<Country, DateTime> createdAt =
      ZorphyField<Country, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: Country.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<Country, Object?> customFields =
      ZorphyField<Country, Object?>(
        name: 'customFields',
        jsonKey: 'customFields',
        pointer: Country.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static const ZorphyField<Country, bool> enabled = ZorphyField<Country, bool>(
    name: 'enabled',
    jsonKey: 'enabled',
    pointer: Country.enabledPointer,
    get: _getEnabled,
    set: _setEnabled,
  );

  static const ZorphyField<Country, String> id = ZorphyField<Country, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: Country.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<Country, LanguageCode> languageCode =
      ZorphyField<Country, LanguageCode>(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer: Country.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static const ZorphyField<Country, String> name = ZorphyField<Country, String>(
    name: 'name',
    jsonKey: 'name',
    pointer: Country.namePointer,
    get: _getName,
    set: _setName,
  );

  static const ZorphyField<Country, Region?> parent =
      ZorphyField<Country, Region?>(
        name: 'parent',
        jsonKey: 'parent',
        pointer: Country.parentPointer,
        get: _getParent,
        set: _setParent,
      );

  static const ZorphyField<Country, String?> parentId =
      ZorphyField<Country, String?>(
        name: 'parentId',
        jsonKey: 'parentId',
        pointer: Country.parentIdPointer,
        get: _getParentId,
        set: _setParentId,
      );

  static const ZorphyField<Country, List<RegionTranslation>> translations =
      ZorphyField<Country, List<RegionTranslation>>(
        name: 'translations',
        jsonKey: 'translations',
        pointer: Country.translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static const ZorphyField<Country, String> type = ZorphyField<Country, String>(
    name: 'type',
    jsonKey: 'type',
    pointer: Country.typePointer,
    get: _getType,
    set: _setType,
  );

  static const ZorphyField<Country, DateTime> updatedAt =
      ZorphyField<Country, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: Country.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<Country, Object?>> all = List.unmodifiable([
    code.asObject,
    createdAt.asObject,
    customFields.asObject,
    enabled.asObject,
    id.asObject,
    languageCode.asObject,
    name.asObject,
    parent.asObject,
    parentId.asObject,
    translations.asObject,
    type.asObject,
    updatedAt.asObject,
  ]);

  static String _getCode(Country root) => root.code;

  static Country _setCode(Country root, String value) =>
      root.copyWith(code: value);

  static DateTime _getCreatedAt(Country root) => root.createdAt;

  static Country _setCreatedAt(Country root, DateTime value) =>
      root.copyWith(createdAt: value);

  static Object? _getCustomFields(Country root) => root.customFields;

  static Country _setCustomFields(Country root, Object? value) =>
      root.copyWith(customFields: value);

  static bool _getEnabled(Country root) => root.enabled;

  static Country _setEnabled(Country root, bool value) =>
      root.copyWith(enabled: value);

  static String _getId(Country root) => root.id;

  static Country _setId(Country root, String value) => root.copyWith(id: value);

  static LanguageCode _getLanguageCode(Country root) => root.languageCode;

  static Country _setLanguageCode(Country root, LanguageCode value) =>
      root.copyWith(languageCode: value);

  static String _getName(Country root) => root.name;

  static Country _setName(Country root, String value) =>
      root.copyWith(name: value);

  static Region? _getParent(Country root) => root.parent;

  static Country _setParent(Country root, Region? value) =>
      root.copyWith(parent: value);

  static String? _getParentId(Country root) => root.parentId;

  static Country _setParentId(Country root, String? value) =>
      root.copyWith(parentId: value);

  static List<RegionTranslation> _getTranslations(Country root) =>
      root.translations;

  static Country _setTranslations(
    Country root,
    List<RegionTranslation> value,
  ) => root.copyWith(translations: value);

  static String _getType(Country root) => root.type;

  static Country _setType(Country root, String value) =>
      root.copyWith(type: value);

  static DateTime _getUpdatedAt(Country root) => root.updatedAt;

  static Country _setUpdatedAt(Country root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// The reflection-free descriptor for [Country] (issue #251).
final class _CountryDescriptor
    implements
        ZorphySingleKeyDescriptor<Country>,
        ZorphyPatchWireDecodable<Country>,
        ZorphyKeyMapDigestible<Country>,
        ZorphySingleKeyDigestible<Country> {
  const _CountryDescriptor._();

  static final List<ZorphyDescriptorField<Country, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<Country, Object?>(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
    (ZorphyDescriptorField<Country, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<Country, Object?>(
      'customFields',
      (entity) => entity.customFields,
      (entity, value) => entity.copyWith(customFields: value),
    )),
    (ZorphyDescriptorField<Country, Object?>(
      'enabled',
      (entity) => entity.enabled,
      (entity, value) => entity.copyWith(enabled: value as bool),
    )),
    (ZorphyDescriptorField<Country, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<Country, Object?>(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<Country, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<Country, Object?>(
      'parent',
      (entity) => entity.parent,
      (entity, value) => entity.copyWith(parent: value as Region?),
    )),
    (ZorphyDescriptorField<Country, Object?>(
      'parentId',
      (entity) => entity.parentId,
      (entity, value) => entity.copyWith(parentId: value as String?),
    )),
    (ZorphyDescriptorField<Country, Object?>(
      'translations',
      (entity) => entity.translations,
      (entity, value) =>
          entity.copyWith(translations: value as List<RegionTranslation>),
    )),
    (ZorphyDescriptorField<Country, Object?>(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as String),
    )),
    (ZorphyDescriptorField<Country, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    Country.codePointer,
    Country.createdAtPointer,
    Country.customFieldsPointer,
    Country.enabledPointer,
    Country.idPointer,
    Country.languageCodePointer,
    Country.namePointer,
    Country.parentPointer,
    Country.parentIdPointer,
    Country.translationsPointer,
    Country.typePointer,
    Country.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    Country.codePointer,
    Country.createdAtPointer,
    Country.customFieldsPointer,
    Country.enabledPointer,
    Country.idPointer,
    Country.languageCodePointer,
    Country.namePointer,
    Country.parentPointer,
    Country.parentIdPointer,
    Country.translationsPointer,
    Country.typePointer,
    Country.updatedAtPointer,
  ];

  String get typeName {
    return 'Country';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<Country, Object?>> get principalKeyFields {
    return [
      ZorphyDescriptorField<Country, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<Country, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(Country entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(Country entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'Country',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(Country entity) {
    return _keySegment('id', entity.id);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(Object key) {
    if (key is! String) {
      throw ArgumentError.value(key, 'id', 'expected String');
    }
    return _keySegment('id', key);
  }

  Object? keyComponent(Country entity, String field) {
    switch (field) {
      case 'id':
        return entity.id;
    }
    return null;
  }

  ZorphyBoundaryResult<String> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['id'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: Country.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'Country',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<Country, Object?>> get fields {
    return [
      ZorphyDescriptorField<Country, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      ZorphyDescriptorField<Country, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<Country, Object?>(
        'customFields',
        (entity) => entity.customFields,
        (entity, value) => entity.copyWith(customFields: value),
      ),
      ZorphyDescriptorField<Country, Object?>(
        'enabled',
        (entity) => entity.enabled,
        (entity, value) => entity.copyWith(enabled: value as bool),
      ),
      ZorphyDescriptorField<Country, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<Country, Object?>(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<Country, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<Country, Object?>(
        'parent',
        (entity) => entity.parent,
        (entity, value) => entity.copyWith(parent: value as Region?),
      ),
      ZorphyDescriptorField<Country, Object?>(
        'parentId',
        (entity) => entity.parentId,
        (entity, value) => entity.copyWith(parentId: value as String?),
      ),
      ZorphyDescriptorField<Country, Object?>(
        'translations',
        (entity) => entity.translations,
        (entity, value) =>
            entity.copyWith(translations: value as List<RegionTranslation>),
      ),
      ZorphyDescriptorField<Country, Object?>(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as String),
      ),
      ZorphyDescriptorField<Country, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  List<ZorphyIndex<Country>> get indexes {
    return const <ZorphyIndex<Country>>[];
  }

  ZorphyPatch<Country> diff(Country previous, Country next) {
    return CountryPatch.diff(previous, next);
  }

  Country applyPatch(Country entity, ZorphyPatch<Country> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(Country entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<Country> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return Country.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<Country>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return CountryPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<Country>>>(
          (value) => BoundaryOk<ZorphyPatch<Country>>(value),
          (error) => BoundaryErr<ZorphyPatch<Country>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(_keySegment('id', value)),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Object principalKeyOf(Country entity) {
    return entity.id;
  }

  ZorphyDescriptorField<Country, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(ZorphyPatch<Country> a, ZorphyPatch<Country> b) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<Country> composePatches(
    ZorphyPatch<Country> base,
    ZorphyPatch<Country> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<Country, Object?>? _descriptorByPointer(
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
