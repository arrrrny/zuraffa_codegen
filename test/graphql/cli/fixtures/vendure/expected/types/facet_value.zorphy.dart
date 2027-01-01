// dart format width=80
part of 'facet_value.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class FacetValue
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  FacetValue.fromTrusted({
    required this.facetId,
    required this.code,
    required this.createdAt,
    this.customFields,
    required this.facet,
    required this.id,
    required this.languageCode,
    required this.name,
    required List<FacetValueTranslation> translations,
    required this.updatedAt,
  }) : translations = List<FacetValueTranslation>.unmodifiable(translations);

  final String facetId;

  final String code;

  final DateTime createdAt;

  final Object? customFields;

  final Facet facet;

  final String id;

  final LanguageCode languageCode;

  final String name;

  final List<FacetValueTranslation> translations;

  final DateTime updatedAt;

  static const FacetValueLenses lenses = FacetValueLenses();

  static const ZorphySingleKeyDescriptor<FacetValue> descriptor =
      _FacetValueDescriptor._();

  static const String facetIdPointer = '/facetId';

  static const String codePointer = '/code';

  static const String createdAtPointer = '/createdAt';

  static const String customFieldsPointer = '/customFields';

  static const String facetPointer = '/facet';

  static const String idPointer = '/id';

  static const String languageCodePointer = '/languageCode';

  static const String namePointer = '/name';

  static const String translationsPointer = '/translations';

  static const String updatedAtPointer = '/updatedAt';

  FacetValueCopyWith get copyWith => _FacetValueCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FacetValue &&
        this.facetId == other.facetId &&
        this.code == other.code &&
        this.createdAt == other.createdAt &&
        this.customFields == other.customFields &&
        this.facet == other.facet &&
        this.id == other.id &&
        this.languageCode == other.languageCode &&
        this.name == other.name &&
        ZorphyCollections.equals(this.translations, other.translations) &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([
    facetId,
    code,
    createdAt,
    customFields,
    facet,
    id,
    languageCode,
    name,
    ZorphyCollections.hash(translations),
    updatedAt,
  ]);

  @override
  String toString() =>
      'FacetValue(facetId: ${facetId}, code: ${code}, createdAt: ${createdAt}, customFields: ${customFields}, facet: ${facet}, id: ${id}, languageCode: ${languageCode}, name: ${name}, translations: ${translations}, updatedAt: ${updatedAt})';

  String get principalKey => id;

  static ZorphyBoundaryResult<FacetValue> fromWire(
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
      return BoundaryErr<FacetValue>(
        targetType: 'FacetValue',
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
          'facetId',
          'code',
          'createdAt',
          'customFields',
          'facet',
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
    final Object? raw_facetId = rawMap['facetId'];
    final String? _facetId = _boundaryAs<String>(
      raw_facetId,
      facetIdPointer,
      violations,
    );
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
    final Object? raw_facet = rawMap['facet'];
    Facet? _facet;
    final map_facet = _boundaryObject(raw_facet, facetPointer, violations);
    if (map_facet != null) {
      Facet.fromWire(
        map_facet,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _facet = value;
        },
        (error) =>
            violations.addAll(_boundaryPrefix(error.violations, facetPointer)),
      );
    }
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
    List<FacetValueTranslation>? _translations;
    final list_translations = _boundaryList(
      raw_translations,
      translationsPointer,
      violations,
    );
    if (list_translations != null) {
      final decoded_translations = <FacetValueTranslation>[];
      for (var i = 0; i < list_translations.length; i++) {
        final path_translations = translationsPointer + '[$i]';
        final element_translations = _boundaryObject(
          list_translations[i],
          path_translations,
          violations,
        );
        if (element_translations != null) {
          FacetValueTranslation.fromWire(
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
      return BoundaryErr<FacetValue>(
        targetType: 'FacetValue',
        violations: violations,
      );
    }
    return BoundaryOk<FacetValue>(
      FacetValue.fromTrusted(
        facetId: _facetId!,
        code: _code!,
        createdAt: _createdAt!,
        customFields: _customFields,
        facet: _facet!,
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding FacetValue',
      );
    }
    final map = <String, Object?>{};
    map['facetId'] = this.facetId;
    map['code'] = this.code;
    map['createdAt'] = this.createdAt.toIso8601String();
    final _customFields = this.customFields;
    if (_customFields != null) {
      map['customFields'] = _customFields;
    }
    map['facet'] = this.facet.toWire(depth: depth + 1, maxDepth: maxDepth);
    map['id'] = this.id;
    map['languageCode'] = this.languageCode.toWire();
    map['name'] = this.name;
    map['translations'] = this.translations
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<FacetValue> fromJson(Map<String, dynamic> json) {
    return FacetValue.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [FacetValue].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<FacetValue, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      facetIdPointer => ZorphyLens<FacetValue, Object?>(
        path: facetIdPointer,
        get: (root) => root.facetId,
        set: (root, value) => root.copyWith(facetId: value as String),
      ),
      codePointer => ZorphyLens<FacetValue, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as String),
      ),
      createdAtPointer => ZorphyLens<FacetValue, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      customFieldsPointer => ZorphyLens<FacetValue, Object?>(
        path: customFieldsPointer,
        get: (root) => root.customFields,
        set: (root, value) => root.copyWith(customFields: value),
      ),
      facetPointer => ZorphyLens<FacetValue, Object?>(
        path: facetPointer,
        get: (root) => root.facet,
        set: (root, value) => root.copyWith(facet: value as Facet),
      ),
      idPointer => ZorphyLens<FacetValue, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      languageCodePointer => ZorphyLens<FacetValue, Object?>(
        path: languageCodePointer,
        get: (root) => root.languageCode,
        set: (root, value) =>
            root.copyWith(languageCode: value as LanguageCode),
      ),
      namePointer => ZorphyLens<FacetValue, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      translationsPointer => ZorphyLens<FacetValue, Object?>(
        path: translationsPointer,
        get: (root) => root.translations,
        set: (root, value) =>
            root.copyWith(translations: value as List<FacetValueTranslation>),
      ),
      updatedAtPointer => ZorphyLens<FacetValue, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class FacetValueCopyWith {
  FacetValue call({
    String? facetId,
    String? code,
    DateTime? createdAt,
    Object? customFields = _sentinel,
    Facet? facet,
    String? id,
    LanguageCode? languageCode,
    String? name,
    List<FacetValueTranslation>? translations,
    DateTime? updatedAt,
  });
}

final class _FacetValueCopyWith implements FacetValueCopyWith {
  const _FacetValueCopyWith(this._value);

  final FacetValue _value;

  @override
  FacetValue call({
    Object? facetId,
    Object? code,
    Object? createdAt,
    Object? customFields = _sentinel,
    Object? facet,
    Object? id,
    Object? languageCode,
    Object? name,
    Object? translations,
    Object? updatedAt,
  }) {
    _value;
    return FacetValue.fromTrusted(
      facetId: facetId == null ? _value.facetId : facetId as String,
      code: code == null ? _value.code : code as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      customFields: _zorphyCopyWithIdentical(customFields, _sentinel)
          ? _value.customFields
          : customFields,
      facet: facet == null ? _value.facet : facet as Facet,
      id: id == null ? _value.id : id as String,
      languageCode: languageCode == null
          ? _value.languageCode
          : languageCode as LanguageCode,
      name: name == null ? _value.name : name as String,
      translations: translations == null
          ? _value.translations
          : translations as List<FacetValueTranslation>,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

final class FacetValuePatch implements ZorphyPatch<FacetValue> {
  FacetValuePatch({
    PatchValue<String> facetId = const PatchValue.unchanged(),
    PatchValue<String> code = const PatchValue.unchanged(),
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<Object?> customFields = const PatchValue.unchanged(),
    PatchValue<Facet> facet = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<LanguageCode> languageCode = const PatchValue.unchanged(),
    PatchValue<String> name = const PatchValue.unchanged(),
    PatchValue<List<FacetValueTranslation>> translations =
        const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
  }) : facetId = facetId,
       code = code,
       createdAt = createdAt,
       customFields = customFields,
       facet = facet,
       id = id,
       languageCode = languageCode,
       name = name,
       translations = translations,
       updatedAt = updatedAt;

  final PatchValue<String> facetId;

  final PatchValue<String> code;

  final PatchValue<DateTime> createdAt;

  final PatchValue<Object?> customFields;

  final PatchValue<Facet> facet;

  final PatchValue<String> id;

  final PatchValue<LanguageCode> languageCode;

  final PatchValue<String> name;

  final PatchValue<List<FacetValueTranslation>> translations;

  final PatchValue<DateTime> updatedAt;

  FacetValuePatch withFacetId(String value) {
    return FacetValuePatch(
      facetId: PatchValue.set(value),
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      facet: this.facet,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  FacetValuePatch withCode(String value) {
    return FacetValuePatch(
      facetId: this.facetId,
      code: PatchValue.set(value),
      createdAt: this.createdAt,
      customFields: this.customFields,
      facet: this.facet,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  FacetValuePatch withCreatedAt(DateTime value) {
    return FacetValuePatch(
      facetId: this.facetId,
      code: this.code,
      createdAt: PatchValue.set(value),
      customFields: this.customFields,
      facet: this.facet,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  FacetValuePatch withCustomFields(Object? value) {
    return FacetValuePatch(
      facetId: this.facetId,
      code: this.code,
      createdAt: this.createdAt,
      customFields: PatchValue.set(value),
      facet: this.facet,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  FacetValuePatch withFacet(Facet value) {
    return FacetValuePatch(
      facetId: this.facetId,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      facet: PatchValue.set(value),
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  FacetValuePatch withId(String value) {
    return FacetValuePatch(
      facetId: this.facetId,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      facet: this.facet,
      id: PatchValue.set(value),
      languageCode: this.languageCode,
      name: this.name,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  FacetValuePatch withLanguageCode(LanguageCode value) {
    return FacetValuePatch(
      facetId: this.facetId,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      facet: this.facet,
      id: this.id,
      languageCode: PatchValue.set(value),
      name: this.name,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  FacetValuePatch withName(String value) {
    return FacetValuePatch(
      facetId: this.facetId,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      facet: this.facet,
      id: this.id,
      languageCode: this.languageCode,
      name: PatchValue.set(value),
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  FacetValuePatch withTranslations(List<FacetValueTranslation> value) {
    return FacetValuePatch(
      facetId: this.facetId,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      facet: this.facet,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      translations: PatchValue.set(value),
      updatedAt: this.updatedAt,
    );
  }

  FacetValuePatch withUpdatedAt(DateTime value) {
    return FacetValuePatch(
      facetId: this.facetId,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      facet: this.facet,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      translations: this.translations,
      updatedAt: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return facetId.isUnchanged &&
        code.isUnchanged &&
        createdAt.isUnchanged &&
        customFields.isUnchanged &&
        facet.isUnchanged &&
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
    for (final pointer in this.facetId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? FacetValue.facetIdPointer
            : '${FacetValue.facetIdPointer}$pointer',
      );
    }
    for (final pointer in this.code.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? FacetValue.codePointer
            : '${FacetValue.codePointer}$pointer',
      );
    }
    for (final pointer in this.createdAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? FacetValue.createdAtPointer
            : '${FacetValue.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.customFields.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? FacetValue.customFieldsPointer
            : '${FacetValue.customFieldsPointer}$pointer',
      );
    }
    for (final pointer in this.facet.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? FacetValue.facetPointer
            : '${FacetValue.facetPointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? FacetValue.idPointer
            : '${FacetValue.idPointer}$pointer',
      );
    }
    for (final pointer in this.languageCode.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? FacetValue.languageCodePointer
            : '${FacetValue.languageCodePointer}$pointer',
      );
    }
    for (final pointer in this.name.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? FacetValue.namePointer
            : '${FacetValue.namePointer}$pointer',
      );
    }
    for (final pointer in this.translations.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? FacetValue.translationsPointer
            : '${FacetValue.translationsPointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? FacetValue.updatedAtPointer
            : '${FacetValue.updatedAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  FacetValue apply(covariant FacetValue target) {
    if (isEmpty) return target;
    return target.copyWith(
      facetId: this.facetId.isUnchanged
          ? target.facetId
          : this.facetId.valueOrNull,
      code: this.code.isUnchanged ? target.code : this.code.valueOrNull,
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
      customFields: this.customFields.isUnchanged
          ? target.customFields
          : this.customFields.valueOrNull,
      facet: this.facet.isUnchanged ? target.facet : this.facet.valueOrNull,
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
  FacetValuePatch compose(ZorphyPatch<FacetValue> next) {
    if (next.isEmpty) return this;
    if (next is! FacetValuePatch) {
      throw ArgumentError.value(
        next,
        'next',
        'FacetValuePatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return FacetValuePatch(
      facetId: next.facetId.isUnchanged ? this.facetId : next.facetId,
      code: next.code.isUnchanged ? this.code : next.code,
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      customFields: next.customFields.isUnchanged
          ? this.customFields
          : next.customFields,
      facet: next.facet.isUnchanged ? this.facet : next.facet,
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
  FacetValuePatch invert(FacetValue before) {
    return FacetValuePatch(
      facetId: this.facetId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.facetId),
      code: this.code.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.code),
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
      customFields: this.customFields.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.customFields),
      facet: this.facet.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.facet),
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
    if (this.facetId.isSet) wire['facetId'] = this.facetId.valueOrNull;
    if (this.code.isSet) wire['code'] = this.code.valueOrNull;
    if (this.createdAt.isSet)
      wire['createdAt'] = this.createdAt.valueOrNull?.toIso8601String();
    if (this.customFields.isSet)
      wire['customFields'] = this.customFields.valueOrNull;
    if (this.facet.isSet) wire['facet'] = this.facet.valueOrNull?.toWire();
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
      'entityType': 'FacetValue',
      'patchKind': 'FacetValue',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static FacetValuePatch diff(FacetValue previous, FacetValue next) {
    if (identical(previous, next)) return FacetValuePatch();
    final patch_facetId = previous.facetId != next.facetId
        ? PatchValue<String>.set(next.facetId)
        : const PatchValue<String>.unchanged();
    final patch_code = previous.code != next.code
        ? PatchValue<String>.set(next.code)
        : const PatchValue<String>.unchanged();
    final patch_createdAt = previous.createdAt != next.createdAt
        ? PatchValue<DateTime>.set(next.createdAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_customFields = previous.customFields != next.customFields
        ? PatchValue<Object?>.set(next.customFields)
        : const PatchValue<Object?>.unchanged();
    final patch_facet = previous.facet != next.facet
        ? PatchValue<Facet>.set(next.facet)
        : const PatchValue<Facet>.unchanged();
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
        ? PatchValue<List<FacetValueTranslation>>.set(next.translations)
        : const PatchValue<List<FacetValueTranslation>>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    return FacetValuePatch(
      facetId: patch_facetId,
      code: patch_code,
      createdAt: patch_createdAt,
      customFields: patch_customFields,
      facet: patch_facet,
      id: patch_id,
      languageCode: patch_languageCode,
      name: patch_name,
      translations: patch_translations,
      updatedAt: patch_updatedAt,
    );
  }

  static ZorphyBoundaryResult<FacetValuePatch> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<String>? facetIdValue;
    if (ops != null && ops.containsKey('facetId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['facetId'],
        '$prefix/facetId',
        violations,
      );
      facetIdValue = (() {
        final facetIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/facetId',
          violations,
        );
        return facetIdDecoded == null
            ? null
            : PatchValue<String>.set(facetIdDecoded);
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
    PatchValue<Facet>? facetValue;
    if (ops != null && ops.containsKey('facet')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['facet'],
        '$prefix/facet',
        violations,
      );
      facetValue = (() {
        final facetDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/facet',
            violations,
          );
          return map == null
              ? null
              : Facet.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<Facet?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(error.violations, '$prefix/facet'),
                  );
                  return null;
                });
        })();
        return facetDecoded == null
            ? null
            : PatchValue<Facet>.set(facetDecoded);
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
    PatchValue<List<FacetValueTranslation>>? translationsValue;
    if (ops != null && ops.containsKey('translations')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['translations'],
        '$prefix/translations',
        violations,
      );
      translationsValue = (() {
        final translationsDecoded =
            ZorphyPatchWire.listValue<FacetValueTranslation>(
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
                    : FacetValueTranslation.fromWire(
                        map,
                        mode: mode,
                        maxDepth: maxDepth,
                        depth: (depth) + 1,
                      ).fold<FacetValueTranslation?>((decoded) => decoded, (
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
            : PatchValue<List<FacetValueTranslation>>.set(translationsDecoded);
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
      return BoundaryErr<FacetValuePatch>(
        targetType: 'FacetValuePatch',
        violations: violations,
      );
    }
    return BoundaryOk<FacetValuePatch>(
      FacetValuePatch(
        facetId: facetIdValue ?? const PatchValue<String>.unchanged(),
        code: codeValue ?? const PatchValue<String>.unchanged(),
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        customFields:
            customFieldsValue ?? const PatchValue<Object?>.unchanged(),
        facet: facetValue ?? const PatchValue<Facet>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        languageCode:
            languageCodeValue ?? const PatchValue<LanguageCode>.unchanged(),
        name: nameValue ?? const PatchValue<String>.unchanged(),
        translations:
            translationsValue ??
            const PatchValue<List<FacetValueTranslation>>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
      ),
    );
  }
}

class FacetValueMockData {
  FacetValueMockData._();

  static FacetValue single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'FacetValueMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return FacetValue.fromTrusted(
      facetId: 'facetid-${seed}',
      code: 'code-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      facet: FacetMockData.single(seed: seed, depth: depth + 1),
      id: 'id-${seed}',
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      name: 'name-${seed}',
      translations: [
        ?FacetValueTranslationMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static FacetValue? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<FacetValue> list({int count = 10}) {
    return List<FacetValue>.generate(count, (index) => single(seed: index));
  }

  static FacetValuePatch samplePatch() {
    var patch = FacetValuePatch();
    patch = patch.withFacetId('facetid-${0}');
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

class FacetValueWireFixtures {
  FacetValueWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return FacetValueMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('facetId'));
    maps.add(Map<String, Object?>.of(base)..['facetId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('code'));
    maps.add(Map<String, Object?>.of(base)..['code'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('facet'));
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

/// Typed lenses over [FacetValue] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `FacetValue.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class FacetValueLenses {
  const FacetValueLenses();

  ZorphyLens<FacetValue, String> get facetId =>
      const ZorphyLens<FacetValue, String>(
        path: FacetValue.facetIdPointer,
        get: _getFacetId,
        set: _setFacetId,
      );

  static String _getFacetId(FacetValue root) => root.facetId;

  static FacetValue _setFacetId(FacetValue root, String value) =>
      root.copyWith(facetId: value);

  ZorphyLens<FacetValue, String> get code =>
      const ZorphyLens<FacetValue, String>(
        path: FacetValue.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(FacetValue root) => root.code;

  static FacetValue _setCode(FacetValue root, String value) =>
      root.copyWith(code: value);

  ZorphyLens<FacetValue, DateTime> get createdAt =>
      const ZorphyLens<FacetValue, DateTime>(
        path: FacetValue.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(FacetValue root) => root.createdAt;

  static FacetValue _setCreatedAt(FacetValue root, DateTime value) =>
      root.copyWith(createdAt: value);

  ZorphyLens<FacetValue, Object?> get customFields =>
      const ZorphyLens<FacetValue, Object?>(
        path: FacetValue.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static Object? _getCustomFields(FacetValue root) => root.customFields;

  static FacetValue _setCustomFields(FacetValue root, Object? value) =>
      root.copyWith(customFields: value);

  ZorphyLens<FacetValue, Facet> get facet =>
      const ZorphyLens<FacetValue, Facet>(
        path: FacetValue.facetPointer,
        get: _getFacet,
        set: _setFacet,
      );

  static Facet _getFacet(FacetValue root) => root.facet;

  static FacetValue _setFacet(FacetValue root, Facet value) =>
      root.copyWith(facet: value);

  ZorphyLens<FacetValue, String> get id => const ZorphyLens<FacetValue, String>(
    path: FacetValue.idPointer,
    get: _getId,
    set: _setId,
  );

  static String _getId(FacetValue root) => root.id;

  static FacetValue _setId(FacetValue root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<FacetValue, LanguageCode> get languageCode =>
      const ZorphyLens<FacetValue, LanguageCode>(
        path: FacetValue.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(FacetValue root) => root.languageCode;

  static FacetValue _setLanguageCode(FacetValue root, LanguageCode value) =>
      root.copyWith(languageCode: value);

  ZorphyLens<FacetValue, String> get name =>
      const ZorphyLens<FacetValue, String>(
        path: FacetValue.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(FacetValue root) => root.name;

  static FacetValue _setName(FacetValue root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<FacetValue, List<FacetValueTranslation>> get translations =>
      const ZorphyLens<FacetValue, List<FacetValueTranslation>>(
        path: FacetValue.translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static List<FacetValueTranslation> _getTranslations(FacetValue root) =>
      root.translations;

  static FacetValue _setTranslations(
    FacetValue root,
    List<FacetValueTranslation> value,
  ) => root.copyWith(translations: value);

  ZorphyLens<FacetValue, DateTime> get updatedAt =>
      const ZorphyLens<FacetValue, DateTime>(
        path: FacetValue.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(FacetValue root) => root.updatedAt;

  static FacetValue _setUpdatedAt(FacetValue root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [FacetValue] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `FacetValueFields.all`.
abstract final class FacetValueFields {
  static const ZorphyField<FacetValue, String> facetId =
      ZorphyField<FacetValue, String>(
        name: 'facetId',
        jsonKey: 'facetId',
        pointer: FacetValue.facetIdPointer,
        get: _getFacetId,
        set: _setFacetId,
      );

  static const ZorphyField<FacetValue, String> code =
      ZorphyField<FacetValue, String>(
        name: 'code',
        jsonKey: 'code',
        pointer: FacetValue.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static const ZorphyField<FacetValue, DateTime> createdAt =
      ZorphyField<FacetValue, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: FacetValue.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<FacetValue, Object?> customFields =
      ZorphyField<FacetValue, Object?>(
        name: 'customFields',
        jsonKey: 'customFields',
        pointer: FacetValue.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static const ZorphyField<FacetValue, Facet> facet =
      ZorphyField<FacetValue, Facet>(
        name: 'facet',
        jsonKey: 'facet',
        pointer: FacetValue.facetPointer,
        get: _getFacet,
        set: _setFacet,
      );

  static const ZorphyField<FacetValue, String> id =
      ZorphyField<FacetValue, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: FacetValue.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<FacetValue, LanguageCode> languageCode =
      ZorphyField<FacetValue, LanguageCode>(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer: FacetValue.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static const ZorphyField<FacetValue, String> name =
      ZorphyField<FacetValue, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: FacetValue.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<FacetValue, List<FacetValueTranslation>>
  translations = ZorphyField<FacetValue, List<FacetValueTranslation>>(
    name: 'translations',
    jsonKey: 'translations',
    pointer: FacetValue.translationsPointer,
    get: _getTranslations,
    set: _setTranslations,
  );

  static const ZorphyField<FacetValue, DateTime> updatedAt =
      ZorphyField<FacetValue, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: FacetValue.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<FacetValue, Object?>> all = List.unmodifiable([
    facetId.asObject,
    code.asObject,
    createdAt.asObject,
    customFields.asObject,
    facet.asObject,
    id.asObject,
    languageCode.asObject,
    name.asObject,
    translations.asObject,
    updatedAt.asObject,
  ]);

  static String _getFacetId(FacetValue root) => root.facetId;

  static FacetValue _setFacetId(FacetValue root, String value) =>
      root.copyWith(facetId: value);

  static String _getCode(FacetValue root) => root.code;

  static FacetValue _setCode(FacetValue root, String value) =>
      root.copyWith(code: value);

  static DateTime _getCreatedAt(FacetValue root) => root.createdAt;

  static FacetValue _setCreatedAt(FacetValue root, DateTime value) =>
      root.copyWith(createdAt: value);

  static Object? _getCustomFields(FacetValue root) => root.customFields;

  static FacetValue _setCustomFields(FacetValue root, Object? value) =>
      root.copyWith(customFields: value);

  static Facet _getFacet(FacetValue root) => root.facet;

  static FacetValue _setFacet(FacetValue root, Facet value) =>
      root.copyWith(facet: value);

  static String _getId(FacetValue root) => root.id;

  static FacetValue _setId(FacetValue root, String value) =>
      root.copyWith(id: value);

  static LanguageCode _getLanguageCode(FacetValue root) => root.languageCode;

  static FacetValue _setLanguageCode(FacetValue root, LanguageCode value) =>
      root.copyWith(languageCode: value);

  static String _getName(FacetValue root) => root.name;

  static FacetValue _setName(FacetValue root, String value) =>
      root.copyWith(name: value);

  static List<FacetValueTranslation> _getTranslations(FacetValue root) =>
      root.translations;

  static FacetValue _setTranslations(
    FacetValue root,
    List<FacetValueTranslation> value,
  ) => root.copyWith(translations: value);

  static DateTime _getUpdatedAt(FacetValue root) => root.updatedAt;

  static FacetValue _setUpdatedAt(FacetValue root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// The reflection-free descriptor for [FacetValue] (issue #251).
final class _FacetValueDescriptor
    implements
        ZorphySingleKeyDescriptor<FacetValue>,
        ZorphyPatchWireDecodable<FacetValue>,
        ZorphyKeyMapDigestible<FacetValue>,
        ZorphySingleKeyDigestible<FacetValue> {
  const _FacetValueDescriptor._();

  static final List<ZorphyDescriptorField<FacetValue, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<FacetValue, Object?>(
      'facetId',
      (entity) => entity.facetId,
      (entity, value) => entity.copyWith(facetId: value as String),
    )),
    (ZorphyDescriptorField<FacetValue, Object?>(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
    (ZorphyDescriptorField<FacetValue, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<FacetValue, Object?>(
      'customFields',
      (entity) => entity.customFields,
      (entity, value) => entity.copyWith(customFields: value),
    )),
    (ZorphyDescriptorField<FacetValue, Object?>(
      'facet',
      (entity) => entity.facet,
      (entity, value) => entity.copyWith(facet: value as Facet),
    )),
    (ZorphyDescriptorField<FacetValue, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<FacetValue, Object?>(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<FacetValue, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<FacetValue, Object?>(
      'translations',
      (entity) => entity.translations,
      (entity, value) =>
          entity.copyWith(translations: value as List<FacetValueTranslation>),
    )),
    (ZorphyDescriptorField<FacetValue, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    FacetValue.facetIdPointer,
    FacetValue.codePointer,
    FacetValue.createdAtPointer,
    FacetValue.customFieldsPointer,
    FacetValue.facetPointer,
    FacetValue.idPointer,
    FacetValue.languageCodePointer,
    FacetValue.namePointer,
    FacetValue.translationsPointer,
    FacetValue.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    FacetValue.facetIdPointer,
    FacetValue.codePointer,
    FacetValue.createdAtPointer,
    FacetValue.customFieldsPointer,
    FacetValue.facetPointer,
    FacetValue.idPointer,
    FacetValue.languageCodePointer,
    FacetValue.namePointer,
    FacetValue.translationsPointer,
    FacetValue.updatedAtPointer,
  ];

  String get typeName {
    return 'FacetValue';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<FacetValue, Object?>> get principalKeyFields {
    return [
      ZorphyDescriptorField<FacetValue, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<FacetValue, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(FacetValue entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(FacetValue entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'FacetValue',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(FacetValue entity) {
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

  Object? keyComponent(FacetValue entity, String field) {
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
          path: FacetValue.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'FacetValue',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<FacetValue, Object?>> get fields {
    return [
      ZorphyDescriptorField<FacetValue, Object?>(
        'facetId',
        (entity) => entity.facetId,
        (entity, value) => entity.copyWith(facetId: value as String),
      ),
      ZorphyDescriptorField<FacetValue, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      ZorphyDescriptorField<FacetValue, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<FacetValue, Object?>(
        'customFields',
        (entity) => entity.customFields,
        (entity, value) => entity.copyWith(customFields: value),
      ),
      ZorphyDescriptorField<FacetValue, Object?>(
        'facet',
        (entity) => entity.facet,
        (entity, value) => entity.copyWith(facet: value as Facet),
      ),
      ZorphyDescriptorField<FacetValue, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<FacetValue, Object?>(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<FacetValue, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<FacetValue, Object?>(
        'translations',
        (entity) => entity.translations,
        (entity, value) =>
            entity.copyWith(translations: value as List<FacetValueTranslation>),
      ),
      ZorphyDescriptorField<FacetValue, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  List<ZorphyIndex<FacetValue>> get indexes {
    return const <ZorphyIndex<FacetValue>>[];
  }

  ZorphyPatch<FacetValue> diff(FacetValue previous, FacetValue next) {
    return FacetValuePatch.diff(previous, next);
  }

  FacetValue applyPatch(FacetValue entity, ZorphyPatch<FacetValue> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(FacetValue entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<FacetValue> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return FacetValue.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<FacetValue>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return FacetValuePatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<FacetValue>>>(
          (value) => BoundaryOk<ZorphyPatch<FacetValue>>(value),
          (error) => BoundaryErr<ZorphyPatch<FacetValue>>(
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

  Object principalKeyOf(FacetValue entity) {
    return entity.id;
  }

  ZorphyDescriptorField<FacetValue, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(
    ZorphyPatch<FacetValue> a,
    ZorphyPatch<FacetValue> b,
  ) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<FacetValue> composePatches(
    ZorphyPatch<FacetValue> base,
    ZorphyPatch<FacetValue> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<FacetValue, Object?>? _descriptorByPointer(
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
