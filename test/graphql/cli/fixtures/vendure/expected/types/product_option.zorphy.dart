// dart format width=80
part of 'product_option.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class ProductOption
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  ProductOption.fromTrusted({
    required this.code,
    required this.createdAt,
    this.customFields,
    required this.group,
    required this.groupId,
    required this.id,
    required this.languageCode,
    required this.name,
    required List<ProductOptionTranslation> translations,
    required this.updatedAt,
  }) : translations = List<ProductOptionTranslation>.unmodifiable(translations);

  final String code;

  final DateTime createdAt;

  final Object? customFields;

  final ProductOptionGroup group;

  final String groupId;

  final String id;

  final LanguageCode languageCode;

  final String name;

  final List<ProductOptionTranslation> translations;

  final DateTime updatedAt;

  static const ProductOptionLenses lenses = ProductOptionLenses();

  static const ZorphySingleKeyDescriptor<ProductOption> descriptor =
      _ProductOptionDescriptor._();

  static const String codePointer = '/code';

  static const String createdAtPointer = '/createdAt';

  static const String customFieldsPointer = '/customFields';

  static const String groupPointer = '/group';

  static const String groupIdPointer = '/groupId';

  static const String idPointer = '/id';

  static const String languageCodePointer = '/languageCode';

  static const String namePointer = '/name';

  static const String translationsPointer = '/translations';

  static const String updatedAtPointer = '/updatedAt';

  ProductOptionCopyWith get copyWith => _ProductOptionCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProductOption &&
        this.code == other.code &&
        this.createdAt == other.createdAt &&
        this.customFields == other.customFields &&
        this.group == other.group &&
        this.groupId == other.groupId &&
        this.id == other.id &&
        this.languageCode == other.languageCode &&
        this.name == other.name &&
        ZorphyCollections.equals(this.translations, other.translations) &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([
    code,
    createdAt,
    customFields,
    group,
    groupId,
    id,
    languageCode,
    name,
    ZorphyCollections.hash(translations),
    updatedAt,
  ]);

  @override
  String toString() =>
      'ProductOption(code: ${code}, createdAt: ${createdAt}, customFields: ${customFields}, group: ${group}, groupId: ${groupId}, id: ${id}, languageCode: ${languageCode}, name: ${name}, translations: ${translations}, updatedAt: ${updatedAt})';

  String get principalKey => id;

  static ZorphyBoundaryResult<ProductOption> fromWire(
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
      return BoundaryErr<ProductOption>(
        targetType: 'ProductOption',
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
          'group',
          'groupId',
          'id',
          'languageCode',
          'name',
          'translations',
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
    final Object? raw_group = rawMap['group'];
    ProductOptionGroup? _group;
    final map_group = _boundaryObject(raw_group, groupPointer, violations);
    if (map_group != null) {
      ProductOptionGroup.fromWire(
        map_group,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _group = value;
        },
        (error) =>
            violations.addAll(_boundaryPrefix(error.violations, groupPointer)),
      );
    }
    final Object? raw_groupId = rawMap['groupId'];
    final String? _groupId = _boundaryAs<String>(
      raw_groupId,
      groupIdPointer,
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
    final Object? raw_translations = rawMap['translations'];
    List<ProductOptionTranslation>? _translations;
    final list_translations = _boundaryList(
      raw_translations,
      translationsPointer,
      violations,
    );
    if (list_translations != null) {
      final decoded_translations = <ProductOptionTranslation>[];
      for (var i = 0; i < list_translations.length; i++) {
        final path_translations = translationsPointer + '[$i]';
        final element_translations = _boundaryObject(
          list_translations[i],
          path_translations,
          violations,
        );
        if (element_translations != null) {
          ProductOptionTranslation.fromWire(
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
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<ProductOption>(
        targetType: 'ProductOption',
        violations: violations,
      );
    }
    return BoundaryOk<ProductOption>(
      ProductOption.fromTrusted(
        code: _code!,
        createdAt: _createdAt!,
        customFields: _customFields,
        group: _group!,
        groupId: _groupId!,
        id: _id!,
        languageCode: _languageCode!,
        name: _name!,
        translations: _translations!,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ProductOption',
      );
    }
    final map = <String, Object?>{};
    map['code'] = this.code;
    map['createdAt'] = this.createdAt.toIso8601String();
    final _customFields = this.customFields;
    if (_customFields != null) {
      map['customFields'] = _customFields;
    }
    map['group'] = this.group.toWire(depth: depth + 1, maxDepth: maxDepth);
    map['groupId'] = this.groupId;
    map['id'] = this.id;
    map['languageCode'] = this.languageCode.toWire();
    map['name'] = this.name;
    map['translations'] = this.translations
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<ProductOption> fromJson(
    Map<String, dynamic> json,
  ) {
    return ProductOption.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ProductOption].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ProductOption, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      codePointer => ZorphyLens<ProductOption, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as String),
      ),
      createdAtPointer => ZorphyLens<ProductOption, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      customFieldsPointer => ZorphyLens<ProductOption, Object?>(
        path: customFieldsPointer,
        get: (root) => root.customFields,
        set: (root, value) => root.copyWith(customFields: value),
      ),
      groupPointer => ZorphyLens<ProductOption, Object?>(
        path: groupPointer,
        get: (root) => root.group,
        set: (root, value) => root.copyWith(group: value as ProductOptionGroup),
      ),
      groupIdPointer => ZorphyLens<ProductOption, Object?>(
        path: groupIdPointer,
        get: (root) => root.groupId,
        set: (root, value) => root.copyWith(groupId: value as String),
      ),
      idPointer => ZorphyLens<ProductOption, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      languageCodePointer => ZorphyLens<ProductOption, Object?>(
        path: languageCodePointer,
        get: (root) => root.languageCode,
        set: (root, value) =>
            root.copyWith(languageCode: value as LanguageCode),
      ),
      namePointer => ZorphyLens<ProductOption, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      translationsPointer => ZorphyLens<ProductOption, Object?>(
        path: translationsPointer,
        get: (root) => root.translations,
        set: (root, value) => root.copyWith(
          translations: value as List<ProductOptionTranslation>,
        ),
      ),
      updatedAtPointer => ZorphyLens<ProductOption, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class ProductOptionCopyWith {
  ProductOption call({
    String? code,
    DateTime? createdAt,
    Object? customFields = _sentinel,
    ProductOptionGroup? group,
    String? groupId,
    String? id,
    LanguageCode? languageCode,
    String? name,
    List<ProductOptionTranslation>? translations,
    DateTime? updatedAt,
  });
}

final class _ProductOptionCopyWith implements ProductOptionCopyWith {
  const _ProductOptionCopyWith(this._value);

  final ProductOption _value;

  @override
  ProductOption call({
    Object? code,
    Object? createdAt,
    Object? customFields = _sentinel,
    Object? group,
    Object? groupId,
    Object? id,
    Object? languageCode,
    Object? name,
    Object? translations,
    Object? updatedAt,
  }) {
    _value;
    return ProductOption.fromTrusted(
      code: code == null ? _value.code : code as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      customFields: _zorphyCopyWithIdentical(customFields, _sentinel)
          ? _value.customFields
          : customFields,
      group: group == null ? _value.group : group as ProductOptionGroup,
      groupId: groupId == null ? _value.groupId : groupId as String,
      id: id == null ? _value.id : id as String,
      languageCode: languageCode == null
          ? _value.languageCode
          : languageCode as LanguageCode,
      name: name == null ? _value.name : name as String,
      translations: translations == null
          ? _value.translations
          : translations as List<ProductOptionTranslation>,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

final class ProductOptionPatch implements ZorphyPatch<ProductOption> {
  ProductOptionPatch({
    PatchValue<String> code = const PatchValue.unchanged(),
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<Object?> customFields = const PatchValue.unchanged(),
    PatchValue<ProductOptionGroup> group = const PatchValue.unchanged(),
    PatchValue<String> groupId = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<LanguageCode> languageCode = const PatchValue.unchanged(),
    PatchValue<String> name = const PatchValue.unchanged(),
    PatchValue<List<ProductOptionTranslation>> translations =
        const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
  }) : code = code,
       createdAt = createdAt,
       customFields = customFields,
       group = group,
       groupId = groupId,
       id = id,
       languageCode = languageCode,
       name = name,
       translations = translations,
       updatedAt = updatedAt;

  final PatchValue<String> code;

  final PatchValue<DateTime> createdAt;

  final PatchValue<Object?> customFields;

  final PatchValue<ProductOptionGroup> group;

  final PatchValue<String> groupId;

  final PatchValue<String> id;

  final PatchValue<LanguageCode> languageCode;

  final PatchValue<String> name;

  final PatchValue<List<ProductOptionTranslation>> translations;

  final PatchValue<DateTime> updatedAt;

  ProductOptionPatch withCode(String value) {
    return ProductOptionPatch(
      code: PatchValue.set(value),
      createdAt: this.createdAt,
      customFields: this.customFields,
      group: this.group,
      groupId: this.groupId,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ProductOptionPatch withCreatedAt(DateTime value) {
    return ProductOptionPatch(
      code: this.code,
      createdAt: PatchValue.set(value),
      customFields: this.customFields,
      group: this.group,
      groupId: this.groupId,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ProductOptionPatch withCustomFields(Object? value) {
    return ProductOptionPatch(
      code: this.code,
      createdAt: this.createdAt,
      customFields: PatchValue.set(value),
      group: this.group,
      groupId: this.groupId,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ProductOptionPatch withGroup(ProductOptionGroup value) {
    return ProductOptionPatch(
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      group: PatchValue.set(value),
      groupId: this.groupId,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ProductOptionPatch withGroupId(String value) {
    return ProductOptionPatch(
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      group: this.group,
      groupId: PatchValue.set(value),
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ProductOptionPatch withId(String value) {
    return ProductOptionPatch(
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      group: this.group,
      groupId: this.groupId,
      id: PatchValue.set(value),
      languageCode: this.languageCode,
      name: this.name,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ProductOptionPatch withLanguageCode(LanguageCode value) {
    return ProductOptionPatch(
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      group: this.group,
      groupId: this.groupId,
      id: this.id,
      languageCode: PatchValue.set(value),
      name: this.name,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ProductOptionPatch withName(String value) {
    return ProductOptionPatch(
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      group: this.group,
      groupId: this.groupId,
      id: this.id,
      languageCode: this.languageCode,
      name: PatchValue.set(value),
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ProductOptionPatch withTranslations(List<ProductOptionTranslation> value) {
    return ProductOptionPatch(
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      group: this.group,
      groupId: this.groupId,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      translations: PatchValue.set(value),
      updatedAt: this.updatedAt,
    );
  }

  ProductOptionPatch withUpdatedAt(DateTime value) {
    return ProductOptionPatch(
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      group: this.group,
      groupId: this.groupId,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      translations: this.translations,
      updatedAt: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return code.isUnchanged &&
        createdAt.isUnchanged &&
        customFields.isUnchanged &&
        group.isUnchanged &&
        groupId.isUnchanged &&
        id.isUnchanged &&
        languageCode.isUnchanged &&
        name.isUnchanged &&
        translations.isUnchanged &&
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
            ? ProductOption.codePointer
            : '${ProductOption.codePointer}$pointer',
      );
    }
    for (final pointer in this.createdAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductOption.createdAtPointer
            : '${ProductOption.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.customFields.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductOption.customFieldsPointer
            : '${ProductOption.customFieldsPointer}$pointer',
      );
    }
    for (final pointer in this.group.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductOption.groupPointer
            : '${ProductOption.groupPointer}$pointer',
      );
    }
    for (final pointer in this.groupId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductOption.groupIdPointer
            : '${ProductOption.groupIdPointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductOption.idPointer
            : '${ProductOption.idPointer}$pointer',
      );
    }
    for (final pointer in this.languageCode.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductOption.languageCodePointer
            : '${ProductOption.languageCodePointer}$pointer',
      );
    }
    for (final pointer in this.name.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductOption.namePointer
            : '${ProductOption.namePointer}$pointer',
      );
    }
    for (final pointer in this.translations.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductOption.translationsPointer
            : '${ProductOption.translationsPointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductOption.updatedAtPointer
            : '${ProductOption.updatedAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  ProductOption apply(covariant ProductOption target) {
    if (isEmpty) return target;
    return target.copyWith(
      code: this.code.isUnchanged ? target.code : this.code.valueOrNull,
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
      customFields: this.customFields.isUnchanged
          ? target.customFields
          : this.customFields.valueOrNull,
      group: this.group.isUnchanged ? target.group : this.group.valueOrNull,
      groupId: this.groupId.isUnchanged
          ? target.groupId
          : this.groupId.valueOrNull,
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      languageCode: this.languageCode.isUnchanged
          ? target.languageCode
          : this.languageCode.valueOrNull,
      name: this.name.isUnchanged ? target.name : this.name.valueOrNull,
      translations: this.translations.isUnchanged
          ? target.translations
          : this.translations.valueOrNull,
      updatedAt: this.updatedAt.isUnchanged
          ? target.updatedAt
          : this.updatedAt.valueOrNull,
    );
  }

  @override
  ProductOptionPatch compose(ZorphyPatch<ProductOption> next) {
    if (next.isEmpty) return this;
    if (next is! ProductOptionPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'ProductOptionPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return ProductOptionPatch(
      code: next.code.isUnchanged ? this.code : next.code,
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      customFields: next.customFields.isUnchanged
          ? this.customFields
          : next.customFields,
      group: next.group.isUnchanged ? this.group : next.group,
      groupId: next.groupId.isUnchanged ? this.groupId : next.groupId,
      id: next.id.isUnchanged ? this.id : next.id,
      languageCode: next.languageCode.isUnchanged
          ? this.languageCode
          : next.languageCode,
      name: next.name.isUnchanged ? this.name : next.name,
      translations: next.translations.isUnchanged
          ? this.translations
          : next.translations,
      updatedAt: next.updatedAt.isUnchanged ? this.updatedAt : next.updatedAt,
    );
  }

  @override
  ProductOptionPatch invert(ProductOption before) {
    return ProductOptionPatch(
      code: this.code.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.code),
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
      customFields: this.customFields.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.customFields),
      group: this.group.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.group),
      groupId: this.groupId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.groupId),
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      languageCode: this.languageCode.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.languageCode),
      name: this.name.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.name),
      translations: this.translations.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.translations),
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
    if (this.group.isSet) wire['group'] = this.group.valueOrNull?.toWire();
    if (this.groupId.isSet) wire['groupId'] = this.groupId.valueOrNull;
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.languageCode.isSet)
      wire['languageCode'] = this.languageCode.valueOrNull == null
          ? null
          : EnumName(this.languageCode.valueOrNull!).name;
    if (this.name.isSet) wire['name'] = this.name.valueOrNull;
    if (this.translations.isSet)
      wire['translations'] = this.translations.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.updatedAt.isSet)
      wire['updatedAt'] = this.updatedAt.valueOrNull?.toIso8601String();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'ProductOption',
      'patchKind': 'ProductOption',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static ProductOptionPatch diff(ProductOption previous, ProductOption next) {
    if (identical(previous, next)) return ProductOptionPatch();
    final patch_code = previous.code != next.code
        ? PatchValue<String>.set(next.code)
        : const PatchValue<String>.unchanged();
    final patch_createdAt = previous.createdAt != next.createdAt
        ? PatchValue<DateTime>.set(next.createdAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_customFields = previous.customFields != next.customFields
        ? PatchValue<Object?>.set(next.customFields)
        : const PatchValue<Object?>.unchanged();
    final patch_group = previous.group != next.group
        ? PatchValue<ProductOptionGroup>.set(next.group)
        : const PatchValue<ProductOptionGroup>.unchanged();
    final patch_groupId = previous.groupId != next.groupId
        ? PatchValue<String>.set(next.groupId)
        : const PatchValue<String>.unchanged();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_languageCode = previous.languageCode != next.languageCode
        ? PatchValue<LanguageCode>.set(next.languageCode)
        : const PatchValue<LanguageCode>.unchanged();
    final patch_name = previous.name != next.name
        ? PatchValue<String>.set(next.name)
        : const PatchValue<String>.unchanged();
    final patch_translations =
        !zorphyCollectionEquals(previous.translations, next.translations)
        ? PatchValue<List<ProductOptionTranslation>>.set(next.translations)
        : const PatchValue<List<ProductOptionTranslation>>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    return ProductOptionPatch(
      code: patch_code,
      createdAt: patch_createdAt,
      customFields: patch_customFields,
      group: patch_group,
      groupId: patch_groupId,
      id: patch_id,
      languageCode: patch_languageCode,
      name: patch_name,
      translations: patch_translations,
      updatedAt: patch_updatedAt,
    );
  }

  static ZorphyBoundaryResult<ProductOptionPatch> fromWire(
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
    PatchValue<ProductOptionGroup>? groupValue;
    if (ops != null && ops.containsKey('group')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['group'],
        '$prefix/group',
        violations,
      );
      groupValue = (() {
        final groupDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/group',
            violations,
          );
          return map == null
              ? null
              : ProductOptionGroup.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<ProductOptionGroup?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(error.violations, '$prefix/group'),
                  );
                  return null;
                });
        })();
        return groupDecoded == null
            ? null
            : PatchValue<ProductOptionGroup>.set(groupDecoded);
      })();
    }
    PatchValue<String>? groupIdValue;
    if (ops != null && ops.containsKey('groupId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['groupId'],
        '$prefix/groupId',
        violations,
      );
      groupIdValue = (() {
        final groupIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/groupId',
          violations,
        );
        return groupIdDecoded == null
            ? null
            : PatchValue<String>.set(groupIdDecoded);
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
    PatchValue<List<ProductOptionTranslation>>? translationsValue;
    if (ops != null && ops.containsKey('translations')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['translations'],
        '$prefix/translations',
        violations,
      );
      translationsValue = (() {
        final translationsDecoded =
            ZorphyPatchWire.listValue<ProductOptionTranslation>(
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
                    : ProductOptionTranslation.fromWire(
                        map,
                        mode: mode,
                        maxDepth: maxDepth,
                        depth: (depth) + 1,
                      ).fold<ProductOptionTranslation?>((decoded) => decoded, (
                        error,
                      ) {
                        violations.addAll(
                          ZorphyPatchWire.prefix(error.violations, elementPath),
                        );
                        return null;
                      });
              })(),
            );
        return translationsDecoded == null
            ? null
            : PatchValue<List<ProductOptionTranslation>>.set(
                translationsDecoded,
              );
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
      return BoundaryErr<ProductOptionPatch>(
        targetType: 'ProductOptionPatch',
        violations: violations,
      );
    }
    return BoundaryOk<ProductOptionPatch>(
      ProductOptionPatch(
        code: codeValue ?? const PatchValue<String>.unchanged(),
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        customFields:
            customFieldsValue ?? const PatchValue<Object?>.unchanged(),
        group: groupValue ?? const PatchValue<ProductOptionGroup>.unchanged(),
        groupId: groupIdValue ?? const PatchValue<String>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        languageCode:
            languageCodeValue ?? const PatchValue<LanguageCode>.unchanged(),
        name: nameValue ?? const PatchValue<String>.unchanged(),
        translations:
            translationsValue ??
            const PatchValue<List<ProductOptionTranslation>>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
      ),
    );
  }
}

class ProductOptionMockData {
  ProductOptionMockData._();

  static ProductOption single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ProductOptionMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ProductOption.fromTrusted(
      code: 'code-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      group: ProductOptionGroupMockData.single(seed: seed, depth: depth + 1),
      groupId: 'groupid-${seed}',
      id: 'id-${seed}',
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      name: 'name-${seed}',
      translations: [
        ?ProductOptionTranslationMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static ProductOption? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ProductOption> list({int count = 10}) {
    return List<ProductOption>.generate(count, (index) => single(seed: index));
  }

  static ProductOptionPatch samplePatch() {
    var patch = ProductOptionPatch();
    patch = patch.withCode('code-${0}');
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withGroupId('groupid-${0}');
    patch = patch.withId('id-${0}');
    patch = patch.withLanguageCode(
      LanguageCode.values[0 % LanguageCode.values.length],
    );
    patch = patch.withName('name-${0}');
    patch = patch.withUpdatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 334)),
    );
    return patch;
  }
}

class ProductOptionWireFixtures {
  ProductOptionWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ProductOptionMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('code'));
    maps.add(Map<String, Object?>.of(base)..['code'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('group'));
    maps.add(Map<String, Object?>.of(base)..remove('groupId'));
    maps.add(Map<String, Object?>.of(base)..['groupId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('languageCode'));
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('translations'));
    maps.add(Map<String, Object?>.of(base)..['translations'] = 'not-a-list');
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

/// Typed lenses over [ProductOption] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ProductOption.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ProductOptionLenses {
  const ProductOptionLenses();

  ZorphyLens<ProductOption, String> get code =>
      const ZorphyLens<ProductOption, String>(
        path: ProductOption.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(ProductOption root) => root.code;

  static ProductOption _setCode(ProductOption root, String value) =>
      root.copyWith(code: value);

  ZorphyLens<ProductOption, DateTime> get createdAt =>
      const ZorphyLens<ProductOption, DateTime>(
        path: ProductOption.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(ProductOption root) => root.createdAt;

  static ProductOption _setCreatedAt(ProductOption root, DateTime value) =>
      root.copyWith(createdAt: value);

  ZorphyLens<ProductOption, Object?> get customFields =>
      const ZorphyLens<ProductOption, Object?>(
        path: ProductOption.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static Object? _getCustomFields(ProductOption root) => root.customFields;

  static ProductOption _setCustomFields(ProductOption root, Object? value) =>
      root.copyWith(customFields: value);

  ZorphyLens<ProductOption, ProductOptionGroup> get group =>
      const ZorphyLens<ProductOption, ProductOptionGroup>(
        path: ProductOption.groupPointer,
        get: _getGroup,
        set: _setGroup,
      );

  static ProductOptionGroup _getGroup(ProductOption root) => root.group;

  static ProductOption _setGroup(
    ProductOption root,
    ProductOptionGroup value,
  ) => root.copyWith(group: value);

  ZorphyLens<ProductOption, String> get groupId =>
      const ZorphyLens<ProductOption, String>(
        path: ProductOption.groupIdPointer,
        get: _getGroupId,
        set: _setGroupId,
      );

  static String _getGroupId(ProductOption root) => root.groupId;

  static ProductOption _setGroupId(ProductOption root, String value) =>
      root.copyWith(groupId: value);

  ZorphyLens<ProductOption, String> get id =>
      const ZorphyLens<ProductOption, String>(
        path: ProductOption.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(ProductOption root) => root.id;

  static ProductOption _setId(ProductOption root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<ProductOption, LanguageCode> get languageCode =>
      const ZorphyLens<ProductOption, LanguageCode>(
        path: ProductOption.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(ProductOption root) => root.languageCode;

  static ProductOption _setLanguageCode(
    ProductOption root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<ProductOption, String> get name =>
      const ZorphyLens<ProductOption, String>(
        path: ProductOption.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(ProductOption root) => root.name;

  static ProductOption _setName(ProductOption root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<ProductOption, List<ProductOptionTranslation>> get translations =>
      const ZorphyLens<ProductOption, List<ProductOptionTranslation>>(
        path: ProductOption.translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static List<ProductOptionTranslation> _getTranslations(ProductOption root) =>
      root.translations;

  static ProductOption _setTranslations(
    ProductOption root,
    List<ProductOptionTranslation> value,
  ) => root.copyWith(translations: value);

  ZorphyLens<ProductOption, DateTime> get updatedAt =>
      const ZorphyLens<ProductOption, DateTime>(
        path: ProductOption.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(ProductOption root) => root.updatedAt;

  static ProductOption _setUpdatedAt(ProductOption root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [ProductOption] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ProductOptionFields.all`.
abstract final class ProductOptionFields {
  static const ZorphyField<ProductOption, String> code =
      ZorphyField<ProductOption, String>(
        name: 'code',
        jsonKey: 'code',
        pointer: ProductOption.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static const ZorphyField<ProductOption, DateTime> createdAt =
      ZorphyField<ProductOption, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: ProductOption.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<ProductOption, Object?> customFields =
      ZorphyField<ProductOption, Object?>(
        name: 'customFields',
        jsonKey: 'customFields',
        pointer: ProductOption.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static const ZorphyField<ProductOption, ProductOptionGroup> group =
      ZorphyField<ProductOption, ProductOptionGroup>(
        name: 'group',
        jsonKey: 'group',
        pointer: ProductOption.groupPointer,
        get: _getGroup,
        set: _setGroup,
      );

  static const ZorphyField<ProductOption, String> groupId =
      ZorphyField<ProductOption, String>(
        name: 'groupId',
        jsonKey: 'groupId',
        pointer: ProductOption.groupIdPointer,
        get: _getGroupId,
        set: _setGroupId,
      );

  static const ZorphyField<ProductOption, String> id =
      ZorphyField<ProductOption, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: ProductOption.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<ProductOption, LanguageCode> languageCode =
      ZorphyField<ProductOption, LanguageCode>(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer: ProductOption.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static const ZorphyField<ProductOption, String> name =
      ZorphyField<ProductOption, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: ProductOption.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<ProductOption, List<ProductOptionTranslation>>
  translations = ZorphyField<ProductOption, List<ProductOptionTranslation>>(
    name: 'translations',
    jsonKey: 'translations',
    pointer: ProductOption.translationsPointer,
    get: _getTranslations,
    set: _setTranslations,
  );

  static const ZorphyField<ProductOption, DateTime> updatedAt =
      ZorphyField<ProductOption, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: ProductOption.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<ProductOption, Object?>> all =
      List.unmodifiable([
        code.asObject,
        createdAt.asObject,
        customFields.asObject,
        group.asObject,
        groupId.asObject,
        id.asObject,
        languageCode.asObject,
        name.asObject,
        translations.asObject,
        updatedAt.asObject,
      ]);

  static String _getCode(ProductOption root) => root.code;

  static ProductOption _setCode(ProductOption root, String value) =>
      root.copyWith(code: value);

  static DateTime _getCreatedAt(ProductOption root) => root.createdAt;

  static ProductOption _setCreatedAt(ProductOption root, DateTime value) =>
      root.copyWith(createdAt: value);

  static Object? _getCustomFields(ProductOption root) => root.customFields;

  static ProductOption _setCustomFields(ProductOption root, Object? value) =>
      root.copyWith(customFields: value);

  static ProductOptionGroup _getGroup(ProductOption root) => root.group;

  static ProductOption _setGroup(
    ProductOption root,
    ProductOptionGroup value,
  ) => root.copyWith(group: value);

  static String _getGroupId(ProductOption root) => root.groupId;

  static ProductOption _setGroupId(ProductOption root, String value) =>
      root.copyWith(groupId: value);

  static String _getId(ProductOption root) => root.id;

  static ProductOption _setId(ProductOption root, String value) =>
      root.copyWith(id: value);

  static LanguageCode _getLanguageCode(ProductOption root) => root.languageCode;

  static ProductOption _setLanguageCode(
    ProductOption root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static String _getName(ProductOption root) => root.name;

  static ProductOption _setName(ProductOption root, String value) =>
      root.copyWith(name: value);

  static List<ProductOptionTranslation> _getTranslations(ProductOption root) =>
      root.translations;

  static ProductOption _setTranslations(
    ProductOption root,
    List<ProductOptionTranslation> value,
  ) => root.copyWith(translations: value);

  static DateTime _getUpdatedAt(ProductOption root) => root.updatedAt;

  static ProductOption _setUpdatedAt(ProductOption root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// The reflection-free descriptor for [ProductOption] (issue #251).
final class _ProductOptionDescriptor
    implements
        ZorphySingleKeyDescriptor<ProductOption>,
        ZorphyPatchWireDecodable<ProductOption>,
        ZorphyKeyMapDigestible<ProductOption>,
        ZorphySingleKeyDigestible<ProductOption> {
  const _ProductOptionDescriptor._();

  static final List<ZorphyDescriptorField<ProductOption, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ProductOption, Object?>(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
    (ZorphyDescriptorField<ProductOption, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<ProductOption, Object?>(
      'customFields',
      (entity) => entity.customFields,
      (entity, value) => entity.copyWith(customFields: value),
    )),
    (ZorphyDescriptorField<ProductOption, Object?>(
      'group',
      (entity) => entity.group,
      (entity, value) => entity.copyWith(group: value as ProductOptionGroup),
    )),
    (ZorphyDescriptorField<ProductOption, Object?>(
      'groupId',
      (entity) => entity.groupId,
      (entity, value) => entity.copyWith(groupId: value as String),
    )),
    (ZorphyDescriptorField<ProductOption, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<ProductOption, Object?>(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<ProductOption, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<ProductOption, Object?>(
      'translations',
      (entity) => entity.translations,
      (entity, value) => entity.copyWith(
        translations: value as List<ProductOptionTranslation>,
      ),
    )),
    (ZorphyDescriptorField<ProductOption, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ProductOption.codePointer,
    ProductOption.createdAtPointer,
    ProductOption.customFieldsPointer,
    ProductOption.groupPointer,
    ProductOption.groupIdPointer,
    ProductOption.idPointer,
    ProductOption.languageCodePointer,
    ProductOption.namePointer,
    ProductOption.translationsPointer,
    ProductOption.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ProductOption.codePointer,
    ProductOption.createdAtPointer,
    ProductOption.customFieldsPointer,
    ProductOption.groupPointer,
    ProductOption.groupIdPointer,
    ProductOption.idPointer,
    ProductOption.languageCodePointer,
    ProductOption.namePointer,
    ProductOption.translationsPointer,
    ProductOption.updatedAtPointer,
  ];

  String get typeName {
    return 'ProductOption';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<ProductOption, Object?>> get principalKeyFields {
    return [
      ZorphyDescriptorField<ProductOption, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<ProductOption, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(ProductOption entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(ProductOption entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'ProductOption',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(ProductOption entity) {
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

  Object? keyComponent(ProductOption entity, String field) {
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
          path: ProductOption.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'ProductOption',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<ProductOption, Object?>> get fields {
    return [
      ZorphyDescriptorField<ProductOption, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      ZorphyDescriptorField<ProductOption, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<ProductOption, Object?>(
        'customFields',
        (entity) => entity.customFields,
        (entity, value) => entity.copyWith(customFields: value),
      ),
      ZorphyDescriptorField<ProductOption, Object?>(
        'group',
        (entity) => entity.group,
        (entity, value) => entity.copyWith(group: value as ProductOptionGroup),
      ),
      ZorphyDescriptorField<ProductOption, Object?>(
        'groupId',
        (entity) => entity.groupId,
        (entity, value) => entity.copyWith(groupId: value as String),
      ),
      ZorphyDescriptorField<ProductOption, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<ProductOption, Object?>(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<ProductOption, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<ProductOption, Object?>(
        'translations',
        (entity) => entity.translations,
        (entity, value) => entity.copyWith(
          translations: value as List<ProductOptionTranslation>,
        ),
      ),
      ZorphyDescriptorField<ProductOption, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  List<ZorphyIndex<ProductOption>> get indexes {
    return const <ZorphyIndex<ProductOption>>[];
  }

  ZorphyPatch<ProductOption> diff(ProductOption previous, ProductOption next) {
    return ProductOptionPatch.diff(previous, next);
  }

  ProductOption applyPatch(
    ProductOption entity,
    ZorphyPatch<ProductOption> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(ProductOption entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ProductOption> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ProductOption.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<ProductOption>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return ProductOptionPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<ProductOption>>>(
          (value) => BoundaryOk<ZorphyPatch<ProductOption>>(value),
          (error) => BoundaryErr<ZorphyPatch<ProductOption>>(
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

  Object principalKeyOf(ProductOption entity) {
    return entity.id;
  }

  ZorphyDescriptorField<ProductOption, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(
    ZorphyPatch<ProductOption> a,
    ZorphyPatch<ProductOption> b,
  ) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<ProductOption> composePatches(
    ZorphyPatch<ProductOption> base,
    ZorphyPatch<ProductOption> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<ProductOption, Object?>? _descriptorByPointer(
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
