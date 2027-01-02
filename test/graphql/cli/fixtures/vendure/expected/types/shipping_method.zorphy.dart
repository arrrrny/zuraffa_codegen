// dart format width=80
part of 'shipping_method.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class ShippingMethod
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  ShippingMethod.fromTrusted({
    required this.calculator,
    required this.checker,
    required this.code,
    required this.createdAt,
    this.customFields,
    required this.description,
    required this.fulfillmentHandlerCode,
    required this.id,
    required this.languageCode,
    required this.name,
    required List<ShippingMethodTranslation> translations,
    required this.updatedAt,
  }) : translations = List<ShippingMethodTranslation>.unmodifiable(
         translations,
       );

  final ConfigurableOperation calculator;

  final ConfigurableOperation checker;

  final String code;

  final DateTime createdAt;

  final Object? customFields;

  final String description;

  final String fulfillmentHandlerCode;

  final String id;

  final LanguageCode languageCode;

  final String name;

  final List<ShippingMethodTranslation> translations;

  final DateTime updatedAt;

  static const ShippingMethodLenses lenses = ShippingMethodLenses();

  static const ZorphySingleKeyDescriptor<ShippingMethod> descriptor =
      _ShippingMethodDescriptor._();

  static const String calculatorPointer = '/calculator';

  static const String checkerPointer = '/checker';

  static const String codePointer = '/code';

  static const String createdAtPointer = '/createdAt';

  static const String customFieldsPointer = '/customFields';

  static const String descriptionPointer = '/description';

  static const String fulfillmentHandlerCodePointer = '/fulfillmentHandlerCode';

  static const String idPointer = '/id';

  static const String languageCodePointer = '/languageCode';

  static const String namePointer = '/name';

  static const String translationsPointer = '/translations';

  static const String updatedAtPointer = '/updatedAt';

  ShippingMethodCopyWith get copyWith => _ShippingMethodCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ShippingMethod &&
        this.calculator == other.calculator &&
        this.checker == other.checker &&
        this.code == other.code &&
        this.createdAt == other.createdAt &&
        this.customFields == other.customFields &&
        this.description == other.description &&
        this.fulfillmentHandlerCode == other.fulfillmentHandlerCode &&
        this.id == other.id &&
        this.languageCode == other.languageCode &&
        this.name == other.name &&
        ZorphyCollections.equals(this.translations, other.translations) &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([
    calculator,
    checker,
    code,
    createdAt,
    customFields,
    description,
    fulfillmentHandlerCode,
    id,
    languageCode,
    name,
    ZorphyCollections.hash(translations),
    updatedAt,
  ]);

  @override
  String toString() =>
      'ShippingMethod(calculator: ${calculator}, checker: ${checker}, code: ${code}, createdAt: ${createdAt}, customFields: ${customFields}, description: ${description}, fulfillmentHandlerCode: ${fulfillmentHandlerCode}, id: ${id}, languageCode: ${languageCode}, name: ${name}, translations: ${translations}, updatedAt: ${updatedAt})';

  String get principalKey => id;

  static ZorphyBoundaryResult<ShippingMethod> fromWire(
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
      return BoundaryErr<ShippingMethod>(
        targetType: 'ShippingMethod',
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
          'calculator',
          'checker',
          'code',
          'createdAt',
          'customFields',
          'description',
          'fulfillmentHandlerCode',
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
    final Object? raw_calculator = rawMap['calculator'];
    ConfigurableOperation? _calculator;
    final map_calculator = _boundaryObject(
      raw_calculator,
      calculatorPointer,
      violations,
    );
    if (map_calculator != null) {
      ConfigurableOperation.fromWire(
        map_calculator,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _calculator = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, calculatorPointer),
        ),
      );
    }
    final Object? raw_checker = rawMap['checker'];
    ConfigurableOperation? _checker;
    final map_checker = _boundaryObject(
      raw_checker,
      checkerPointer,
      violations,
    );
    if (map_checker != null) {
      ConfigurableOperation.fromWire(
        map_checker,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _checker = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, checkerPointer),
        ),
      );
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
    final Object? raw_description = rawMap['description'];
    final String? _description = _boundaryAs<String>(
      raw_description,
      descriptionPointer,
      violations,
    );
    final Object? raw_fulfillmentHandlerCode = rawMap['fulfillmentHandlerCode'];
    final String? _fulfillmentHandlerCode = _boundaryAs<String>(
      raw_fulfillmentHandlerCode,
      fulfillmentHandlerCodePointer,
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
    List<ShippingMethodTranslation>? _translations;
    final list_translations = _boundaryList(
      raw_translations,
      translationsPointer,
      violations,
    );
    if (list_translations != null) {
      final decoded_translations = <ShippingMethodTranslation>[];
      for (var i = 0; i < list_translations.length; i++) {
        final path_translations = translationsPointer + '[$i]';
        final element_translations = _boundaryObject(
          list_translations[i],
          path_translations,
          violations,
        );
        if (element_translations != null) {
          ShippingMethodTranslation.fromWire(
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
      return BoundaryErr<ShippingMethod>(
        targetType: 'ShippingMethod',
        violations: violations,
      );
    }
    return BoundaryOk<ShippingMethod>(
      ShippingMethod.fromTrusted(
        calculator: _calculator!,
        checker: _checker!,
        code: _code!,
        createdAt: _createdAt!,
        customFields: _customFields,
        description: _description!,
        fulfillmentHandlerCode: _fulfillmentHandlerCode!,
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ShippingMethod',
      );
    }
    final map = <String, Object?>{};
    map['calculator'] = this.calculator.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    map['checker'] = this.checker.toWire(depth: depth + 1, maxDepth: maxDepth);
    map['code'] = this.code;
    map['createdAt'] = this.createdAt.toIso8601String();
    final _customFields = this.customFields;
    if (_customFields != null) {
      map['customFields'] = _customFields;
    }
    map['description'] = this.description;
    map['fulfillmentHandlerCode'] = this.fulfillmentHandlerCode;
    map['id'] = this.id;
    map['languageCode'] = this.languageCode.toWire();
    map['name'] = this.name;
    map['translations'] = this.translations
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<ShippingMethod> fromJson(
    Map<String, dynamic> json,
  ) {
    return ShippingMethod.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ShippingMethod].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ShippingMethod, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      calculatorPointer => ZorphyLens<ShippingMethod, Object?>(
        path: calculatorPointer,
        get: (root) => root.calculator,
        set: (root, value) =>
            root.copyWith(calculator: value as ConfigurableOperation),
      ),
      checkerPointer => ZorphyLens<ShippingMethod, Object?>(
        path: checkerPointer,
        get: (root) => root.checker,
        set: (root, value) =>
            root.copyWith(checker: value as ConfigurableOperation),
      ),
      codePointer => ZorphyLens<ShippingMethod, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as String),
      ),
      createdAtPointer => ZorphyLens<ShippingMethod, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      customFieldsPointer => ZorphyLens<ShippingMethod, Object?>(
        path: customFieldsPointer,
        get: (root) => root.customFields,
        set: (root, value) => root.copyWith(customFields: value),
      ),
      descriptionPointer => ZorphyLens<ShippingMethod, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) => root.copyWith(description: value as String),
      ),
      fulfillmentHandlerCodePointer => ZorphyLens<ShippingMethod, Object?>(
        path: fulfillmentHandlerCodePointer,
        get: (root) => root.fulfillmentHandlerCode,
        set: (root, value) =>
            root.copyWith(fulfillmentHandlerCode: value as String),
      ),
      idPointer => ZorphyLens<ShippingMethod, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      languageCodePointer => ZorphyLens<ShippingMethod, Object?>(
        path: languageCodePointer,
        get: (root) => root.languageCode,
        set: (root, value) =>
            root.copyWith(languageCode: value as LanguageCode),
      ),
      namePointer => ZorphyLens<ShippingMethod, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      translationsPointer => ZorphyLens<ShippingMethod, Object?>(
        path: translationsPointer,
        get: (root) => root.translations,
        set: (root, value) => root.copyWith(
          translations: value as List<ShippingMethodTranslation>,
        ),
      ),
      updatedAtPointer => ZorphyLens<ShippingMethod, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class ShippingMethodCopyWith {
  ShippingMethod call({
    ConfigurableOperation? calculator,
    ConfigurableOperation? checker,
    String? code,
    DateTime? createdAt,
    Object? customFields = _sentinel,
    String? description,
    String? fulfillmentHandlerCode,
    String? id,
    LanguageCode? languageCode,
    String? name,
    List<ShippingMethodTranslation>? translations,
    DateTime? updatedAt,
  });
}

