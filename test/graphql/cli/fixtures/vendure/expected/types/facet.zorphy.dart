// dart format width=80
part of 'facet.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class Facet
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  Facet.fromTrusted({
    this.valueList,
    required this.code,
    required this.createdAt,
    this.customFields,
    required this.id,
    required this.languageCode,
    required this.name,
    required List<FacetTranslation> translations,
    required this.updatedAt,
    required List<FacetValue> values,
  }) : translations = List<FacetTranslation>.unmodifiable(translations),
       values = List<FacetValue>.unmodifiable(values);

  final FacetValueList? valueList;

  final String code;

  final DateTime createdAt;

  final Object? customFields;

  final String id;

  final LanguageCode languageCode;

  final String name;

  final List<FacetTranslation> translations;

  final DateTime updatedAt;

  final List<FacetValue> values;

  static const FacetLenses lenses = FacetLenses();

  static const ZorphySingleKeyDescriptor<Facet> descriptor =
      _FacetDescriptor._();

  static const String valueListPointer = '/valueList';

  static const String codePointer = '/code';

  static const String createdAtPointer = '/createdAt';

  static const String customFieldsPointer = '/customFields';

  static const String idPointer = '/id';

  static const String languageCodePointer = '/languageCode';

  static const String namePointer = '/name';

  static const String translationsPointer = '/translations';

  static const String updatedAtPointer = '/updatedAt';

  static const String valuesPointer = '/values';

  FacetCopyWith get copyWith => _FacetCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Facet &&
        this.valueList == other.valueList &&
        this.code == other.code &&
        this.createdAt == other.createdAt &&
        this.customFields == other.customFields &&
        this.id == other.id &&
        this.languageCode == other.languageCode &&
        this.name == other.name &&
        ZorphyCollections.equals(this.translations, other.translations) &&
        this.updatedAt == other.updatedAt &&
        ZorphyCollections.equals(this.values, other.values);
  }

  @override
  int get hashCode => Object.hashAll([
    valueList,
    code,
    createdAt,
    customFields,
    id,
    languageCode,
    name,
    ZorphyCollections.hash(translations),
    updatedAt,
    ZorphyCollections.hash(values),
  ]);

  @override
  String toString() =>
      'Facet(valueList: ${valueList}, code: ${code}, createdAt: ${createdAt}, customFields: ${customFields}, id: ${id}, languageCode: ${languageCode}, name: ${name}, translations: ${translations}, updatedAt: ${updatedAt}, values: ${values})';

  String get principalKey => id;

  static ZorphyBoundaryResult<Facet> fromWire(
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
      return BoundaryErr<Facet>(
        targetType: 'Facet',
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
          'valueList',
          'code',
          'createdAt',
          'customFields',
          'id',
          'languageCode',
          'name',
          'translations',
          'updatedAt',
          'values',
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
    final Object? raw_valueList = rawMap['valueList'];
    FacetValueList? _valueList;
    if (raw_valueList != null) {
      final map_valueList = _boundaryObject(
        raw_valueList,
        valueListPointer,
        violations,
      );
      if (map_valueList != null) {
        FacetValueList.fromWire(
          map_valueList,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _valueList = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, valueListPointer),
          ),
        );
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
    final Object? raw_translations = rawMap['translations'];
    List<FacetTranslation>? _translations;
    final list_translations = _boundaryList(
      raw_translations,
      translationsPointer,
      violations,
    );
    if (list_translations != null) {
      final decoded_translations = <FacetTranslation>[];
      for (var i = 0; i < list_translations.length; i++) {
        final path_translations = translationsPointer + '[$i]';
        final element_translations = _boundaryObject(
          list_translations[i],
          path_translations,
          violations,
        );
        if (element_translations != null) {
          FacetTranslation.fromWire(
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
    final Object? raw_values = rawMap['values'];
    List<FacetValue>? _values;
    final list_values = _boundaryList(raw_values, valuesPointer, violations);
    if (list_values != null) {
      final decoded_values = <FacetValue>[];
      for (var i = 0; i < list_values.length; i++) {
        final path_values = valuesPointer + '[$i]';
        final element_values = _boundaryObject(
          list_values[i],
          path_values,
          violations,
        );
        if (element_values != null) {
          FacetValue.fromWire(
            element_values,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_values.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_values),
            ),
          );
        }
      }
      _values = decoded_values;
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<Facet>(targetType: 'Facet', violations: violations);
    }
    return BoundaryOk<Facet>(
      Facet.fromTrusted(
        valueList: _valueList,
        code: _code!,
        createdAt: _createdAt!,
        customFields: _customFields,
        id: _id!,
        languageCode: _languageCode!,
        name: _name!,
        translations: _translations!,
        updatedAt: _updatedAt!,
        values: _values!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding Facet',
      );
    }
    final map = <String, Object?>{};
    final _valueList = this.valueList;
    if (_valueList != null) {
      map['valueList'] = _valueList.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    map['code'] = this.code;
    map['createdAt'] = this.createdAt.toIso8601String();
    final _customFields = this.customFields;
    if (_customFields != null) {
      map['customFields'] = _customFields;
    }
    map['id'] = this.id;
    map['languageCode'] = this.languageCode.name;
    map['name'] = this.name;
    map['translations'] = this.translations
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    map['values'] = this.values
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    return map;
  }

  static ZorphyBoundaryResult<Facet> fromJson(Map<String, dynamic> json) {
    return Facet.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [Facet].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<Facet, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      valueListPointer => ZorphyLens<Facet, Object?>(
        path: valueListPointer,
        get: (root) => root.valueList,
        set: (root, value) =>
            root.copyWith(valueList: value as FacetValueList?),
      ),
      codePointer => ZorphyLens<Facet, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as String),
      ),
      createdAtPointer => ZorphyLens<Facet, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      customFieldsPointer => ZorphyLens<Facet, Object?>(
        path: customFieldsPointer,
        get: (root) => root.customFields,
        set: (root, value) => root.copyWith(customFields: value),
      ),
      idPointer => ZorphyLens<Facet, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      languageCodePointer => ZorphyLens<Facet, Object?>(
        path: languageCodePointer,
        get: (root) => root.languageCode,
        set: (root, value) =>
            root.copyWith(languageCode: value as LanguageCode),
      ),
      namePointer => ZorphyLens<Facet, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      translationsPointer => ZorphyLens<Facet, Object?>(
        path: translationsPointer,
        get: (root) => root.translations,
        set: (root, value) =>
            root.copyWith(translations: value as List<FacetTranslation>),
      ),
      updatedAtPointer => ZorphyLens<Facet, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      valuesPointer => ZorphyLens<Facet, Object?>(
        path: valuesPointer,
        get: (root) => root.values,
        set: (root, value) => root.copyWith(values: value as List<FacetValue>),
      ),
      _ => null,
    };
  }
}

