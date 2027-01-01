// dart format width=80
part of 'product_option_group.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class ProductOptionGroup
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  ProductOptionGroup.fromTrusted({
    required this.code,
    required this.createdAt,
    this.customFields,
    required this.id,
    required this.languageCode,
    required this.name,
    required List<ProductOption> options,
    required List<ProductOptionGroupTranslation> translations,
    required this.updatedAt,
  }) : options = List<ProductOption>.unmodifiable(options),
       translations = List<ProductOptionGroupTranslation>.unmodifiable(
         translations,
       );

  final String code;

  final DateTime createdAt;

  final Object? customFields;

  final String id;

  final LanguageCode languageCode;

  final String name;

  final List<ProductOption> options;

  final List<ProductOptionGroupTranslation> translations;

  final DateTime updatedAt;

  static const ProductOptionGroupLenses lenses = ProductOptionGroupLenses();

  static const ZorphySingleKeyDescriptor<ProductOptionGroup> descriptor =
      _ProductOptionGroupDescriptor._();

  static const String codePointer = '/code';

  static const String createdAtPointer = '/createdAt';

  static const String customFieldsPointer = '/customFields';

  static const String idPointer = '/id';

  static const String languageCodePointer = '/languageCode';

  static const String namePointer = '/name';

  static const String optionsPointer = '/options';

  static const String translationsPointer = '/translations';

  static const String updatedAtPointer = '/updatedAt';

  ProductOptionGroupCopyWith get copyWith => _ProductOptionGroupCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProductOptionGroup &&
        this.code == other.code &&
        this.createdAt == other.createdAt &&
        this.customFields == other.customFields &&
        this.id == other.id &&
        this.languageCode == other.languageCode &&
        this.name == other.name &&
        ZorphyCollections.equals(this.options, other.options) &&
        ZorphyCollections.equals(this.translations, other.translations) &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([
    code,
    createdAt,
    customFields,
    id,
    languageCode,
    name,
    ZorphyCollections.hash(options),
    ZorphyCollections.hash(translations),
    updatedAt,
  ]);

  @override
  String toString() =>
      'ProductOptionGroup(code: ${code}, createdAt: ${createdAt}, customFields: ${customFields}, id: ${id}, languageCode: ${languageCode}, name: ${name}, options: ${options}, translations: ${translations}, updatedAt: ${updatedAt})';

  String get principalKey => id;

  static ZorphyBoundaryResult<ProductOptionGroup> fromWire(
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
      return BoundaryErr<ProductOptionGroup>(
        targetType: 'ProductOptionGroup',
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
          'id',
          'languageCode',
          'name',
          'options',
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_languageCode = rawMap['languageCode'];
    final LanguageCode? _languageCode =
        ZorphyPatchWire.enumByName<LanguageCode>(
          LanguageCode.values,
          raw_languageCode,
          languageCodePointer,
          violations,
        );
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_options = rawMap['options'];
    List<ProductOption>? _options;
    final list_options = _boundaryList(raw_options, optionsPointer, violations);
    if (list_options != null) {
      final decoded_options = <ProductOption>[];
      for (var i = 0; i < list_options.length; i++) {
        final path_options = optionsPointer + '[$i]';
        final element_options = _boundaryObject(
          list_options[i],
          path_options,
          violations,
        );
        if (element_options != null) {
          ProductOption.fromWire(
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
    final Object? raw_translations = rawMap['translations'];
    List<ProductOptionGroupTranslation>? _translations;
    final list_translations = _boundaryList(
      raw_translations,
      translationsPointer,
      violations,
    );
    if (list_translations != null) {
      final decoded_translations = <ProductOptionGroupTranslation>[];
      for (var i = 0; i < list_translations.length; i++) {
        final path_translations = translationsPointer + '[$i]';
        final element_translations = _boundaryObject(
          list_translations[i],
          path_translations,
          violations,
        );
        if (element_translations != null) {
          ProductOptionGroupTranslation.fromWire(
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
      return BoundaryErr<ProductOptionGroup>(
        targetType: 'ProductOptionGroup',
        violations: violations,
      );
    }
    return BoundaryOk<ProductOptionGroup>(
      ProductOptionGroup.fromTrusted(
        code: _code!,
        createdAt: _createdAt!,
        customFields: _customFields,
        id: _id!,
        languageCode: _languageCode!,
        name: _name!,
        options: _options!,
        translations: _translations!,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ProductOptionGroup',
      );
    }
    final map = <String, Object?>{};
    map['code'] = this.code;
    map['createdAt'] = this.createdAt.toIso8601String();
    final _customFields = this.customFields;
    if (_customFields != null) {
      map['customFields'] = _customFields;
    }
    map['id'] = this.id;
    map['languageCode'] = this.languageCode.name;
    map['name'] = this.name;
    map['options'] = this.options
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['translations'] = this.translations
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<ProductOptionGroup> fromJson(
    Map<String, dynamic> json,
  ) {
    return ProductOptionGroup.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ProductOptionGroup].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ProductOptionGroup, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      codePointer => ZorphyLens<ProductOptionGroup, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as String),
      ),
      createdAtPointer => ZorphyLens<ProductOptionGroup, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      customFieldsPointer => ZorphyLens<ProductOptionGroup, Object?>(
        path: customFieldsPointer,
        get: (root) => root.customFields,
        set: (root, value) => root.copyWith(customFields: value),
      ),
      idPointer => ZorphyLens<ProductOptionGroup, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      languageCodePointer => ZorphyLens<ProductOptionGroup, Object?>(
        path: languageCodePointer,
        get: (root) => root.languageCode,
        set: (root, value) =>
            root.copyWith(languageCode: value as LanguageCode),
      ),
      namePointer => ZorphyLens<ProductOptionGroup, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      optionsPointer => ZorphyLens<ProductOptionGroup, Object?>(
        path: optionsPointer,
        get: (root) => root.options,
        set: (root, value) =>
            root.copyWith(options: value as List<ProductOption>),
      ),
      translationsPointer => ZorphyLens<ProductOptionGroup, Object?>(
        path: translationsPointer,
        get: (root) => root.translations,
        set: (root, value) => root.copyWith(
          translations: value as List<ProductOptionGroupTranslation>,
        ),
      ),
      updatedAtPointer => ZorphyLens<ProductOptionGroup, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class ProductOptionGroupCopyWith {
  ProductOptionGroup call({
    String? code,
    DateTime? createdAt,
    Object? customFields = _sentinel,
    String? id,
    LanguageCode? languageCode,
    String? name,
    List<ProductOption>? options,
    List<ProductOptionGroupTranslation>? translations,
    DateTime? updatedAt,
  });
}

final class _ProductOptionGroupCopyWith implements ProductOptionGroupCopyWith {
  const _ProductOptionGroupCopyWith(this._value);

  final ProductOptionGroup _value;

  @override
  ProductOptionGroup call({
    Object? code,
    Object? createdAt,
    Object? customFields = _sentinel,
    Object? id,
    Object? languageCode,
    Object? name,
    Object? options,
    Object? translations,
    Object? updatedAt,
  }) {
    _value;
    return ProductOptionGroup.fromTrusted(
      code: code == null ? _value.code : code as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      customFields: _zorphyCopyWithIdentical(customFields, _sentinel)
          ? _value.customFields
          : customFields,
      id: id == null ? _value.id : id as String,
      languageCode: languageCode == null
          ? _value.languageCode
          : languageCode as LanguageCode,
      name: name == null ? _value.name : name as String,
      options: options == null
          ? _value.options
          : options as List<ProductOption>,
      translations: translations == null
          ? _value.translations
          : translations as List<ProductOptionGroupTranslation>,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

final class ProductOptionGroupPatch implements ZorphyPatch<ProductOptionGroup> {
  ProductOptionGroupPatch({
    PatchValue<String> code = const PatchValue.unchanged(),
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<Object?> customFields = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<LanguageCode> languageCode = const PatchValue.unchanged(),
    PatchValue<String> name = const PatchValue.unchanged(),
    PatchValue<List<ProductOption>> options = const PatchValue.unchanged(),
    PatchValue<List<ProductOptionGroupTranslation>> translations =
        const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
  }) : code = code,
       createdAt = createdAt,
       customFields = customFields,
       id = id,
       languageCode = languageCode,
       name = name,
       options = options,
       translations = translations,
       updatedAt = updatedAt;

  final PatchValue<String> code;

  final PatchValue<DateTime> createdAt;

  final PatchValue<Object?> customFields;

  final PatchValue<String> id;

  final PatchValue<LanguageCode> languageCode;

  final PatchValue<String> name;

  final PatchValue<List<ProductOption>> options;

  final PatchValue<List<ProductOptionGroupTranslation>> translations;

  final PatchValue<DateTime> updatedAt;

  ProductOptionGroupPatch withCode(String value) {
    return ProductOptionGroupPatch(
      code: PatchValue.set(value),
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      options: this.options,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ProductOptionGroupPatch withCreatedAt(DateTime value) {
    return ProductOptionGroupPatch(
      code: this.code,
      createdAt: PatchValue.set(value),
      customFields: this.customFields,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      options: this.options,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ProductOptionGroupPatch withCustomFields(Object? value) {
    return ProductOptionGroupPatch(
      code: this.code,
      createdAt: this.createdAt,
      customFields: PatchValue.set(value),
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      options: this.options,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ProductOptionGroupPatch withId(String value) {
    return ProductOptionGroupPatch(
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: PatchValue.set(value),
      languageCode: this.languageCode,
      name: this.name,
      options: this.options,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ProductOptionGroupPatch withLanguageCode(LanguageCode value) {
    return ProductOptionGroupPatch(
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: this.id,
      languageCode: PatchValue.set(value),
      name: this.name,
      options: this.options,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ProductOptionGroupPatch withName(String value) {
    return ProductOptionGroupPatch(
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: this.id,
      languageCode: this.languageCode,
      name: PatchValue.set(value),
      options: this.options,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ProductOptionGroupPatch withOptions(List<ProductOption> value) {
    return ProductOptionGroupPatch(
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      options: PatchValue.set(value),
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ProductOptionGroupPatch withTranslations(
    List<ProductOptionGroupTranslation> value,
  ) {
    return ProductOptionGroupPatch(
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      options: this.options,
      translations: PatchValue.set(value),
      updatedAt: this.updatedAt,
    );
  }

  ProductOptionGroupPatch withUpdatedAt(DateTime value) {
    return ProductOptionGroupPatch(
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      options: this.options,
      translations: this.translations,
      updatedAt: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return code.isUnchanged &&
        createdAt.isUnchanged &&
        customFields.isUnchanged &&
        id.isUnchanged &&
        languageCode.isUnchanged &&
        name.isUnchanged &&
        options.isUnchanged &&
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
            ? ProductOptionGroup.codePointer
            : '${ProductOptionGroup.codePointer}$pointer',
      );
    }
    for (final pointer in this.createdAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductOptionGroup.createdAtPointer
            : '${ProductOptionGroup.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.customFields.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductOptionGroup.customFieldsPointer
            : '${ProductOptionGroup.customFieldsPointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductOptionGroup.idPointer
            : '${ProductOptionGroup.idPointer}$pointer',
      );
    }
    for (final pointer in this.languageCode.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductOptionGroup.languageCodePointer
            : '${ProductOptionGroup.languageCodePointer}$pointer',
      );
    }
    for (final pointer in this.name.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductOptionGroup.namePointer
            : '${ProductOptionGroup.namePointer}$pointer',
      );
    }
    for (final pointer in this.options.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductOptionGroup.optionsPointer
            : '${ProductOptionGroup.optionsPointer}$pointer',
      );
    }
    for (final pointer in this.translations.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductOptionGroup.translationsPointer
            : '${ProductOptionGroup.translationsPointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductOptionGroup.updatedAtPointer
            : '${ProductOptionGroup.updatedAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  ProductOptionGroup apply(covariant ProductOptionGroup target) {
    if (isEmpty) return target;
    return target.copyWith(
      code: this.code.isUnchanged ? target.code : this.code.valueOrNull,
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
      customFields: this.customFields.isUnchanged
          ? target.customFields
          : this.customFields.valueOrNull,
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      languageCode: this.languageCode.isUnchanged
          ? target.languageCode
          : this.languageCode.valueOrNull,
      name: this.name.isUnchanged ? target.name : this.name.valueOrNull,
      options: this.options.isUnchanged
          ? target.options
          : this.options.isDelta
          ? this.options.deltaOrNull!.apply(target.options)
          : this.options.valueOrNull,
      translations: this.translations.isUnchanged
          ? target.translations
          : this.translations.isDelta
          ? this.translations.deltaOrNull!.apply(target.translations)
          : this.translations.valueOrNull,
      updatedAt: this.updatedAt.isUnchanged
          ? target.updatedAt
          : this.updatedAt.valueOrNull,
    );
  }

  @override
  ProductOptionGroupPatch compose(ZorphyPatch<ProductOptionGroup> next) {
    if (next.isEmpty) return this;
    if (next is! ProductOptionGroupPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'ProductOptionGroupPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return ProductOptionGroupPatch(
      code: next.code.isUnchanged ? this.code : next.code,
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      customFields: next.customFields.isUnchanged
          ? this.customFields
          : next.customFields,
      id: next.id.isUnchanged ? this.id : next.id,
      languageCode: next.languageCode.isUnchanged
          ? this.languageCode
          : next.languageCode,
      name: next.name.isUnchanged ? this.name : next.name,
      options: next.options.isUnchanged
          ? this.options
          : next.options.isSet
          ? next.options
          : this.options.isUnchanged
          ? next.options
          : this.options.isDelta
          ? PatchValue.delta(
              this.options.deltaOrNull!.compose(next.options.deltaOrNull!),
            )
          : PatchValue.set(
              next.options.deltaOrNull!.apply(this.options.valueOrNull!),
            ),
      translations: next.translations.isUnchanged
          ? this.translations
          : next.translations.isSet
          ? next.translations
          : this.translations.isUnchanged
          ? next.translations
          : this.translations.isDelta
          ? PatchValue.delta(
              this.translations.deltaOrNull!.compose(
                next.translations.deltaOrNull!,
              ),
            )
          : PatchValue.set(
              next.translations.deltaOrNull!.apply(
                this.translations.valueOrNull!,
              ),
            ),
      updatedAt: next.updatedAt.isUnchanged ? this.updatedAt : next.updatedAt,
    );
  }

  @override
  ProductOptionGroupPatch invert(ProductOptionGroup before) {
    return ProductOptionGroupPatch(
      code: this.code.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.code),
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
      customFields: this.customFields.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.customFields),
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      languageCode: this.languageCode.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.languageCode),
      name: this.name.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.name),
      options: this.options.isUnchanged
          ? const PatchValue.unchanged()
          : this.options.isDelta
          ? PatchValue.delta(this.options.deltaOrNull!.invert(before.options))
          : PatchValue.set(before.options),
      translations: this.translations.isUnchanged
          ? const PatchValue.unchanged()
          : this.translations.isDelta
          ? PatchValue.delta(
              this.translations.deltaOrNull!.invert(before.translations),
            )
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
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.languageCode.isSet)
      wire['languageCode'] = this.languageCode.valueOrNull == null
          ? null
          : EnumName(this.languageCode.valueOrNull!).name;
    if (this.name.isSet) wire['name'] = this.name.valueOrNull;
    if (this.options.isSet)
      wire['options'] = this.options.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.options.isDelta)
      wire['options'] =
          (this.options.deltaOrNull! as ListPatchDelta<ProductOption>)
              .mapElements((element) => element.toWire())
              .toWire();
    if (this.translations.isSet)
      wire['translations'] = this.translations.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.translations.isDelta)
      wire['translations'] =
          (this.translations.deltaOrNull!
                  as ListPatchDelta<ProductOptionGroupTranslation>)
              .mapElements((element) => element.toWire())
              .toWire();
    if (this.updatedAt.isSet)
      wire['updatedAt'] = this.updatedAt.valueOrNull?.toIso8601String();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'ProductOptionGroup',
      'patchKind': 'ProductOptionGroup',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static ProductOptionGroupPatch diff(
    ProductOptionGroup previous,
    ProductOptionGroup next,
  ) {
    if (identical(previous, next)) return ProductOptionGroupPatch();
    final patch_code = previous.code != next.code
        ? PatchValue<String>.set(next.code)
        : const PatchValue<String>.unchanged();
    final patch_createdAt = previous.createdAt != next.createdAt
        ? PatchValue<DateTime>.set(next.createdAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_customFields = previous.customFields != next.customFields
        ? PatchValue<Object?>.set(next.customFields)
        : const PatchValue<Object?>.unchanged();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_languageCode = previous.languageCode != next.languageCode
        ? PatchValue<LanguageCode>.set(next.languageCode)
        : const PatchValue<LanguageCode>.unchanged();
    final patch_name = previous.name != next.name
        ? PatchValue<String>.set(next.name)
        : const PatchValue<String>.unchanged();
    final patch_options =
        !zorphyCollectionEquals(previous.options, next.options)
        ? PatchValue<List<ProductOption>>.delta(
            ListPatchDelta.diffKeyed(
              previous.options,
              next.options,
              keyOf: (element) => element.principalKey,
            ),
          )
        : const PatchValue<List<ProductOption>>.unchanged();
    final patch_translations =
        !zorphyCollectionEquals(previous.translations, next.translations)
        ? PatchValue<List<ProductOptionGroupTranslation>>.delta(
            ListPatchDelta.diffKeyed(
              previous.translations,
              next.translations,
              keyOf: (element) => element.principalKey,
            ),
          )
        : const PatchValue<List<ProductOptionGroupTranslation>>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    return ProductOptionGroupPatch(
      code: patch_code,
      createdAt: patch_createdAt,
      customFields: patch_customFields,
      id: patch_id,
      languageCode: patch_languageCode,
      name: patch_name,
      options: patch_options,
      translations: patch_translations,
      updatedAt: patch_updatedAt,
    );
  }

  static ZorphyBoundaryResult<ProductOptionGroupPatch> fromWire(
    Map<String, Object?> raw,
  ) {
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
    PatchValue<List<ProductOption>>? optionsValue;
    if (ops != null && ops.containsKey('options')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['options'],
        '$prefix/options',
        violations,
      );
      optionsValue = (() {
        if (rawValue is List) {
          final decoded = ZorphyPatchWire.listValue<ProductOption>(
            rawValue,
            '$prefix/options',
            violations,
            (element, elementPath, violations) => (() {
              final map = ZorphyPatchWire.asObject(
                element,
                elementPath,
                violations,
              );
              return map == null
                  ? null
                  : ProductOption.fromWire(map).fold<ProductOption?>(
                      (decoded) => decoded,
                      (error) {
                        violations.addAll(
                          ZorphyPatchWire.prefix(error.violations, elementPath),
                        );
                        return null;
                      },
                    );
            })(),
          );
          return decoded == null
              ? null
              : PatchValue<List<ProductOption>>.set(decoded);
        }
        if (rawValue is Map) {
          final decoded = ZorphyPatchWire.listDelta<ProductOption>(
            rawValue,
            '$prefix/options',
            violations,
            (element, elementPath, violations) => (() {
              final map = ZorphyPatchWire.asObject(
                element,
                elementPath,
                violations,
              );
              return map == null
                  ? null
                  : ProductOption.fromWire(map).fold<ProductOption?>(
                      (decoded) => decoded,
                      (error) {
                        violations.addAll(
                          ZorphyPatchWire.prefix(error.violations, elementPath),
                        );
                        return null;
                      },
                    );
            })(),
          );
          return decoded == null
              ? null
              : PatchValue<List<ProductOption>>.delta(decoded);
        }
        violations.add(
          FieldViolation(
            path: '$prefix/options',
            expected: 'List<Object?> or a list delta',
            actual: ZorphyPatchWire.describe(rawValue),
          ),
        );
        return null;
      })();
    }
    PatchValue<List<ProductOptionGroupTranslation>>? translationsValue;
    if (ops != null && ops.containsKey('translations')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['translations'],
        '$prefix/translations',
        violations,
      );
      translationsValue = (() {
        if (rawValue is List) {
          final decoded =
              ZorphyPatchWire.listValue<ProductOptionGroupTranslation>(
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
                      : ProductOptionGroupTranslation.fromWire(map)
                            .fold<ProductOptionGroupTranslation?>(
                              (decoded) => decoded,
                              (error) {
                                violations.addAll(
                                  ZorphyPatchWire.prefix(
                                    error.violations,
                                    elementPath,
                                  ),
                                );
                                return null;
                              },
                            );
                })(),
              );
          return decoded == null
              ? null
              : PatchValue<List<ProductOptionGroupTranslation>>.set(decoded);
        }
        if (rawValue is Map) {
          final decoded =
              ZorphyPatchWire.listDelta<ProductOptionGroupTranslation>(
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
                      : ProductOptionGroupTranslation.fromWire(map)
                            .fold<ProductOptionGroupTranslation?>(
                              (decoded) => decoded,
                              (error) {
                                violations.addAll(
                                  ZorphyPatchWire.prefix(
                                    error.violations,
                                    elementPath,
                                  ),
                                );
                                return null;
                              },
                            );
                })(),
              );
          return decoded == null
              ? null
              : PatchValue<List<ProductOptionGroupTranslation>>.delta(decoded);
        }
        violations.add(
          FieldViolation(
            path: '$prefix/translations',
            expected: 'List<Object?> or a list delta',
            actual: ZorphyPatchWire.describe(rawValue),
          ),
        );
        return null;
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
      return BoundaryErr<ProductOptionGroupPatch>(
        targetType: 'ProductOptionGroupPatch',
        violations: violations,
      );
    }
    return BoundaryOk<ProductOptionGroupPatch>(
      ProductOptionGroupPatch(
        code: codeValue ?? const PatchValue<String>.unchanged(),
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        customFields:
            customFieldsValue ?? const PatchValue<Object?>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        languageCode:
            languageCodeValue ?? const PatchValue<LanguageCode>.unchanged(),
        name: nameValue ?? const PatchValue<String>.unchanged(),
        options:
            optionsValue ?? const PatchValue<List<ProductOption>>.unchanged(),
        translations:
            translationsValue ??
            const PatchValue<List<ProductOptionGroupTranslation>>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
      ),
    );
  }
}

class ProductOptionGroupMockData {
  ProductOptionGroupMockData._();

  static ProductOptionGroup single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ProductOptionGroupMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ProductOptionGroup.fromTrusted(
      code: 'code-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      id: 'id-${seed}',
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      name: 'name-${seed}',
      options: [
        ?ProductOptionMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      translations: [
        ?ProductOptionGroupTranslationMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static ProductOptionGroup? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ProductOptionGroup> list({int count = 10}) {
    return List<ProductOptionGroup>.generate(
      count,
      (index) => single(seed: index),
    );
  }

  static ProductOptionGroupPatch samplePatch() {
    var patch = ProductOptionGroupPatch();
    patch = patch.withCode('code-${0}');
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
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

class ProductOptionGroupWireFixtures {
  ProductOptionGroupWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ProductOptionGroupMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('code'));
    maps.add(Map<String, Object?>.of(base)..['code'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('languageCode'));
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('options'));
    maps.add(Map<String, Object?>.of(base)..['options'] = 'not-a-list');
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

/// Typed lenses over [ProductOptionGroup] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ProductOptionGroup.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ProductOptionGroupLenses {
  const ProductOptionGroupLenses();

  ZorphyLens<ProductOptionGroup, String> get code =>
      const ZorphyLens<ProductOptionGroup, String>(
        path: ProductOptionGroup.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(ProductOptionGroup root) => root.code;

  static ProductOptionGroup _setCode(ProductOptionGroup root, String value) =>
      root.copyWith(code: value);

  ZorphyLens<ProductOptionGroup, DateTime> get createdAt =>
      const ZorphyLens<ProductOptionGroup, DateTime>(
        path: ProductOptionGroup.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(ProductOptionGroup root) => root.createdAt;

  static ProductOptionGroup _setCreatedAt(
    ProductOptionGroup root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<ProductOptionGroup, Object?> get customFields =>
      const ZorphyLens<ProductOptionGroup, Object?>(
        path: ProductOptionGroup.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static Object? _getCustomFields(ProductOptionGroup root) => root.customFields;

  static ProductOptionGroup _setCustomFields(
    ProductOptionGroup root,
    Object? value,
  ) => root.copyWith(customFields: value);

  ZorphyLens<ProductOptionGroup, String> get id =>
      const ZorphyLens<ProductOptionGroup, String>(
        path: ProductOptionGroup.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(ProductOptionGroup root) => root.id;

  static ProductOptionGroup _setId(ProductOptionGroup root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<ProductOptionGroup, LanguageCode> get languageCode =>
      const ZorphyLens<ProductOptionGroup, LanguageCode>(
        path: ProductOptionGroup.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(ProductOptionGroup root) =>
      root.languageCode;

  static ProductOptionGroup _setLanguageCode(
    ProductOptionGroup root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<ProductOptionGroup, String> get name =>
      const ZorphyLens<ProductOptionGroup, String>(
        path: ProductOptionGroup.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(ProductOptionGroup root) => root.name;

  static ProductOptionGroup _setName(ProductOptionGroup root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<ProductOptionGroup, List<ProductOption>> get options =>
      const ZorphyLens<ProductOptionGroup, List<ProductOption>>(
        path: ProductOptionGroup.optionsPointer,
        get: _getOptions,
        set: _setOptions,
      );

  static List<ProductOption> _getOptions(ProductOptionGroup root) =>
      root.options;

  static ProductOptionGroup _setOptions(
    ProductOptionGroup root,
    List<ProductOption> value,
  ) => root.copyWith(options: value);

  ZorphyLens<ProductOptionGroup, List<ProductOptionGroupTranslation>>
  get translations =>
      const ZorphyLens<ProductOptionGroup, List<ProductOptionGroupTranslation>>(
        path: ProductOptionGroup.translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static List<ProductOptionGroupTranslation> _getTranslations(
    ProductOptionGroup root,
  ) => root.translations;

  static ProductOptionGroup _setTranslations(
    ProductOptionGroup root,
    List<ProductOptionGroupTranslation> value,
  ) => root.copyWith(translations: value);

  ZorphyLens<ProductOptionGroup, DateTime> get updatedAt =>
      const ZorphyLens<ProductOptionGroup, DateTime>(
        path: ProductOptionGroup.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(ProductOptionGroup root) => root.updatedAt;

  static ProductOptionGroup _setUpdatedAt(
    ProductOptionGroup root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [ProductOptionGroup] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ProductOptionGroupFields.all`.
abstract final class ProductOptionGroupFields {
  static const ZorphyField<ProductOptionGroup, String> code =
      ZorphyField<ProductOptionGroup, String>(
        name: 'code',
        jsonKey: 'code',
        pointer: ProductOptionGroup.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static const ZorphyField<ProductOptionGroup, DateTime> createdAt =
      ZorphyField<ProductOptionGroup, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: ProductOptionGroup.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<ProductOptionGroup, Object?> customFields =
      ZorphyField<ProductOptionGroup, Object?>(
        name: 'customFields',
        jsonKey: 'customFields',
        pointer: ProductOptionGroup.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static const ZorphyField<ProductOptionGroup, String> id =
      ZorphyField<ProductOptionGroup, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: ProductOptionGroup.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<ProductOptionGroup, LanguageCode> languageCode =
      ZorphyField<ProductOptionGroup, LanguageCode>(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer: ProductOptionGroup.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static const ZorphyField<ProductOptionGroup, String> name =
      ZorphyField<ProductOptionGroup, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: ProductOptionGroup.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<ProductOptionGroup, List<ProductOption>> options =
      ZorphyField<ProductOptionGroup, List<ProductOption>>(
        name: 'options',
        jsonKey: 'options',
        pointer: ProductOptionGroup.optionsPointer,
        get: _getOptions,
        set: _setOptions,
      );

  static const ZorphyField<
    ProductOptionGroup,
    List<ProductOptionGroupTranslation>
  >
  translations =
      ZorphyField<ProductOptionGroup, List<ProductOptionGroupTranslation>>(
        name: 'translations',
        jsonKey: 'translations',
        pointer: ProductOptionGroup.translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static const ZorphyField<ProductOptionGroup, DateTime> updatedAt =
      ZorphyField<ProductOptionGroup, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: ProductOptionGroup.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<ProductOptionGroup, Object?>> all =
      List.unmodifiable([
        code.asObject,
        createdAt.asObject,
        customFields.asObject,
        id.asObject,
        languageCode.asObject,
        name.asObject,
        options.asObject,
        translations.asObject,
        updatedAt.asObject,
      ]);

  static String _getCode(ProductOptionGroup root) => root.code;

  static ProductOptionGroup _setCode(ProductOptionGroup root, String value) =>
      root.copyWith(code: value);

  static DateTime _getCreatedAt(ProductOptionGroup root) => root.createdAt;

  static ProductOptionGroup _setCreatedAt(
    ProductOptionGroup root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static Object? _getCustomFields(ProductOptionGroup root) => root.customFields;

  static ProductOptionGroup _setCustomFields(
    ProductOptionGroup root,
    Object? value,
  ) => root.copyWith(customFields: value);

  static String _getId(ProductOptionGroup root) => root.id;

  static ProductOptionGroup _setId(ProductOptionGroup root, String value) =>
      root.copyWith(id: value);

  static LanguageCode _getLanguageCode(ProductOptionGroup root) =>
      root.languageCode;

  static ProductOptionGroup _setLanguageCode(
    ProductOptionGroup root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static String _getName(ProductOptionGroup root) => root.name;

  static ProductOptionGroup _setName(ProductOptionGroup root, String value) =>
      root.copyWith(name: value);

  static List<ProductOption> _getOptions(ProductOptionGroup root) =>
      root.options;

  static ProductOptionGroup _setOptions(
    ProductOptionGroup root,
    List<ProductOption> value,
  ) => root.copyWith(options: value);

  static List<ProductOptionGroupTranslation> _getTranslations(
    ProductOptionGroup root,
  ) => root.translations;

  static ProductOptionGroup _setTranslations(
    ProductOptionGroup root,
    List<ProductOptionGroupTranslation> value,
  ) => root.copyWith(translations: value);

  static DateTime _getUpdatedAt(ProductOptionGroup root) => root.updatedAt;

  static ProductOptionGroup _setUpdatedAt(
    ProductOptionGroup root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// The reflection-free descriptor for [ProductOptionGroup] (issue #251).
final class _ProductOptionGroupDescriptor
    implements
        ZorphySingleKeyDescriptor<ProductOptionGroup>,
        ZorphyPatchWireDecodable<ProductOptionGroup>,
        ZorphyKeyMapDigestible<ProductOptionGroup>,
        ZorphySingleKeyDigestible<ProductOptionGroup> {
  const _ProductOptionGroupDescriptor._();

  String get typeName {
    return 'ProductOptionGroup';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<Field<ProductOptionGroup, Object?>> get principalKeyFields {
    return [
      Field<ProductOptionGroup, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  Field<ProductOptionGroup, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(ProductOptionGroup entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(ProductOptionGroup entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'ProductOptionGroup',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(ProductOptionGroup entity) {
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

  Object? keyComponent(ProductOptionGroup entity, String field) {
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
          path: ProductOptionGroup.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'ProductOptionGroup',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<Field<ProductOptionGroup, Object?>> get fields {
    return [
      Field<ProductOptionGroup, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      Field<ProductOptionGroup, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      Field<ProductOptionGroup, Object?>(
        'customFields',
        (entity) => entity.customFields,
        (entity, value) => entity.copyWith(customFields: value),
      ),
      Field<ProductOptionGroup, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      Field<ProductOptionGroup, Object?>(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      Field<ProductOptionGroup, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      Field<ProductOptionGroup, Object?>(
        'options',
        (entity) => entity.options,
        (entity, value) =>
            entity.copyWith(options: value as List<ProductOption>),
      ),
      Field<ProductOptionGroup, Object?>(
        'translations',
        (entity) => entity.translations,
        (entity, value) => entity.copyWith(
          translations: value as List<ProductOptionGroupTranslation>,
        ),
      ),
      Field<ProductOptionGroup, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  List<ZorphyIndex<ProductOptionGroup>> get indexes {
    return const <ZorphyIndex<ProductOptionGroup>>[];
  }

  ZorphyPatch<ProductOptionGroup> diff(
    ProductOptionGroup previous,
    ProductOptionGroup next,
  ) {
    return ProductOptionGroupPatch.diff(previous, next);
  }

  ProductOptionGroup applyPatch(
    ProductOptionGroup entity,
    ZorphyPatch<ProductOptionGroup> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(ProductOptionGroup entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ProductOptionGroup> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ProductOptionGroup.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<ProductOptionGroup>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return ProductOptionGroupPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<ProductOptionGroup>>>(
          (value) => BoundaryOk<ZorphyPatch<ProductOptionGroup>>(value),
          (error) => BoundaryErr<ZorphyPatch<ProductOptionGroup>>(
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

  Object principalKeyOf(ProductOptionGroup entity) {
    return entity.id;
  }

  Field<ProductOptionGroup, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(
    ZorphyPatch<ProductOptionGroup> a,
    ZorphyPatch<ProductOptionGroup> b,
  ) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<ProductOptionGroup> composePatches(
    ZorphyPatch<ProductOptionGroup> base,
    ZorphyPatch<ProductOptionGroup> next,
  ) {
    return base.compose(next);
  }
}