final class _ShippingMethodCopyWith implements ShippingMethodCopyWith {
  const _ShippingMethodCopyWith(this._value);

  final ShippingMethod _value;

  @override
  ShippingMethod call({
    Object? calculator,
    Object? checker,
    Object? code,
    Object? createdAt,
    Object? customFields = _sentinel,
    Object? description,
    Object? fulfillmentHandlerCode,
    Object? id,
    Object? languageCode,
    Object? name,
    Object? translations,
    Object? updatedAt,
  }) {
    _value;
    return ShippingMethod.fromTrusted(
      calculator: calculator == null
          ? _value.calculator
          : calculator as ConfigurableOperation,
      checker: checker == null
          ? _value.checker
          : checker as ConfigurableOperation,
      code: code == null ? _value.code : code as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      customFields: _zorphyCopyWithIdentical(customFields, _sentinel)
          ? _value.customFields
          : customFields,
      description: description == null
          ? _value.description
          : description as String,
      fulfillmentHandlerCode: fulfillmentHandlerCode == null
          ? _value.fulfillmentHandlerCode
          : fulfillmentHandlerCode as String,
      id: id == null ? _value.id : id as String,
      languageCode: languageCode == null
          ? _value.languageCode
          : languageCode as LanguageCode,
      name: name == null ? _value.name : name as String,
      translations: translations == null
          ? _value.translations
          : translations as List<ShippingMethodTranslation>,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

final class ShippingMethodPatch implements ZorphyPatch<ShippingMethod> {
  ShippingMethodPatch({
    PatchValue<ConfigurableOperation> calculator = const PatchValue.unchanged(),
    PatchValue<ConfigurableOperation> checker = const PatchValue.unchanged(),
    PatchValue<String> code = const PatchValue.unchanged(),
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<Object?> customFields = const PatchValue.unchanged(),
    PatchValue<String> description = const PatchValue.unchanged(),
    PatchValue<String> fulfillmentHandlerCode = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<LanguageCode> languageCode = const PatchValue.unchanged(),
    PatchValue<String> name = const PatchValue.unchanged(),
    PatchValue<List<ShippingMethodTranslation>> translations =
        const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
  }) : calculator = calculator,
       checker = checker,
       code = code,
       createdAt = createdAt,
       customFields = customFields,
       description = description,
       fulfillmentHandlerCode = fulfillmentHandlerCode,
       id = id,
       languageCode = languageCode,
       name = name,
       translations = translations,
       updatedAt = updatedAt;

  final PatchValue<ConfigurableOperation> calculator;

  final PatchValue<ConfigurableOperation> checker;

  final PatchValue<String> code;

  final PatchValue<DateTime> createdAt;

  final PatchValue<Object?> customFields;

  final PatchValue<String> description;

  final PatchValue<String> fulfillmentHandlerCode;

  final PatchValue<String> id;

  final PatchValue<LanguageCode> languageCode;

  final PatchValue<String> name;

  final PatchValue<List<ShippingMethodTranslation>> translations;

  final PatchValue<DateTime> updatedAt;

  ShippingMethodPatch withCalculator(ConfigurableOperation value) {
    return ShippingMethodPatch(
      calculator: PatchValue.set(value),
      checker: this.checker,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      fulfillmentHandlerCode: this.fulfillmentHandlerCode,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ShippingMethodPatch withChecker(ConfigurableOperation value) {
    return ShippingMethodPatch(
      calculator: this.calculator,
      checker: PatchValue.set(value),
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      fulfillmentHandlerCode: this.fulfillmentHandlerCode,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ShippingMethodPatch withCode(String value) {
    return ShippingMethodPatch(
      calculator: this.calculator,
      checker: this.checker,
      code: PatchValue.set(value),
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      fulfillmentHandlerCode: this.fulfillmentHandlerCode,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ShippingMethodPatch withCreatedAt(DateTime value) {
    return ShippingMethodPatch(
      calculator: this.calculator,
      checker: this.checker,
      code: this.code,
      createdAt: PatchValue.set(value),
      customFields: this.customFields,
      description: this.description,
      fulfillmentHandlerCode: this.fulfillmentHandlerCode,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ShippingMethodPatch withCustomFields(Object? value) {
    return ShippingMethodPatch(
      calculator: this.calculator,
      checker: this.checker,
      code: this.code,
      createdAt: this.createdAt,
      customFields: PatchValue.set(value),
      description: this.description,
      fulfillmentHandlerCode: this.fulfillmentHandlerCode,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ShippingMethodPatch withDescription(String value) {
    return ShippingMethodPatch(
      calculator: this.calculator,
      checker: this.checker,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: PatchValue.set(value),
      fulfillmentHandlerCode: this.fulfillmentHandlerCode,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ShippingMethodPatch withFulfillmentHandlerCode(String value) {
    return ShippingMethodPatch(
      calculator: this.calculator,
      checker: this.checker,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      fulfillmentHandlerCode: PatchValue.set(value),
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ShippingMethodPatch withId(String value) {
    return ShippingMethodPatch(
      calculator: this.calculator,
      checker: this.checker,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      fulfillmentHandlerCode: this.fulfillmentHandlerCode,
      id: PatchValue.set(value),
      languageCode: this.languageCode,
      name: this.name,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ShippingMethodPatch withLanguageCode(LanguageCode value) {
    return ShippingMethodPatch(
      calculator: this.calculator,
      checker: this.checker,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      fulfillmentHandlerCode: this.fulfillmentHandlerCode,
      id: this.id,
      languageCode: PatchValue.set(value),
      name: this.name,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ShippingMethodPatch withName(String value) {
    return ShippingMethodPatch(
      calculator: this.calculator,
      checker: this.checker,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      fulfillmentHandlerCode: this.fulfillmentHandlerCode,
      id: this.id,
      languageCode: this.languageCode,
      name: PatchValue.set(value),
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ShippingMethodPatch withTranslations(List<ShippingMethodTranslation> value) {
    return ShippingMethodPatch(
      calculator: this.calculator,
      checker: this.checker,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      fulfillmentHandlerCode: this.fulfillmentHandlerCode,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      translations: PatchValue.set(value),
      updatedAt: this.updatedAt,
    );
  }

  ShippingMethodPatch withUpdatedAt(DateTime value) {
    return ShippingMethodPatch(
      calculator: this.calculator,
      checker: this.checker,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      fulfillmentHandlerCode: this.fulfillmentHandlerCode,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      translations: this.translations,
      updatedAt: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return calculator.isUnchanged &&
        checker.isUnchanged &&
        code.isUnchanged &&
        createdAt.isUnchanged &&
        customFields.isUnchanged &&
        description.isUnchanged &&
        fulfillmentHandlerCode.isUnchanged &&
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
    for (final pointer in this.calculator.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ShippingMethod.calculatorPointer
            : '${ShippingMethod.calculatorPointer}$pointer',
      );
    }
    for (final pointer in this.checker.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ShippingMethod.checkerPointer
            : '${ShippingMethod.checkerPointer}$pointer',
      );
    }
    for (final pointer in this.code.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ShippingMethod.codePointer
            : '${ShippingMethod.codePointer}$pointer',
      );
    }
    for (final pointer in this.createdAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ShippingMethod.createdAtPointer
            : '${ShippingMethod.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.customFields.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ShippingMethod.customFieldsPointer
            : '${ShippingMethod.customFieldsPointer}$pointer',
      );
    }
    for (final pointer in this.description.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ShippingMethod.descriptionPointer
            : '${ShippingMethod.descriptionPointer}$pointer',
      );
    }
    for (final pointer in this.fulfillmentHandlerCode.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ShippingMethod.fulfillmentHandlerCodePointer
            : '${ShippingMethod.fulfillmentHandlerCodePointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ShippingMethod.idPointer
            : '${ShippingMethod.idPointer}$pointer',
      );
    }
    for (final pointer in this.languageCode.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ShippingMethod.languageCodePointer
            : '${ShippingMethod.languageCodePointer}$pointer',
      );
    }
    for (final pointer in this.name.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ShippingMethod.namePointer
            : '${ShippingMethod.namePointer}$pointer',
      );
    }
    for (final pointer in this.translations.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ShippingMethod.translationsPointer
            : '${ShippingMethod.translationsPointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ShippingMethod.updatedAtPointer
            : '${ShippingMethod.updatedAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  ShippingMethod apply(covariant ShippingMethod target) {
    if (isEmpty) return target;
    return target.copyWith(
      calculator: this.calculator.isUnchanged
          ? target.calculator
          : this.calculator.valueOrNull,
      checker: this.checker.isUnchanged
          ? target.checker
          : this.checker.valueOrNull,
      code: this.code.isUnchanged ? target.code : this.code.valueOrNull,
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
      customFields: this.customFields.isUnchanged
          ? target.customFields
          : this.customFields.valueOrNull,
      description: this.description.isUnchanged
          ? target.description
          : this.description.valueOrNull,
      fulfillmentHandlerCode: this.fulfillmentHandlerCode.isUnchanged
          ? target.fulfillmentHandlerCode
          : this.fulfillmentHandlerCode.valueOrNull,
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
  ShippingMethodPatch compose(ZorphyPatch<ShippingMethod> next) {
    if (next.isEmpty) return this;
    if (next is! ShippingMethodPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'ShippingMethodPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return ShippingMethodPatch(
      calculator: next.calculator.isUnchanged
          ? this.calculator
          : next.calculator,
      checker: next.checker.isUnchanged ? this.checker : next.checker,
      code: next.code.isUnchanged ? this.code : next.code,
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      customFields: next.customFields.isUnchanged
          ? this.customFields
          : next.customFields,
      description: next.description.isUnchanged
          ? this.description
          : next.description,
      fulfillmentHandlerCode: next.fulfillmentHandlerCode.isUnchanged
          ? this.fulfillmentHandlerCode
          : next.fulfillmentHandlerCode,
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
  ShippingMethodPatch invert(ShippingMethod before) {
    return ShippingMethodPatch(
      calculator: this.calculator.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.calculator),
      checker: this.checker.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.checker),
      code: this.code.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.code),
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
      customFields: this.customFields.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.customFields),
      description: this.description.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.description),
      fulfillmentHandlerCode: this.fulfillmentHandlerCode.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.fulfillmentHandlerCode),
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
    if (this.calculator.isSet)
      wire['calculator'] = this.calculator.valueOrNull?.toWire();
    if (this.checker.isSet)
      wire['checker'] = this.checker.valueOrNull?.toWire();
    if (this.code.isSet) wire['code'] = this.code.valueOrNull;
    if (this.createdAt.isSet)
      wire['createdAt'] = this.createdAt.valueOrNull?.toIso8601String();
    if (this.customFields.isSet)
      wire['customFields'] = this.customFields.valueOrNull;
    if (this.description.isSet)
      wire['description'] = this.description.valueOrNull;
    if (this.fulfillmentHandlerCode.isSet)
      wire['fulfillmentHandlerCode'] = this.fulfillmentHandlerCode.valueOrNull;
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
      'entityType': 'ShippingMethod',
      'patchKind': 'ShippingMethod',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static ShippingMethodPatch diff(
    ShippingMethod previous,
    ShippingMethod next,
  ) {
    if (identical(previous, next)) return ShippingMethodPatch();
    final patch_calculator = previous.calculator != next.calculator
        ? PatchValue<ConfigurableOperation>.set(next.calculator)
        : const PatchValue<ConfigurableOperation>.unchanged();
    final patch_checker = previous.checker != next.checker
        ? PatchValue<ConfigurableOperation>.set(next.checker)
        : const PatchValue<ConfigurableOperation>.unchanged();
    final patch_code = previous.code != next.code
        ? PatchValue<String>.set(next.code)
        : const PatchValue<String>.unchanged();
    final patch_createdAt = previous.createdAt != next.createdAt
        ? PatchValue<DateTime>.set(next.createdAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_customFields = previous.customFields != next.customFields
        ? PatchValue<Object?>.set(next.customFields)
        : const PatchValue<Object?>.unchanged();
    final patch_description = previous.description != next.description
        ? PatchValue<String>.set(next.description)
        : const PatchValue<String>.unchanged();
    final patch_fulfillmentHandlerCode =
        previous.fulfillmentHandlerCode != next.fulfillmentHandlerCode
        ? PatchValue<String>.set(next.fulfillmentHandlerCode)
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
        ? PatchValue<List<ShippingMethodTranslation>>.set(next.translations)
        : const PatchValue<List<ShippingMethodTranslation>>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    return ShippingMethodPatch(
      calculator: patch_calculator,
      checker: patch_checker,
      code: patch_code,
      createdAt: patch_createdAt,
      customFields: patch_customFields,
      description: patch_description,
      fulfillmentHandlerCode: patch_fulfillmentHandlerCode,
      id: patch_id,
      languageCode: patch_languageCode,
      name: patch_name,
      translations: patch_translations,
      updatedAt: patch_updatedAt,
    );
  }

  static ZorphyBoundaryResult<ShippingMethodPatch> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<ConfigurableOperation>? calculatorValue;
    if (ops != null && ops.containsKey('calculator')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['calculator'],
        '$prefix/calculator',
        violations,
      );
      calculatorValue = (() {
        final calculatorDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/calculator',
            violations,
          );
          return map == null
              ? null
              : ConfigurableOperation.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<ConfigurableOperation?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(
                      error.violations,
                      '$prefix/calculator',
                    ),
                  );
                  return null;
                });
        })();
        return calculatorDecoded == null
            ? null
            : PatchValue<ConfigurableOperation>.set(calculatorDecoded);
      })();
    }
    PatchValue<ConfigurableOperation>? checkerValue;
    if (ops != null && ops.containsKey('checker')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['checker'],
        '$prefix/checker',
        violations,
      );
      checkerValue = (() {
        final checkerDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/checker',
            violations,
          );
          return map == null
              ? null
              : ConfigurableOperation.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<ConfigurableOperation?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(error.violations, '$prefix/checker'),
                  );
                  return null;
                });
        })();
        return checkerDecoded == null
            ? null
            : PatchValue<ConfigurableOperation>.set(checkerDecoded);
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
    PatchValue<String>? descriptionValue;
    if (ops != null && ops.containsKey('description')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['description'],
        '$prefix/description',
        violations,
      );
      descriptionValue = (() {
        final descriptionDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/description',
          violations,
        );
        return descriptionDecoded == null
            ? null
            : PatchValue<String>.set(descriptionDecoded);
      })();
    }
    PatchValue<String>? fulfillmentHandlerCodeValue;
    if (ops != null && ops.containsKey('fulfillmentHandlerCode')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['fulfillmentHandlerCode'],
        '$prefix/fulfillmentHandlerCode',
        violations,
      );
      fulfillmentHandlerCodeValue = (() {
        final fulfillmentHandlerCodeDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/fulfillmentHandlerCode',
          violations,
        );
        return fulfillmentHandlerCodeDecoded == null
            ? null
            : PatchValue<String>.set(fulfillmentHandlerCodeDecoded);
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
    PatchValue<List<ShippingMethodTranslation>>? translationsValue;
    if (ops != null && ops.containsKey('translations')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['translations'],
        '$prefix/translations',
        violations,
      );
      translationsValue = (() {
        final translationsDecoded =
            ZorphyPatchWire.listValue<ShippingMethodTranslation>(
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
                    : ShippingMethodTranslation.fromWire(
                        map,
                        mode: mode,
                        maxDepth: maxDepth,
                        depth: (depth) + 1,
                      ).fold<ShippingMethodTranslation?>((decoded) => decoded, (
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
            : PatchValue<List<ShippingMethodTranslation>>.set(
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
      return BoundaryErr<ShippingMethodPatch>(
        targetType: 'ShippingMethodPatch',
        violations: violations,
      );
    }
    return BoundaryOk<ShippingMethodPatch>(
      ShippingMethodPatch(
        calculator:
            calculatorValue ??
            const PatchValue<ConfigurableOperation>.unchanged(),
        checker:
            checkerValue ?? const PatchValue<ConfigurableOperation>.unchanged(),
        code: codeValue ?? const PatchValue<String>.unchanged(),
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        customFields:
            customFieldsValue ?? const PatchValue<Object?>.unchanged(),
        description: descriptionValue ?? const PatchValue<String>.unchanged(),
        fulfillmentHandlerCode:
            fulfillmentHandlerCodeValue ?? const PatchValue<String>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        languageCode:
            languageCodeValue ?? const PatchValue<LanguageCode>.unchanged(),
        name: nameValue ?? const PatchValue<String>.unchanged(),
        translations:
            translationsValue ??
            const PatchValue<List<ShippingMethodTranslation>>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
      ),
    );
  }
}

class ShippingMethodMockData {
  ShippingMethodMockData._();

  static ShippingMethod single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ShippingMethodMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ShippingMethod.fromTrusted(
      calculator: ConfigurableOperationMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
      checker: ConfigurableOperationMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
      code: 'code-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      description: 'description-${seed}',
      fulfillmentHandlerCode: 'fulfillmenthandlercode-${seed}',
      id: 'id-${seed}',
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      name: 'name-${seed}',
      translations: [
        ?ShippingMethodTranslationMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static ShippingMethod? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ShippingMethod> list({int count = 10}) {
    return List<ShippingMethod>.generate(count, (index) => single(seed: index));
  }

  static ShippingMethodPatch samplePatch() {
    var patch = ShippingMethodPatch();
    patch = patch.withCode('code-${0}');
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withDescription('description-${0}');
    patch = patch.withFulfillmentHandlerCode('fulfillmenthandlercode-${0}');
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

class ShippingMethodWireFixtures {
  ShippingMethodWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ShippingMethodMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('calculator'));
    maps.add(Map<String, Object?>.of(base)..remove('checker'));
    maps.add(Map<String, Object?>.of(base)..remove('code'));
    maps.add(Map<String, Object?>.of(base)..['code'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('description'));
    maps.add(Map<String, Object?>.of(base)..['description'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('fulfillmentHandlerCode'));
    maps.add(Map<String, Object?>.of(base)..['fulfillmentHandlerCode'] = 12345);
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

/// Typed lenses over [ShippingMethod] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ShippingMethod.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ShippingMethodLenses {
  const ShippingMethodLenses();

  ZorphyLens<ShippingMethod, ConfigurableOperation> get calculator =>
      const ZorphyLens<ShippingMethod, ConfigurableOperation>(
        path: ShippingMethod.calculatorPointer,
        get: _getCalculator,
        set: _setCalculator,
      );

  static ConfigurableOperation _getCalculator(ShippingMethod root) =>
      root.calculator;

  static ShippingMethod _setCalculator(
    ShippingMethod root,
    ConfigurableOperation value,
  ) => root.copyWith(calculator: value);

  ZorphyLens<ShippingMethod, ConfigurableOperation> get checker =>
      const ZorphyLens<ShippingMethod, ConfigurableOperation>(
        path: ShippingMethod.checkerPointer,
        get: _getChecker,
        set: _setChecker,
      );

  static ConfigurableOperation _getChecker(ShippingMethod root) => root.checker;

  static ShippingMethod _setChecker(
    ShippingMethod root,
    ConfigurableOperation value,
  ) => root.copyWith(checker: value);

  ZorphyLens<ShippingMethod, String> get code =>
      const ZorphyLens<ShippingMethod, String>(
        path: ShippingMethod.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(ShippingMethod root) => root.code;

  static ShippingMethod _setCode(ShippingMethod root, String value) =>
      root.copyWith(code: value);

  ZorphyLens<ShippingMethod, DateTime> get createdAt =>
      const ZorphyLens<ShippingMethod, DateTime>(
        path: ShippingMethod.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(ShippingMethod root) => root.createdAt;

  static ShippingMethod _setCreatedAt(ShippingMethod root, DateTime value) =>
      root.copyWith(createdAt: value);

  ZorphyLens<ShippingMethod, Object?> get customFields =>
      const ZorphyLens<ShippingMethod, Object?>(
        path: ShippingMethod.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static Object? _getCustomFields(ShippingMethod root) => root.customFields;

  static ShippingMethod _setCustomFields(ShippingMethod root, Object? value) =>
      root.copyWith(customFields: value);

  ZorphyLens<ShippingMethod, String> get description =>
      const ZorphyLens<ShippingMethod, String>(
        path: ShippingMethod.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static String _getDescription(ShippingMethod root) => root.description;

  static ShippingMethod _setDescription(ShippingMethod root, String value) =>
      root.copyWith(description: value);

  ZorphyLens<ShippingMethod, String> get fulfillmentHandlerCode =>
      const ZorphyLens<ShippingMethod, String>(
        path: ShippingMethod.fulfillmentHandlerCodePointer,
        get: _getFulfillmentHandlerCode,
        set: _setFulfillmentHandlerCode,
      );

  static String _getFulfillmentHandlerCode(ShippingMethod root) =>
      root.fulfillmentHandlerCode;

  static ShippingMethod _setFulfillmentHandlerCode(
    ShippingMethod root,
    String value,
  ) => root.copyWith(fulfillmentHandlerCode: value);

  ZorphyLens<ShippingMethod, String> get id =>
      const ZorphyLens<ShippingMethod, String>(
        path: ShippingMethod.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(ShippingMethod root) => root.id;

  static ShippingMethod _setId(ShippingMethod root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<ShippingMethod, LanguageCode> get languageCode =>
      const ZorphyLens<ShippingMethod, LanguageCode>(
        path: ShippingMethod.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(ShippingMethod root) =>
      root.languageCode;

  static ShippingMethod _setLanguageCode(
    ShippingMethod root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<ShippingMethod, String> get name =>
      const ZorphyLens<ShippingMethod, String>(
        path: ShippingMethod.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(ShippingMethod root) => root.name;

  static ShippingMethod _setName(ShippingMethod root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<ShippingMethod, List<ShippingMethodTranslation>>
  get translations =>
      const ZorphyLens<ShippingMethod, List<ShippingMethodTranslation>>(
        path: ShippingMethod.translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static List<ShippingMethodTranslation> _getTranslations(
    ShippingMethod root,
  ) => root.translations;

  static ShippingMethod _setTranslations(
    ShippingMethod root,
    List<ShippingMethodTranslation> value,
  ) => root.copyWith(translations: value);

  ZorphyLens<ShippingMethod, DateTime> get updatedAt =>
      const ZorphyLens<ShippingMethod, DateTime>(
        path: ShippingMethod.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(ShippingMethod root) => root.updatedAt;

  static ShippingMethod _setUpdatedAt(ShippingMethod root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [ShippingMethod] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ShippingMethodFields.all`.
abstract final class ShippingMethodFields {
  static const ZorphyField<ShippingMethod, ConfigurableOperation> calculator =
      ZorphyField<ShippingMethod, ConfigurableOperation>(
        name: 'calculator',
        jsonKey: 'calculator',
        pointer: ShippingMethod.calculatorPointer,
        get: _getCalculator,
        set: _setCalculator,
      );

  static const ZorphyField<ShippingMethod, ConfigurableOperation> checker =
      ZorphyField<ShippingMethod, ConfigurableOperation>(
        name: 'checker',
        jsonKey: 'checker',
        pointer: ShippingMethod.checkerPointer,
        get: _getChecker,
        set: _setChecker,
      );

  static const ZorphyField<ShippingMethod, String> code =
      ZorphyField<ShippingMethod, String>(
        name: 'code',
        jsonKey: 'code',
        pointer: ShippingMethod.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static const ZorphyField<ShippingMethod, DateTime> createdAt =
      ZorphyField<ShippingMethod, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: ShippingMethod.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<ShippingMethod, Object?> customFields =
      ZorphyField<ShippingMethod, Object?>(
        name: 'customFields',
        jsonKey: 'customFields',
        pointer: ShippingMethod.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static const ZorphyField<ShippingMethod, String> description =
      ZorphyField<ShippingMethod, String>(
        name: 'description',
        jsonKey: 'description',
        pointer: ShippingMethod.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static const ZorphyField<ShippingMethod, String> fulfillmentHandlerCode =
      ZorphyField<ShippingMethod, String>(
        name: 'fulfillmentHandlerCode',
        jsonKey: 'fulfillmentHandlerCode',
        pointer: ShippingMethod.fulfillmentHandlerCodePointer,
        get: _getFulfillmentHandlerCode,
        set: _setFulfillmentHandlerCode,
      );

  static const ZorphyField<ShippingMethod, String> id =
      ZorphyField<ShippingMethod, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: ShippingMethod.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<ShippingMethod, LanguageCode> languageCode =
      ZorphyField<ShippingMethod, LanguageCode>(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer: ShippingMethod.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static const ZorphyField<ShippingMethod, String> name =
      ZorphyField<ShippingMethod, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: ShippingMethod.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<ShippingMethod, List<ShippingMethodTranslation>>
  translations = ZorphyField<ShippingMethod, List<ShippingMethodTranslation>>(
    name: 'translations',
    jsonKey: 'translations',
    pointer: ShippingMethod.translationsPointer,
    get: _getTranslations,
    set: _setTranslations,
  );

  static const ZorphyField<ShippingMethod, DateTime> updatedAt =
      ZorphyField<ShippingMethod, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: ShippingMethod.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<ShippingMethod, Object?>> all =
      List.unmodifiable([
        calculator.asObject,
        checker.asObject,
        code.asObject,
        createdAt.asObject,
        customFields.asObject,
        description.asObject,
        fulfillmentHandlerCode.asObject,
        id.asObject,
        languageCode.asObject,
        name.asObject,
        translations.asObject,
        updatedAt.asObject,
      ]);

  static ConfigurableOperation _getCalculator(ShippingMethod root) =>
      root.calculator;

  static ShippingMethod _setCalculator(
    ShippingMethod root,
    ConfigurableOperation value,
  ) => root.copyWith(calculator: value);

  static ConfigurableOperation _getChecker(ShippingMethod root) => root.checker;

  static ShippingMethod _setChecker(
    ShippingMethod root,
    ConfigurableOperation value,
  ) => root.copyWith(checker: value);

  static String _getCode(ShippingMethod root) => root.code;

  static ShippingMethod _setCode(ShippingMethod root, String value) =>
      root.copyWith(code: value);

  static DateTime _getCreatedAt(ShippingMethod root) => root.createdAt;

  static ShippingMethod _setCreatedAt(ShippingMethod root, DateTime value) =>
      root.copyWith(createdAt: value);

  static Object? _getCustomFields(ShippingMethod root) => root.customFields;

  static ShippingMethod _setCustomFields(ShippingMethod root, Object? value) =>
      root.copyWith(customFields: value);

  static String _getDescription(ShippingMethod root) => root.description;

  static ShippingMethod _setDescription(ShippingMethod root, String value) =>
      root.copyWith(description: value);

  static String _getFulfillmentHandlerCode(ShippingMethod root) =>
      root.fulfillmentHandlerCode;

  static ShippingMethod _setFulfillmentHandlerCode(
    ShippingMethod root,
    String value,
  ) => root.copyWith(fulfillmentHandlerCode: value);

  static String _getId(ShippingMethod root) => root.id;

  static ShippingMethod _setId(ShippingMethod root, String value) =>
      root.copyWith(id: value);

  static LanguageCode _getLanguageCode(ShippingMethod root) =>
      root.languageCode;

  static ShippingMethod _setLanguageCode(
    ShippingMethod root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static String _getName(ShippingMethod root) => root.name;

  static ShippingMethod _setName(ShippingMethod root, String value) =>
      root.copyWith(name: value);

  static List<ShippingMethodTranslation> _getTranslations(
    ShippingMethod root,
  ) => root.translations;

  static ShippingMethod _setTranslations(
    ShippingMethod root,
    List<ShippingMethodTranslation> value,
  ) => root.copyWith(translations: value);

  static DateTime _getUpdatedAt(ShippingMethod root) => root.updatedAt;

  static ShippingMethod _setUpdatedAt(ShippingMethod root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// The reflection-free descriptor for [ShippingMethod] (issue #251).
final class _ShippingMethodDescriptor
    implements
        ZorphySingleKeyDescriptor<ShippingMethod>,
        ZorphyPatchWireDecodable<ShippingMethod>,
        ZorphyKeyMapDigestible<ShippingMethod>,
        ZorphySingleKeyDigestible<ShippingMethod> {
  const _ShippingMethodDescriptor._();

  static final List<ZorphyDescriptorField<ShippingMethod, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ShippingMethod, Object?>(
      'calculator',
      (entity) => entity.calculator,
      (entity, value) =>
          entity.copyWith(calculator: value as ConfigurableOperation),
    )),
    (ZorphyDescriptorField<ShippingMethod, Object?>(
      'checker',
      (entity) => entity.checker,
      (entity, value) =>
          entity.copyWith(checker: value as ConfigurableOperation),
    )),
    (ZorphyDescriptorField<ShippingMethod, Object?>(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
    (ZorphyDescriptorField<ShippingMethod, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<ShippingMethod, Object?>(
      'customFields',
      (entity) => entity.customFields,
      (entity, value) => entity.copyWith(customFields: value),
    )),
    (ZorphyDescriptorField<ShippingMethod, Object?>(
      'description',
      (entity) => entity.description,
      (entity, value) => entity.copyWith(description: value as String),
    )),
    (ZorphyDescriptorField<ShippingMethod, Object?>(
      'fulfillmentHandlerCode',
      (entity) => entity.fulfillmentHandlerCode,
      (entity, value) =>
          entity.copyWith(fulfillmentHandlerCode: value as String),
    )),
    (ZorphyDescriptorField<ShippingMethod, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<ShippingMethod, Object?>(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<ShippingMethod, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<ShippingMethod, Object?>(
      'translations',
      (entity) => entity.translations,
      (entity, value) => entity.copyWith(
        translations: value as List<ShippingMethodTranslation>,
      ),
    )),
    (ZorphyDescriptorField<ShippingMethod, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ShippingMethod.calculatorPointer,
    ShippingMethod.checkerPointer,
    ShippingMethod.codePointer,
    ShippingMethod.createdAtPointer,
    ShippingMethod.customFieldsPointer,
    ShippingMethod.descriptionPointer,
    ShippingMethod.fulfillmentHandlerCodePointer,
    ShippingMethod.idPointer,
    ShippingMethod.languageCodePointer,
    ShippingMethod.namePointer,
    ShippingMethod.translationsPointer,
    ShippingMethod.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ShippingMethod.calculatorPointer,
    ShippingMethod.checkerPointer,
    ShippingMethod.codePointer,
    ShippingMethod.createdAtPointer,
    ShippingMethod.customFieldsPointer,
    ShippingMethod.descriptionPointer,
    ShippingMethod.fulfillmentHandlerCodePointer,
    ShippingMethod.idPointer,
    ShippingMethod.languageCodePointer,
    ShippingMethod.namePointer,
    ShippingMethod.translationsPointer,
    ShippingMethod.updatedAtPointer,
  ];

  String get typeName {
    return 'ShippingMethod';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<ShippingMethod, Object?>> get principalKeyFields {
    return [
      ZorphyDescriptorField<ShippingMethod, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<ShippingMethod, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(ShippingMethod entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(ShippingMethod entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'ShippingMethod',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(ShippingMethod entity) {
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

  Object? keyComponent(ShippingMethod entity, String field) {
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
          path: ShippingMethod.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'ShippingMethod',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<ShippingMethod, Object?>> get fields {
    return [
      ZorphyDescriptorField<ShippingMethod, Object?>(
        'calculator',
        (entity) => entity.calculator,
        (entity, value) =>
            entity.copyWith(calculator: value as ConfigurableOperation),
      ),
      ZorphyDescriptorField<ShippingMethod, Object?>(
        'checker',
        (entity) => entity.checker,
        (entity, value) =>
            entity.copyWith(checker: value as ConfigurableOperation),
      ),
      ZorphyDescriptorField<ShippingMethod, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      ZorphyDescriptorField<ShippingMethod, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<ShippingMethod, Object?>(
        'customFields',
        (entity) => entity.customFields,
        (entity, value) => entity.copyWith(customFields: value),
      ),
      ZorphyDescriptorField<ShippingMethod, Object?>(
        'description',
        (entity) => entity.description,
        (entity, value) => entity.copyWith(description: value as String),
      ),
      ZorphyDescriptorField<ShippingMethod, Object?>(
        'fulfillmentHandlerCode',
        (entity) => entity.fulfillmentHandlerCode,
        (entity, value) =>
            entity.copyWith(fulfillmentHandlerCode: value as String),
      ),
      ZorphyDescriptorField<ShippingMethod, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<ShippingMethod, Object?>(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<ShippingMethod, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<ShippingMethod, Object?>(
        'translations',
        (entity) => entity.translations,
        (entity, value) => entity.copyWith(
          translations: value as List<ShippingMethodTranslation>,
        ),
      ),
      ZorphyDescriptorField<ShippingMethod, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  List<ZorphyIndex<ShippingMethod>> get indexes {
    return const <ZorphyIndex<ShippingMethod>>[];
  }

  ZorphyPatch<ShippingMethod> diff(
    ShippingMethod previous,
    ShippingMethod next,
  ) {
    return ShippingMethodPatch.diff(previous, next);
  }

  ShippingMethod applyPatch(
    ShippingMethod entity,
    ZorphyPatch<ShippingMethod> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(ShippingMethod entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ShippingMethod> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ShippingMethod.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<ShippingMethod>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return ShippingMethodPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<ShippingMethod>>>(
          (value) => BoundaryOk<ZorphyPatch<ShippingMethod>>(value),
          (error) => BoundaryErr<ZorphyPatch<ShippingMethod>>(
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

  Object principalKeyOf(ShippingMethod entity) {
    return entity.id;
  }

  ZorphyDescriptorField<ShippingMethod, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(
    ZorphyPatch<ShippingMethod> a,
    ZorphyPatch<ShippingMethod> b,
  ) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<ShippingMethod> composePatches(
    ZorphyPatch<ShippingMethod> base,
    ZorphyPatch<ShippingMethod> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<ShippingMethod, Object?>? _descriptorByPointer(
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