abstract interface class FacetCopyWith {
  Facet call({
    Object? valueList = _sentinel,
    String? code,
    DateTime? createdAt,
    Object? customFields = _sentinel,
    String? id,
    LanguageCode? languageCode,
    String? name,
    List<FacetTranslation>? translations,
    DateTime? updatedAt,
    List<FacetValue>? values,
  });
}

final class _FacetCopyWith implements FacetCopyWith {
  const _FacetCopyWith(this._value);

  final Facet _value;

  @override
  Facet call({
    Object? valueList = _sentinel,
    Object? code,
    Object? createdAt,
    Object? customFields = _sentinel,
    Object? id,
    Object? languageCode,
    Object? name,
    Object? translations,
    Object? updatedAt,
    Object? values,
  }) {
    _value;
    return Facet.fromTrusted(
      valueList: _zorphyCopyWithIdentical(valueList, _sentinel)
          ? _value.valueList
          : valueList as FacetValueList?,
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
      translations: translations == null
          ? _value.translations
          : translations as List<FacetTranslation>,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
      values: values == null ? _value.values : values as List<FacetValue>,
    );
  }
}

final class FacetPatch implements ZorphyPatch<Facet> {
  FacetPatch({
    PatchValue<FacetValueList?> valueList = const PatchValue.unchanged(),
    PatchValue<String> code = const PatchValue.unchanged(),
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<Object?> customFields = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<LanguageCode> languageCode = const PatchValue.unchanged(),
    PatchValue<String> name = const PatchValue.unchanged(),
    PatchValue<List<FacetTranslation>> translations =
        const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
    PatchValue<List<FacetValue>> values = const PatchValue.unchanged(),
  }) : valueList = valueList,
       code = code,
       createdAt = createdAt,
       customFields = customFields,
       id = id,
       languageCode = languageCode,
       name = name,
       translations = translations,
       updatedAt = updatedAt,
       values = values;

  final PatchValue<FacetValueList?> valueList;

  final PatchValue<String> code;

  final PatchValue<DateTime> createdAt;

  final PatchValue<Object?> customFields;

  final PatchValue<String> id;

  final PatchValue<LanguageCode> languageCode;

  final PatchValue<String> name;

  final PatchValue<List<FacetTranslation>> translations;

  final PatchValue<DateTime> updatedAt;

  final PatchValue<List<FacetValue>> values;

  FacetPatch withValueList(FacetValueList? value) {
    return FacetPatch(
      valueList: PatchValue.set(value),
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      translations: this.translations,
      updatedAt: this.updatedAt,
      values: this.values,
    );
  }

  FacetPatch withCode(String value) {
    return FacetPatch(
      valueList: this.valueList,
      code: PatchValue.set(value),
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      translations: this.translations,
      updatedAt: this.updatedAt,
      values: this.values,
    );
  }

  FacetPatch withCreatedAt(DateTime value) {
    return FacetPatch(
      valueList: this.valueList,
      code: this.code,
      createdAt: PatchValue.set(value),
      customFields: this.customFields,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      translations: this.translations,
      updatedAt: this.updatedAt,
      values: this.values,
    );
  }

  FacetPatch withCustomFields(Object? value) {
    return FacetPatch(
      valueList: this.valueList,
      code: this.code,
      createdAt: this.createdAt,
      customFields: PatchValue.set(value),
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      translations: this.translations,
      updatedAt: this.updatedAt,
      values: this.values,
    );
  }

  FacetPatch withId(String value) {
    return FacetPatch(
      valueList: this.valueList,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: PatchValue.set(value),
      languageCode: this.languageCode,
      name: this.name,
      translations: this.translations,
      updatedAt: this.updatedAt,
      values: this.values,
    );
  }

  FacetPatch withLanguageCode(LanguageCode value) {
    return FacetPatch(
      valueList: this.valueList,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: this.id,
      languageCode: PatchValue.set(value),
      name: this.name,
      translations: this.translations,
      updatedAt: this.updatedAt,
      values: this.values,
    );
  }

  FacetPatch withName(String value) {
    return FacetPatch(
      valueList: this.valueList,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: this.id,
      languageCode: this.languageCode,
      name: PatchValue.set(value),
      translations: this.translations,
      updatedAt: this.updatedAt,
      values: this.values,
    );
  }

  FacetPatch withTranslations(List<FacetTranslation> value) {
    return FacetPatch(
      valueList: this.valueList,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      translations: PatchValue.set(value),
      updatedAt: this.updatedAt,
      values: this.values,
    );
  }

  FacetPatch withUpdatedAt(DateTime value) {
    return FacetPatch(
      valueList: this.valueList,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      translations: this.translations,
      updatedAt: PatchValue.set(value),
      values: this.values,
    );
  }

  FacetPatch withValues(List<FacetValue> value) {
    return FacetPatch(
      valueList: this.valueList,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      translations: this.translations,
      updatedAt: this.updatedAt,
      values: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return valueList.isUnchanged &&
        code.isUnchanged &&
        createdAt.isUnchanged &&
        customFields.isUnchanged &&
        id.isUnchanged &&
        languageCode.isUnchanged &&
        name.isUnchanged &&
        translations.isUnchanged &&
        updatedAt.isUnchanged &&
        values.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.valueList.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Facet.valueListPointer
            : '${Facet.valueListPointer}$pointer',
      );
    }
    for (final pointer in this.code.changedPaths) {
      paths.add(
        pointer.isEmpty ? Facet.codePointer : '${Facet.codePointer}$pointer',
      );
    }
    for (final pointer in this.createdAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Facet.createdAtPointer
            : '${Facet.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.customFields.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Facet.customFieldsPointer
            : '${Facet.customFieldsPointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty ? Facet.idPointer : '${Facet.idPointer}$pointer',
      );
    }
    for (final pointer in this.languageCode.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Facet.languageCodePointer
            : '${Facet.languageCodePointer}$pointer',
      );
    }
    for (final pointer in this.name.changedPaths) {
      paths.add(
        pointer.isEmpty ? Facet.namePointer : '${Facet.namePointer}$pointer',
      );
    }
    for (final pointer in this.translations.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Facet.translationsPointer
            : '${Facet.translationsPointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Facet.updatedAtPointer
            : '${Facet.updatedAtPointer}$pointer',
      );
    }
    for (final pointer in this.values.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Facet.valuesPointer
            : '${Facet.valuesPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  Facet apply(covariant Facet target) {
    if (isEmpty) return target;
    return target.copyWith(
      valueList: this.valueList.isUnchanged
          ? target.valueList
          : this.valueList.valueOrNull,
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
      translations: this.translations.isUnchanged
          ? target.translations
          : this.translations.isDelta
          ? this.translations.deltaOrNull!.apply(target.translations)
          : this.translations.valueOrNull,
      updatedAt: this.updatedAt.isUnchanged
          ? target.updatedAt
          : this.updatedAt.valueOrNull,
      values: this.values.isUnchanged
          ? target.values
          : this.values.isDelta
          ? this.values.deltaOrNull!.apply(target.values)
          : this.values.valueOrNull,
    );
  }

  @override
  FacetPatch compose(ZorphyPatch<Facet> next) {
    if (next.isEmpty) return this;
    if (next is! FacetPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'FacetPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return FacetPatch(
      valueList: next.valueList.isUnchanged ? this.valueList : next.valueList,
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
      values: next.values.isUnchanged
          ? this.values
          : next.values.isSet
          ? next.values
          : this.values.isUnchanged
          ? next.values
          : this.values.isDelta
          ? PatchValue.delta(
              this.values.deltaOrNull!.compose(next.values.deltaOrNull!),
            )
          : PatchValue.set(
              next.values.deltaOrNull!.apply(this.values.valueOrNull!),
            ),
    );
  }

  @override
  FacetPatch invert(Facet before) {
    return FacetPatch(
      valueList: this.valueList.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.valueList),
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
      values: this.values.isUnchanged
          ? const PatchValue.unchanged()
          : this.values.isDelta
          ? PatchValue.delta(this.values.deltaOrNull!.invert(before.values))
          : PatchValue.set(before.values),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.valueList.isSet)
      wire['valueList'] = this.valueList.valueOrNull?.toWire();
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
    if (this.translations.isSet)
      wire['translations'] = this.translations.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.translations.isDelta)
      wire['translations'] =
          (this.translations.deltaOrNull! as ListPatchDelta<FacetTranslation>)
              .mapElements((element) => element.toWire())
              .toWire();
    if (this.updatedAt.isSet)
      wire['updatedAt'] = this.updatedAt.valueOrNull?.toIso8601String();
    if (this.values.isSet)
      wire['values'] = this.values.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.values.isDelta)
      wire['values'] = (this.values.deltaOrNull! as ListPatchDelta<FacetValue>)
          .mapElements((element) => element.toWire())
          .toWire();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'Facet',
      'patchKind': 'Facet',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static FacetPatch diff(Facet previous, Facet next) {
    if (identical(previous, next)) return FacetPatch();
    final patch_valueList = previous.valueList != next.valueList
        ? PatchValue<FacetValueList?>.set(next.valueList)
        : const PatchValue<FacetValueList?>.unchanged();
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
    final patch_translations =
        !zorphyCollectionEquals(previous.translations, next.translations)
        ? PatchValue<List<FacetTranslation>>.delta(
            ListPatchDelta.diffKeyed(
              previous.translations,
              next.translations,
              keyOf: (element) => element.principalKey,
            ),
          )
        : const PatchValue<List<FacetTranslation>>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_values = !zorphyCollectionEquals(previous.values, next.values)
        ? PatchValue<List<FacetValue>>.delta(
            ListPatchDelta.diffKeyed(
              previous.values,
              next.values,
              keyOf: (element) => element.principalKey,
            ),
          )
        : const PatchValue<List<FacetValue>>.unchanged();
    return FacetPatch(
      valueList: patch_valueList,
      code: patch_code,
      createdAt: patch_createdAt,
      customFields: patch_customFields,
      id: patch_id,
      languageCode: patch_languageCode,
      name: patch_name,
      translations: patch_translations,
      updatedAt: patch_updatedAt,
      values: patch_values,
    );
  }

  static ZorphyBoundaryResult<FacetPatch> fromWire(Map<String, Object?> raw) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<FacetValueList?>? valueListValue;
    if (ops != null && ops.containsKey('valueList')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['valueList'],
        '$prefix/valueList',
        violations,
      );
      valueListValue = (() {
        if (rawValue == null) return PatchValue<FacetValueList?>.set(null);
        final valueListDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/valueList',
            violations,
          );
          return map == null
              ? null
              : FacetValueList.fromWire(map)
                    .fold<FacetValueList?>((decoded) => decoded, (error) {
                      violations.addAll(
                        ZorphyPatchWire.prefix(
                          error.violations,
                          '$prefix/valueList',
                        ),
                      );
                      return null;
                    });
        })();
        return valueListDecoded == null
            ? null
            : PatchValue<FacetValueList?>.set(valueListDecoded);
      })();
    }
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
    PatchValue<List<FacetTranslation>>? translationsValue;
    if (ops != null && ops.containsKey('translations')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['translations'],
        '$prefix/translations',
        violations,
      );
      translationsValue = (() {
        if (rawValue is List) {
          final decoded = ZorphyPatchWire.listValue<FacetTranslation>(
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
                  : FacetTranslation.fromWire(map).fold<FacetTranslation?>(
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
              : PatchValue<List<FacetTranslation>>.set(decoded);
        }
        if (rawValue is Map) {
          final decoded = ZorphyPatchWire.listDelta<FacetTranslation>(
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
                  : FacetTranslation.fromWire(map).fold<FacetTranslation?>(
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
              : PatchValue<List<FacetTranslation>>.delta(decoded);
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
    PatchValue<List<FacetValue>>? valuesValue;
    if (ops != null && ops.containsKey('values')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['values'],
        '$prefix/values',
        violations,
      );
      valuesValue = (() {
        if (rawValue is List) {
          final decoded = ZorphyPatchWire.listValue<FacetValue>(
            rawValue,
            '$prefix/values',
            violations,
            (element, elementPath, violations) => (() {
              final map = ZorphyPatchWire.asObject(
                element,
                elementPath,
                violations,
              );
              return map == null
                  ? null
                  : FacetValue.fromWire(map).fold<FacetValue?>(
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
              : PatchValue<List<FacetValue>>.set(decoded);
        }
        if (rawValue is Map) {
          final decoded = ZorphyPatchWire.listDelta<FacetValue>(
            rawValue,
            '$prefix/values',
            violations,
            (element, elementPath, violations) => (() {
              final map = ZorphyPatchWire.asObject(
                element,
                elementPath,
                violations,
              );
              return map == null
                  ? null
                  : FacetValue.fromWire(map).fold<FacetValue?>(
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
              : PatchValue<List<FacetValue>>.delta(decoded);
        }
        violations.add(
          FieldViolation(
            path: '$prefix/values',
            expected: 'List<Object?> or a list delta',
            actual: ZorphyPatchWire.describe(rawValue),
          ),
        );
        return null;
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<FacetPatch>(
        targetType: 'FacetPatch',
        violations: violations,
      );
    }
    return BoundaryOk<FacetPatch>(
      FacetPatch(
        valueList:
            valueListValue ?? const PatchValue<FacetValueList?>.unchanged(),
        code: codeValue ?? const PatchValue<String>.unchanged(),
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        customFields:
            customFieldsValue ?? const PatchValue<Object?>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        languageCode:
            languageCodeValue ?? const PatchValue<LanguageCode>.unchanged(),
        name: nameValue ?? const PatchValue<String>.unchanged(),
        translations:
            translationsValue ??
            const PatchValue<List<FacetTranslation>>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
        values: valuesValue ?? const PatchValue<List<FacetValue>>.unchanged(),
      ),
    );
  }
}

class FacetMockData {
  FacetMockData._();

  static Facet single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'FacetMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return Facet.fromTrusted(
      valueList: FacetValueListMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      code: 'code-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      id: 'id-${seed}',
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      name: 'name-${seed}',
      translations: [
        ?FacetTranslationMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      values: [?FacetValueMockData.maybeSingle(seed: seed, depth: depth + 1)],
    );
  }

  static Facet? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<Facet> list({int count = 10}) {
    return List<Facet>.generate(count, (index) => single(seed: index));
  }

  static FacetPatch samplePatch() {
    var patch = FacetPatch();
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

class FacetWireFixtures {
  FacetWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return FacetMockData.single(seed: seed).toWire();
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
    maps.add(Map<String, Object?>.of(base)..remove('translations'));
    maps.add(Map<String, Object?>.of(base)..['translations'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('values'));
    maps.add(Map<String, Object?>.of(base)..['values'] = 'not-a-list');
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

/// Typed lenses over [Facet] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `Facet.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class FacetLenses {
  const FacetLenses();

  ZorphyLens<Facet, FacetValueList?> get valueList =>
      const ZorphyLens<Facet, FacetValueList?>(
        path: Facet.valueListPointer,
        get: _getValueList,
        set: _setValueList,
      );

  static FacetValueList? _getValueList(Facet root) => root.valueList;

  static Facet _setValueList(Facet root, FacetValueList? value) =>
      root.copyWith(valueList: value);

  ZorphyLens<Facet, String> get code => const ZorphyLens<Facet, String>(
    path: Facet.codePointer,
    get: _getCode,
    set: _setCode,
  );

  static String _getCode(Facet root) => root.code;

  static Facet _setCode(Facet root, String value) => root.copyWith(code: value);

  ZorphyLens<Facet, DateTime> get createdAt =>
      const ZorphyLens<Facet, DateTime>(
        path: Facet.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(Facet root) => root.createdAt;

  static Facet _setCreatedAt(Facet root, DateTime value) =>
      root.copyWith(createdAt: value);

  ZorphyLens<Facet, Object?> get customFields =>
      const ZorphyLens<Facet, Object?>(
        path: Facet.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static Object? _getCustomFields(Facet root) => root.customFields;

  static Facet _setCustomFields(Facet root, Object? value) =>
      root.copyWith(customFields: value);

  ZorphyLens<Facet, String> get id => const ZorphyLens<Facet, String>(
    path: Facet.idPointer,
    get: _getId,
    set: _setId,
  );

  static String _getId(Facet root) => root.id;

  static Facet _setId(Facet root, String value) => root.copyWith(id: value);

  ZorphyLens<Facet, LanguageCode> get languageCode =>
      const ZorphyLens<Facet, LanguageCode>(
        path: Facet.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(Facet root) => root.languageCode;

  static Facet _setLanguageCode(Facet root, LanguageCode value) =>
      root.copyWith(languageCode: value);

  ZorphyLens<Facet, String> get name => const ZorphyLens<Facet, String>(
    path: Facet.namePointer,
    get: _getName,
    set: _setName,
  );

  static String _getName(Facet root) => root.name;

  static Facet _setName(Facet root, String value) => root.copyWith(name: value);

  ZorphyLens<Facet, List<FacetTranslation>> get translations =>
      const ZorphyLens<Facet, List<FacetTranslation>>(
        path: Facet.translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static List<FacetTranslation> _getTranslations(Facet root) =>
      root.translations;

  static Facet _setTranslations(Facet root, List<FacetTranslation> value) =>
      root.copyWith(translations: value);

  ZorphyLens<Facet, DateTime> get updatedAt =>
      const ZorphyLens<Facet, DateTime>(
        path: Facet.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(Facet root) => root.updatedAt;

  static Facet _setUpdatedAt(Facet root, DateTime value) =>
      root.copyWith(updatedAt: value);

  ZorphyLens<Facet, List<FacetValue>> get values =>
      const ZorphyLens<Facet, List<FacetValue>>(
        path: Facet.valuesPointer,
        get: _getValues,
        set: _setValues,
      );

  static List<FacetValue> _getValues(Facet root) => root.values;

  static Facet _setValues(Facet root, List<FacetValue> value) =>
      root.copyWith(values: value);
}

/// Typed field descriptors over [Facet] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `FacetFields.all`.
abstract final class FacetFields {
  static const ZorphyField<Facet, FacetValueList?> valueList =
      ZorphyField<Facet, FacetValueList?>(
        name: 'valueList',
        jsonKey: 'valueList',
        pointer: Facet.valueListPointer,
        get: _getValueList,
        set: _setValueList,
      );

  static const ZorphyField<Facet, String> code = ZorphyField<Facet, String>(
    name: 'code',
    jsonKey: 'code',
    pointer: Facet.codePointer,
    get: _getCode,
    set: _setCode,
  );

  static const ZorphyField<Facet, DateTime> createdAt =
      ZorphyField<Facet, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: Facet.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<Facet, Object?> customFields =
      ZorphyField<Facet, Object?>(
        name: 'customFields',
        jsonKey: 'customFields',
        pointer: Facet.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static const ZorphyField<Facet, String> id = ZorphyField<Facet, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: Facet.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<Facet, LanguageCode> languageCode =
      ZorphyField<Facet, LanguageCode>(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer: Facet.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static const ZorphyField<Facet, String> name = ZorphyField<Facet, String>(
    name: 'name',
    jsonKey: 'name',
    pointer: Facet.namePointer,
    get: _getName,
    set: _setName,
  );

  static const ZorphyField<Facet, List<FacetTranslation>> translations =
      ZorphyField<Facet, List<FacetTranslation>>(
        name: 'translations',
        jsonKey: 'translations',
        pointer: Facet.translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static const ZorphyField<Facet, DateTime> updatedAt =
      ZorphyField<Facet, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: Facet.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static const ZorphyField<Facet, List<FacetValue>> values =
      ZorphyField<Facet, List<FacetValue>>(
        name: 'values',
        jsonKey: 'values',
        pointer: Facet.valuesPointer,
        get: _getValues,
        set: _setValues,
      );

  static final List<ZorphyField<Facet, Object?>> all = List.unmodifiable([
    valueList.asObject,
    code.asObject,
    createdAt.asObject,
    customFields.asObject,
    id.asObject,
    languageCode.asObject,
    name.asObject,
    translations.asObject,
    updatedAt.asObject,
    values.asObject,
  ]);

  static FacetValueList? _getValueList(Facet root) => root.valueList;

  static Facet _setValueList(Facet root, FacetValueList? value) =>
      root.copyWith(valueList: value);

  static String _getCode(Facet root) => root.code;

  static Facet _setCode(Facet root, String value) => root.copyWith(code: value);

  static DateTime _getCreatedAt(Facet root) => root.createdAt;

  static Facet _setCreatedAt(Facet root, DateTime value) =>
      root.copyWith(createdAt: value);

  static Object? _getCustomFields(Facet root) => root.customFields;

  static Facet _setCustomFields(Facet root, Object? value) =>
      root.copyWith(customFields: value);

  static String _getId(Facet root) => root.id;

  static Facet _setId(Facet root, String value) => root.copyWith(id: value);

  static LanguageCode _getLanguageCode(Facet root) => root.languageCode;

  static Facet _setLanguageCode(Facet root, LanguageCode value) =>
      root.copyWith(languageCode: value);

  static String _getName(Facet root) => root.name;

  static Facet _setName(Facet root, String value) => root.copyWith(name: value);

  static List<FacetTranslation> _getTranslations(Facet root) =>
      root.translations;

  static Facet _setTranslations(Facet root, List<FacetTranslation> value) =>
      root.copyWith(translations: value);

  static DateTime _getUpdatedAt(Facet root) => root.updatedAt;

  static Facet _setUpdatedAt(Facet root, DateTime value) =>
      root.copyWith(updatedAt: value);

  static List<FacetValue> _getValues(Facet root) => root.values;

  static Facet _setValues(Facet root, List<FacetValue> value) =>
      root.copyWith(values: value);
}

/// The reflection-free descriptor for [Facet] (issue #251).
final class _FacetDescriptor
    implements
        ZorphySingleKeyDescriptor<Facet>,
        ZorphyPatchWireDecodable<Facet>,
        ZorphyKeyMapDigestible<Facet>,
        ZorphySingleKeyDigestible<Facet> {
  const _FacetDescriptor._();

  String get typeName {
    return 'Facet';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<Field<Facet, Object?>> get principalKeyFields {
    return [
      Field<Facet, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  Field<Facet, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(Facet entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(Facet entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'Facet',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(Facet entity) {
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

  Object? keyComponent(Facet entity, String field) {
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
          path: Facet.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'Facet',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<Field<Facet, Object?>> get fields {
    return [
      Field<Facet, Object?>(
        'valueList',
        (entity) => entity.valueList,
        (entity, value) => entity.copyWith(valueList: value as FacetValueList?),
      ),
      Field<Facet, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      Field<Facet, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      Field<Facet, Object?>(
        'customFields',
        (entity) => entity.customFields,
        (entity, value) => entity.copyWith(customFields: value),
      ),
      Field<Facet, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      Field<Facet, Object?>(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      Field<Facet, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      Field<Facet, Object?>(
        'translations',
        (entity) => entity.translations,
        (entity, value) =>
            entity.copyWith(translations: value as List<FacetTranslation>),
      ),
      Field<Facet, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      Field<Facet, Object?>(
        'values',
        (entity) => entity.values,
        (entity, value) => entity.copyWith(values: value as List<FacetValue>),
      ),
    ];
  }

  List<ZorphyIndex<Facet>> get indexes {
    return const <ZorphyIndex<Facet>>[];
  }

  ZorphyPatch<Facet> diff(Facet previous, Facet next) {
    return FacetPatch.diff(previous, next);
  }

  Facet applyPatch(Facet entity, ZorphyPatch<Facet> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(Facet entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<Facet> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return Facet.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<Facet>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return FacetPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<Facet>>>(
          (value) => BoundaryOk<ZorphyPatch<Facet>>(value),
          (error) => BoundaryErr<ZorphyPatch<Facet>>(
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

  Object principalKeyOf(Facet entity) {
    return entity.id;
  }

  Field<Facet, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(ZorphyPatch<Facet> a, ZorphyPatch<Facet> b) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<Facet> composePatches(
    ZorphyPatch<Facet> base,
    ZorphyPatch<Facet> next,
  ) {
    return base.compose(next);
  }
}
