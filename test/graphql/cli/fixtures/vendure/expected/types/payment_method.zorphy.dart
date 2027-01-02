// dart format width=80
part of 'payment_method.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class PaymentMethod
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  PaymentMethod.fromTrusted({
    this.checker,
    required this.code,
    required this.createdAt,
    this.customFields,
    required this.description,
    required this.enabled,
    required this.handler,
    required this.id,
    required this.name,
    required List<PaymentMethodTranslation> translations,
    required this.updatedAt,
  }) : translations = List<PaymentMethodTranslation>.unmodifiable(translations);

  final ConfigurableOperation? checker;

  final String code;

  final DateTime createdAt;

  final Object? customFields;

  final String description;

  final bool enabled;

  final ConfigurableOperation handler;

  final String id;

  final String name;

  final List<PaymentMethodTranslation> translations;

  final DateTime updatedAt;

  static const PaymentMethodLenses lenses = PaymentMethodLenses();

  static const ZorphySingleKeyDescriptor<PaymentMethod> descriptor =
      _PaymentMethodDescriptor._();

  static const String checkerPointer = '/checker';

  static const String codePointer = '/code';

  static const String createdAtPointer = '/createdAt';

  static const String customFieldsPointer = '/customFields';

  static const String descriptionPointer = '/description';

  static const String enabledPointer = '/enabled';

  static const String handlerPointer = '/handler';

  static const String idPointer = '/id';

  static const String namePointer = '/name';

  static const String translationsPointer = '/translations';

  static const String updatedAtPointer = '/updatedAt';

  PaymentMethodCopyWith get copyWith => _PaymentMethodCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PaymentMethod &&
        this.checker == other.checker &&
        this.code == other.code &&
        this.createdAt == other.createdAt &&
        this.customFields == other.customFields &&
        this.description == other.description &&
        this.enabled == other.enabled &&
        this.handler == other.handler &&
        this.id == other.id &&
        this.name == other.name &&
        ZorphyCollections.equals(this.translations, other.translations) &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([
    checker,
    code,
    createdAt,
    customFields,
    description,
    enabled,
    handler,
    id,
    name,
    ZorphyCollections.hash(translations),
    updatedAt,
  ]);

  @override
  String toString() =>
      'PaymentMethod(checker: ${checker}, code: ${code}, createdAt: ${createdAt}, customFields: ${customFields}, description: ${description}, enabled: ${enabled}, handler: ${handler}, id: ${id}, name: ${name}, translations: ${translations}, updatedAt: ${updatedAt})';

  String get principalKey => id;

  static ZorphyBoundaryResult<PaymentMethod> fromWire(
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
      return BoundaryErr<PaymentMethod>(
        targetType: 'PaymentMethod',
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
          'checker',
          'code',
          'createdAt',
          'customFields',
          'description',
          'enabled',
          'handler',
          'id',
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
    final Object? raw_checker = rawMap['checker'];
    ConfigurableOperation? _checker;
    if (raw_checker != null) {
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
    final Object? raw_enabled = rawMap['enabled'];
    final bool? _enabled = _boundaryAs<bool>(
      raw_enabled,
      enabledPointer,
      violations,
    );
    final Object? raw_handler = rawMap['handler'];
    ConfigurableOperation? _handler;
    final map_handler = _boundaryObject(
      raw_handler,
      handlerPointer,
      violations,
    );
    if (map_handler != null) {
      ConfigurableOperation.fromWire(
        map_handler,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _handler = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, handlerPointer),
        ),
      );
    }
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_translations = rawMap['translations'];
    List<PaymentMethodTranslation>? _translations;
    final list_translations = _boundaryList(
      raw_translations,
      translationsPointer,
      violations,
    );
    if (list_translations != null) {
      final decoded_translations = <PaymentMethodTranslation>[];
      for (var i = 0; i < list_translations.length; i++) {
        final path_translations = translationsPointer + '[$i]';
        final element_translations = _boundaryObject(
          list_translations[i],
          path_translations,
          violations,
        );
        if (element_translations != null) {
          PaymentMethodTranslation.fromWire(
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
      return BoundaryErr<PaymentMethod>(
        targetType: 'PaymentMethod',
        violations: violations,
      );
    }
    return BoundaryOk<PaymentMethod>(
      PaymentMethod.fromTrusted(
        checker: _checker,
        code: _code!,
        createdAt: _createdAt!,
        customFields: _customFields,
        description: _description!,
        enabled: _enabled!,
        handler: _handler!,
        id: _id!,
        name: _name!,
        translations: _translations!,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding PaymentMethod',
      );
    }
    final map = <String, Object?>{};
    final _checker = this.checker;
    if (_checker != null) {
      map['checker'] = _checker.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    map['code'] = this.code;
    map['createdAt'] = this.createdAt.toIso8601String();
    final _customFields = this.customFields;
    if (_customFields != null) {
      map['customFields'] = _customFields;
    }
    map['description'] = this.description;
    map['enabled'] = this.enabled;
    map['handler'] = this.handler.toWire(depth: depth + 1, maxDepth: maxDepth);
    map['id'] = this.id;
    map['name'] = this.name;
    map['translations'] = this.translations
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<PaymentMethod> fromJson(
    Map<String, dynamic> json,
  ) {
    return PaymentMethod.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [PaymentMethod].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<PaymentMethod, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      checkerPointer => ZorphyLens<PaymentMethod, Object?>(
        path: checkerPointer,
        get: (root) => root.checker,
        set: (root, value) =>
            root.copyWith(checker: value as ConfigurableOperation?),
      ),
      codePointer => ZorphyLens<PaymentMethod, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as String),
      ),
      createdAtPointer => ZorphyLens<PaymentMethod, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      customFieldsPointer => ZorphyLens<PaymentMethod, Object?>(
        path: customFieldsPointer,
        get: (root) => root.customFields,
        set: (root, value) => root.copyWith(customFields: value),
      ),
      descriptionPointer => ZorphyLens<PaymentMethod, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) => root.copyWith(description: value as String),
      ),
      enabledPointer => ZorphyLens<PaymentMethod, Object?>(
        path: enabledPointer,
        get: (root) => root.enabled,
        set: (root, value) => root.copyWith(enabled: value as bool),
      ),
      handlerPointer => ZorphyLens<PaymentMethod, Object?>(
        path: handlerPointer,
        get: (root) => root.handler,
        set: (root, value) =>
            root.copyWith(handler: value as ConfigurableOperation),
      ),
      idPointer => ZorphyLens<PaymentMethod, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      namePointer => ZorphyLens<PaymentMethod, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      translationsPointer => ZorphyLens<PaymentMethod, Object?>(
        path: translationsPointer,
        get: (root) => root.translations,
        set: (root, value) => root.copyWith(
          translations: value as List<PaymentMethodTranslation>,
        ),
      ),
      updatedAtPointer => ZorphyLens<PaymentMethod, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class PaymentMethodCopyWith {
  PaymentMethod call({
    Object? checker = _sentinel,
    String? code,
    DateTime? createdAt,
    Object? customFields = _sentinel,
    String? description,
    bool? enabled,
    ConfigurableOperation? handler,
    String? id,
    String? name,
    List<PaymentMethodTranslation>? translations,
    DateTime? updatedAt,
  });
}

final class _PaymentMethodCopyWith implements PaymentMethodCopyWith {
  const _PaymentMethodCopyWith(this._value);

  final PaymentMethod _value;

  @override
  PaymentMethod call({
    Object? checker = _sentinel,
    Object? code,
    Object? createdAt,
    Object? customFields = _sentinel,
    Object? description,
    Object? enabled,
    Object? handler,
    Object? id,
    Object? name,
    Object? translations,
    Object? updatedAt,
  }) {
    _value;
    return PaymentMethod.fromTrusted(
      checker: _zorphyCopyWithIdentical(checker, _sentinel)
          ? _value.checker
          : checker as ConfigurableOperation?,
      code: code == null ? _value.code : code as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      customFields: _zorphyCopyWithIdentical(customFields, _sentinel)
          ? _value.customFields
          : customFields,
      description: description == null
          ? _value.description
          : description as String,
      enabled: enabled == null ? _value.enabled : enabled as bool,
      handler: handler == null
          ? _value.handler
          : handler as ConfigurableOperation,
      id: id == null ? _value.id : id as String,
      name: name == null ? _value.name : name as String,
      translations: translations == null
          ? _value.translations
          : translations as List<PaymentMethodTranslation>,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

final class PaymentMethodPatch implements ZorphyPatch<PaymentMethod> {
  PaymentMethodPatch({
    PatchValue<ConfigurableOperation?> checker = const PatchValue.unchanged(),
    PatchValue<String> code = const PatchValue.unchanged(),
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<Object?> customFields = const PatchValue.unchanged(),
    PatchValue<String> description = const PatchValue.unchanged(),
    PatchValue<bool> enabled = const PatchValue.unchanged(),
    PatchValue<ConfigurableOperation> handler = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<String> name = const PatchValue.unchanged(),
    PatchValue<List<PaymentMethodTranslation>> translations =
        const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
  }) : checker = checker,
       code = code,
       createdAt = createdAt,
       customFields = customFields,
       description = description,
       enabled = enabled,
       handler = handler,
       id = id,
       name = name,
       translations = translations,
       updatedAt = updatedAt;

  final PatchValue<ConfigurableOperation?> checker;

  final PatchValue<String> code;

  final PatchValue<DateTime> createdAt;

  final PatchValue<Object?> customFields;

  final PatchValue<String> description;

  final PatchValue<bool> enabled;

  final PatchValue<ConfigurableOperation> handler;

  final PatchValue<String> id;

  final PatchValue<String> name;

  final PatchValue<List<PaymentMethodTranslation>> translations;

  final PatchValue<DateTime> updatedAt;

  PaymentMethodPatch withChecker(ConfigurableOperation? value) {
    return PaymentMethodPatch(
      checker: PatchValue.set(value),
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      enabled: this.enabled,
      handler: this.handler,
      id: this.id,
      name: this.name,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  PaymentMethodPatch withCode(String value) {
    return PaymentMethodPatch(
      checker: this.checker,
      code: PatchValue.set(value),
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      enabled: this.enabled,
      handler: this.handler,
      id: this.id,
      name: this.name,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  PaymentMethodPatch withCreatedAt(DateTime value) {
    return PaymentMethodPatch(
      checker: this.checker,
      code: this.code,
      createdAt: PatchValue.set(value),
      customFields: this.customFields,
      description: this.description,
      enabled: this.enabled,
      handler: this.handler,
      id: this.id,
      name: this.name,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  PaymentMethodPatch withCustomFields(Object? value) {
    return PaymentMethodPatch(
      checker: this.checker,
      code: this.code,
      createdAt: this.createdAt,
      customFields: PatchValue.set(value),
      description: this.description,
      enabled: this.enabled,
      handler: this.handler,
      id: this.id,
      name: this.name,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  PaymentMethodPatch withDescription(String value) {
    return PaymentMethodPatch(
      checker: this.checker,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: PatchValue.set(value),
      enabled: this.enabled,
      handler: this.handler,
      id: this.id,
      name: this.name,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  PaymentMethodPatch withEnabled(bool value) {
    return PaymentMethodPatch(
      checker: this.checker,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      enabled: PatchValue.set(value),
      handler: this.handler,
      id: this.id,
      name: this.name,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  PaymentMethodPatch withHandler(ConfigurableOperation value) {
    return PaymentMethodPatch(
      checker: this.checker,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      enabled: this.enabled,
      handler: PatchValue.set(value),
      id: this.id,
      name: this.name,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  PaymentMethodPatch withId(String value) {
    return PaymentMethodPatch(
      checker: this.checker,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      enabled: this.enabled,
      handler: this.handler,
      id: PatchValue.set(value),
      name: this.name,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  PaymentMethodPatch withName(String value) {
    return PaymentMethodPatch(
      checker: this.checker,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      enabled: this.enabled,
      handler: this.handler,
      id: this.id,
      name: PatchValue.set(value),
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  PaymentMethodPatch withTranslations(List<PaymentMethodTranslation> value) {
    return PaymentMethodPatch(
      checker: this.checker,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      enabled: this.enabled,
      handler: this.handler,
      id: this.id,
      name: this.name,
      translations: PatchValue.set(value),
      updatedAt: this.updatedAt,
    );
  }

  PaymentMethodPatch withUpdatedAt(DateTime value) {
    return PaymentMethodPatch(
      checker: this.checker,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      enabled: this.enabled,
      handler: this.handler,
      id: this.id,
      name: this.name,
      translations: this.translations,
      updatedAt: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return checker.isUnchanged &&
        code.isUnchanged &&
        createdAt.isUnchanged &&
        customFields.isUnchanged &&
        description.isUnchanged &&
        enabled.isUnchanged &&
        handler.isUnchanged &&
        id.isUnchanged &&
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
    for (final pointer in this.checker.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? PaymentMethod.checkerPointer
            : '${PaymentMethod.checkerPointer}$pointer',
      );
    }
    for (final pointer in this.code.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? PaymentMethod.codePointer
            : '${PaymentMethod.codePointer}$pointer',
      );
    }
    for (final pointer in this.createdAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? PaymentMethod.createdAtPointer
            : '${PaymentMethod.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.customFields.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? PaymentMethod.customFieldsPointer
            : '${PaymentMethod.customFieldsPointer}$pointer',
      );
    }
    for (final pointer in this.description.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? PaymentMethod.descriptionPointer
            : '${PaymentMethod.descriptionPointer}$pointer',
      );
    }
    for (final pointer in this.enabled.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? PaymentMethod.enabledPointer
            : '${PaymentMethod.enabledPointer}$pointer',
      );
    }
    for (final pointer in this.handler.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? PaymentMethod.handlerPointer
            : '${PaymentMethod.handlerPointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? PaymentMethod.idPointer
            : '${PaymentMethod.idPointer}$pointer',
      );
    }
    for (final pointer in this.name.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? PaymentMethod.namePointer
            : '${PaymentMethod.namePointer}$pointer',
      );
    }
    for (final pointer in this.translations.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? PaymentMethod.translationsPointer
            : '${PaymentMethod.translationsPointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? PaymentMethod.updatedAtPointer
            : '${PaymentMethod.updatedAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  PaymentMethod apply(covariant PaymentMethod target) {
    if (isEmpty) return target;
    return target.copyWith(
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
      enabled: this.enabled.isUnchanged
          ? target.enabled
          : this.enabled.valueOrNull,
      handler: this.handler.isUnchanged
          ? target.handler
          : this.handler.valueOrNull,
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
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
  PaymentMethodPatch compose(ZorphyPatch<PaymentMethod> next) {
    if (next.isEmpty) return this;
    if (next is! PaymentMethodPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'PaymentMethodPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return PaymentMethodPatch(
      checker: next.checker.isUnchanged ? this.checker : next.checker,
      code: next.code.isUnchanged ? this.code : next.code,
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      customFields: next.customFields.isUnchanged
          ? this.customFields
          : next.customFields,
      description: next.description.isUnchanged
          ? this.description
          : next.description,
      enabled: next.enabled.isUnchanged ? this.enabled : next.enabled,
      handler: next.handler.isUnchanged ? this.handler : next.handler,
      id: next.id.isUnchanged ? this.id : next.id,
      name: next.name.isUnchanged ? this.name : next.name,
      translations: next.translations.isUnchanged
          ? this.translations
          : next.translations,
      updatedAt: next.updatedAt.isUnchanged ? this.updatedAt : next.updatedAt,
    );
  }

  @override
  PaymentMethodPatch invert(PaymentMethod before) {
    return PaymentMethodPatch(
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
      enabled: this.enabled.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.enabled),
      handler: this.handler.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.handler),
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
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
    if (this.checker.isSet)
      wire['checker'] = this.checker.valueOrNull?.toWire();
    if (this.code.isSet) wire['code'] = this.code.valueOrNull;
    if (this.createdAt.isSet)
      wire['createdAt'] = this.createdAt.valueOrNull?.toIso8601String();
    if (this.customFields.isSet)
      wire['customFields'] = this.customFields.valueOrNull;
    if (this.description.isSet)
      wire['description'] = this.description.valueOrNull;
    if (this.enabled.isSet) wire['enabled'] = this.enabled.valueOrNull;
    if (this.handler.isSet)
      wire['handler'] = this.handler.valueOrNull?.toWire();
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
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
      'entityType': 'PaymentMethod',
      'patchKind': 'PaymentMethod',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static PaymentMethodPatch diff(PaymentMethod previous, PaymentMethod next) {
    if (identical(previous, next)) return PaymentMethodPatch();
    final patch_checker = previous.checker != next.checker
        ? PatchValue<ConfigurableOperation?>.set(next.checker)
        : const PatchValue<ConfigurableOperation?>.unchanged();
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
    final patch_enabled = previous.enabled != next.enabled
        ? PatchValue<bool>.set(next.enabled)
        : const PatchValue<bool>.unchanged();
    final patch_handler = previous.handler != next.handler
        ? PatchValue<ConfigurableOperation>.set(next.handler)
        : const PatchValue<ConfigurableOperation>.unchanged();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_name = previous.name != next.name
        ? PatchValue<String>.set(next.name)
        : const PatchValue<String>.unchanged();
    final patch_translations =
        !zorphyCollectionEquals(previous.translations, next.translations)
        ? PatchValue<List<PaymentMethodTranslation>>.set(next.translations)
        : const PatchValue<List<PaymentMethodTranslation>>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    return PaymentMethodPatch(
      checker: patch_checker,
      code: patch_code,
      createdAt: patch_createdAt,
      customFields: patch_customFields,
      description: patch_description,
      enabled: patch_enabled,
      handler: patch_handler,
      id: patch_id,
      name: patch_name,
      translations: patch_translations,
      updatedAt: patch_updatedAt,
    );
  }

  static ZorphyBoundaryResult<PaymentMethodPatch> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<ConfigurableOperation?>? checkerValue;
    if (ops != null && ops.containsKey('checker')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['checker'],
        '$prefix/checker',
        violations,
      );
      checkerValue = (() {
        if (rawValue == null)
          return PatchValue<ConfigurableOperation?>.set(null);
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
            : PatchValue<ConfigurableOperation?>.set(checkerDecoded);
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
    PatchValue<ConfigurableOperation>? handlerValue;
    if (ops != null && ops.containsKey('handler')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['handler'],
        '$prefix/handler',
        violations,
      );
      handlerValue = (() {
        final handlerDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/handler',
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
                    ZorphyPatchWire.prefix(error.violations, '$prefix/handler'),
                  );
                  return null;
                });
        })();
        return handlerDecoded == null
            ? null
            : PatchValue<ConfigurableOperation>.set(handlerDecoded);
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
    PatchValue<List<PaymentMethodTranslation>>? translationsValue;
    if (ops != null && ops.containsKey('translations')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['translations'],
        '$prefix/translations',
        violations,
      );
      translationsValue = (() {
        final translationsDecoded =
            ZorphyPatchWire.listValue<PaymentMethodTranslation>(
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
                    : PaymentMethodTranslation.fromWire(
                        map,
                        mode: mode,
                        maxDepth: maxDepth,
                        depth: (depth) + 1,
                      ).fold<PaymentMethodTranslation?>((decoded) => decoded, (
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
            : PatchValue<List<PaymentMethodTranslation>>.set(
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
      return BoundaryErr<PaymentMethodPatch>(
        targetType: 'PaymentMethodPatch',
        violations: violations,
      );
    }
    return BoundaryOk<PaymentMethodPatch>(
      PaymentMethodPatch(
        checker:
            checkerValue ??
            const PatchValue<ConfigurableOperation?>.unchanged(),
        code: codeValue ?? const PatchValue<String>.unchanged(),
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        customFields:
            customFieldsValue ?? const PatchValue<Object?>.unchanged(),
        description: descriptionValue ?? const PatchValue<String>.unchanged(),
        enabled: enabledValue ?? const PatchValue<bool>.unchanged(),
        handler:
            handlerValue ?? const PatchValue<ConfigurableOperation>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        name: nameValue ?? const PatchValue<String>.unchanged(),
        translations:
            translationsValue ??
            const PatchValue<List<PaymentMethodTranslation>>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
      ),
    );
  }
}

class PaymentMethodMockData {
  PaymentMethodMockData._();

  static PaymentMethod single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'PaymentMethodMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return PaymentMethod.fromTrusted(
      checker: ConfigurableOperationMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      code: 'code-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      description: 'description-${seed}',
      enabled: (seed + 465) % 2 == 0,
      handler: ConfigurableOperationMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
      id: 'id-${seed}',
      name: 'name-${seed}',
      translations: [
        ?PaymentMethodTranslationMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static PaymentMethod? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<PaymentMethod> list({int count = 10}) {
    return List<PaymentMethod>.generate(count, (index) => single(seed: index));
  }

  static PaymentMethodPatch samplePatch() {
    var patch = PaymentMethodPatch();
    patch = patch.withCode('code-${0}');
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withDescription('description-${0}');
    patch = patch.withEnabled((0 + 465) % 2 == 0);
    patch = patch.withId('id-${0}');
    patch = patch.withName('name-${0}');
    patch = patch.withUpdatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 334)),
    );
    return patch;
  }
}

class PaymentMethodWireFixtures {
  PaymentMethodWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return PaymentMethodMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('code'));
    maps.add(Map<String, Object?>.of(base)..['code'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('description'));
    maps.add(Map<String, Object?>.of(base)..['description'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('enabled'));
    maps.add(Map<String, Object?>.of(base)..['enabled'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..remove('handler'));
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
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

/// Typed lenses over [PaymentMethod] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `PaymentMethod.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class PaymentMethodLenses {
  const PaymentMethodLenses();

  ZorphyLens<PaymentMethod, ConfigurableOperation?> get checker =>
      const ZorphyLens<PaymentMethod, ConfigurableOperation?>(
        path: PaymentMethod.checkerPointer,
        get: _getChecker,
        set: _setChecker,
      );

  static ConfigurableOperation? _getChecker(PaymentMethod root) => root.checker;

  static PaymentMethod _setChecker(
    PaymentMethod root,
    ConfigurableOperation? value,
  ) => root.copyWith(checker: value);

  ZorphyLens<PaymentMethod, String> get code =>
      const ZorphyLens<PaymentMethod, String>(
        path: PaymentMethod.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(PaymentMethod root) => root.code;

  static PaymentMethod _setCode(PaymentMethod root, String value) =>
      root.copyWith(code: value);

  ZorphyLens<PaymentMethod, DateTime> get createdAt =>
      const ZorphyLens<PaymentMethod, DateTime>(
        path: PaymentMethod.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(PaymentMethod root) => root.createdAt;

  static PaymentMethod _setCreatedAt(PaymentMethod root, DateTime value) =>
      root.copyWith(createdAt: value);

  ZorphyLens<PaymentMethod, Object?> get customFields =>
      const ZorphyLens<PaymentMethod, Object?>(
        path: PaymentMethod.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static Object? _getCustomFields(PaymentMethod root) => root.customFields;

  static PaymentMethod _setCustomFields(PaymentMethod root, Object? value) =>
      root.copyWith(customFields: value);

  ZorphyLens<PaymentMethod, String> get description =>
      const ZorphyLens<PaymentMethod, String>(
        path: PaymentMethod.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static String _getDescription(PaymentMethod root) => root.description;

  static PaymentMethod _setDescription(PaymentMethod root, String value) =>
      root.copyWith(description: value);

  ZorphyLens<PaymentMethod, bool> get enabled =>
      const ZorphyLens<PaymentMethod, bool>(
        path: PaymentMethod.enabledPointer,
        get: _getEnabled,
        set: _setEnabled,
      );

  static bool _getEnabled(PaymentMethod root) => root.enabled;

  static PaymentMethod _setEnabled(PaymentMethod root, bool value) =>
      root.copyWith(enabled: value);

  ZorphyLens<PaymentMethod, ConfigurableOperation> get handler =>
      const ZorphyLens<PaymentMethod, ConfigurableOperation>(
        path: PaymentMethod.handlerPointer,
        get: _getHandler,
        set: _setHandler,
      );

  static ConfigurableOperation _getHandler(PaymentMethod root) => root.handler;

  static PaymentMethod _setHandler(
    PaymentMethod root,
    ConfigurableOperation value,
  ) => root.copyWith(handler: value);

  ZorphyLens<PaymentMethod, String> get id =>
      const ZorphyLens<PaymentMethod, String>(
        path: PaymentMethod.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(PaymentMethod root) => root.id;

  static PaymentMethod _setId(PaymentMethod root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<PaymentMethod, String> get name =>
      const ZorphyLens<PaymentMethod, String>(
        path: PaymentMethod.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(PaymentMethod root) => root.name;

  static PaymentMethod _setName(PaymentMethod root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<PaymentMethod, List<PaymentMethodTranslation>> get translations =>
      const ZorphyLens<PaymentMethod, List<PaymentMethodTranslation>>(
        path: PaymentMethod.translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static List<PaymentMethodTranslation> _getTranslations(PaymentMethod root) =>
      root.translations;

  static PaymentMethod _setTranslations(
    PaymentMethod root,
    List<PaymentMethodTranslation> value,
  ) => root.copyWith(translations: value);

  ZorphyLens<PaymentMethod, DateTime> get updatedAt =>
      const ZorphyLens<PaymentMethod, DateTime>(
        path: PaymentMethod.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(PaymentMethod root) => root.updatedAt;

  static PaymentMethod _setUpdatedAt(PaymentMethod root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [PaymentMethod] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `PaymentMethodFields.all`.
abstract final class PaymentMethodFields {
  static const ZorphyField<PaymentMethod, ConfigurableOperation?> checker =
      ZorphyField<PaymentMethod, ConfigurableOperation?>(
        name: 'checker',
        jsonKey: 'checker',
        pointer: PaymentMethod.checkerPointer,
        get: _getChecker,
        set: _setChecker,
      );

  static const ZorphyField<PaymentMethod, String> code =
      ZorphyField<PaymentMethod, String>(
        name: 'code',
        jsonKey: 'code',
        pointer: PaymentMethod.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static const ZorphyField<PaymentMethod, DateTime> createdAt =
      ZorphyField<PaymentMethod, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: PaymentMethod.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<PaymentMethod, Object?> customFields =
      ZorphyField<PaymentMethod, Object?>(
        name: 'customFields',
        jsonKey: 'customFields',
        pointer: PaymentMethod.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static const ZorphyField<PaymentMethod, String> description =
      ZorphyField<PaymentMethod, String>(
        name: 'description',
        jsonKey: 'description',
        pointer: PaymentMethod.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static const ZorphyField<PaymentMethod, bool> enabled =
      ZorphyField<PaymentMethod, bool>(
        name: 'enabled',
        jsonKey: 'enabled',
        pointer: PaymentMethod.enabledPointer,
        get: _getEnabled,
        set: _setEnabled,
      );

  static const ZorphyField<PaymentMethod, ConfigurableOperation> handler =
      ZorphyField<PaymentMethod, ConfigurableOperation>(
        name: 'handler',
        jsonKey: 'handler',
        pointer: PaymentMethod.handlerPointer,
        get: _getHandler,
        set: _setHandler,
      );

  static const ZorphyField<PaymentMethod, String> id =
      ZorphyField<PaymentMethod, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: PaymentMethod.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<PaymentMethod, String> name =
      ZorphyField<PaymentMethod, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: PaymentMethod.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<PaymentMethod, List<PaymentMethodTranslation>>
  translations = ZorphyField<PaymentMethod, List<PaymentMethodTranslation>>(
    name: 'translations',
    jsonKey: 'translations',
    pointer: PaymentMethod.translationsPointer,
    get: _getTranslations,
    set: _setTranslations,
  );

  static const ZorphyField<PaymentMethod, DateTime> updatedAt =
      ZorphyField<PaymentMethod, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: PaymentMethod.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<PaymentMethod, Object?>> all =
      List.unmodifiable([
        checker.asObject,
        code.asObject,
        createdAt.asObject,
        customFields.asObject,
        description.asObject,
        enabled.asObject,
        handler.asObject,
        id.asObject,
        name.asObject,
        translations.asObject,
        updatedAt.asObject,
      ]);

  static ConfigurableOperation? _getChecker(PaymentMethod root) => root.checker;

  static PaymentMethod _setChecker(
    PaymentMethod root,
    ConfigurableOperation? value,
  ) => root.copyWith(checker: value);

  static String _getCode(PaymentMethod root) => root.code;

  static PaymentMethod _setCode(PaymentMethod root, String value) =>
      root.copyWith(code: value);

  static DateTime _getCreatedAt(PaymentMethod root) => root.createdAt;

  static PaymentMethod _setCreatedAt(PaymentMethod root, DateTime value) =>
      root.copyWith(createdAt: value);

  static Object? _getCustomFields(PaymentMethod root) => root.customFields;

  static PaymentMethod _setCustomFields(PaymentMethod root, Object? value) =>
      root.copyWith(customFields: value);

  static String _getDescription(PaymentMethod root) => root.description;

  static PaymentMethod _setDescription(PaymentMethod root, String value) =>
      root.copyWith(description: value);

  static bool _getEnabled(PaymentMethod root) => root.enabled;

  static PaymentMethod _setEnabled(PaymentMethod root, bool value) =>
      root.copyWith(enabled: value);

  static ConfigurableOperation _getHandler(PaymentMethod root) => root.handler;

  static PaymentMethod _setHandler(
    PaymentMethod root,
    ConfigurableOperation value,
  ) => root.copyWith(handler: value);

  static String _getId(PaymentMethod root) => root.id;

  static PaymentMethod _setId(PaymentMethod root, String value) =>
      root.copyWith(id: value);

  static String _getName(PaymentMethod root) => root.name;

  static PaymentMethod _setName(PaymentMethod root, String value) =>
      root.copyWith(name: value);

  static List<PaymentMethodTranslation> _getTranslations(PaymentMethod root) =>
      root.translations;

  static PaymentMethod _setTranslations(
    PaymentMethod root,
    List<PaymentMethodTranslation> value,
  ) => root.copyWith(translations: value);

  static DateTime _getUpdatedAt(PaymentMethod root) => root.updatedAt;

  static PaymentMethod _setUpdatedAt(PaymentMethod root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// The reflection-free descriptor for [PaymentMethod] (issue #251).
final class _PaymentMethodDescriptor
    implements
        ZorphySingleKeyDescriptor<PaymentMethod>,
        ZorphyPatchWireDecodable<PaymentMethod>,
        ZorphyKeyMapDigestible<PaymentMethod>,
        ZorphySingleKeyDigestible<PaymentMethod> {
  const _PaymentMethodDescriptor._();

  static final List<ZorphyDescriptorField<PaymentMethod, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<PaymentMethod, Object?>(
      'checker',
      (entity) => entity.checker,
      (entity, value) =>
          entity.copyWith(checker: value as ConfigurableOperation?),
    )),
    (ZorphyDescriptorField<PaymentMethod, Object?>(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
    (ZorphyDescriptorField<PaymentMethod, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<PaymentMethod, Object?>(
      'customFields',
      (entity) => entity.customFields,
      (entity, value) => entity.copyWith(customFields: value),
    )),
    (ZorphyDescriptorField<PaymentMethod, Object?>(
      'description',
      (entity) => entity.description,
      (entity, value) => entity.copyWith(description: value as String),
    )),
    (ZorphyDescriptorField<PaymentMethod, Object?>(
      'enabled',
      (entity) => entity.enabled,
      (entity, value) => entity.copyWith(enabled: value as bool),
    )),
    (ZorphyDescriptorField<PaymentMethod, Object?>(
      'handler',
      (entity) => entity.handler,
      (entity, value) =>
          entity.copyWith(handler: value as ConfigurableOperation),
    )),
    (ZorphyDescriptorField<PaymentMethod, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<PaymentMethod, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<PaymentMethod, Object?>(
      'translations',
      (entity) => entity.translations,
      (entity, value) => entity.copyWith(
        translations: value as List<PaymentMethodTranslation>,
      ),
    )),
    (ZorphyDescriptorField<PaymentMethod, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    PaymentMethod.checkerPointer,
    PaymentMethod.codePointer,
    PaymentMethod.createdAtPointer,
    PaymentMethod.customFieldsPointer,
    PaymentMethod.descriptionPointer,
    PaymentMethod.enabledPointer,
    PaymentMethod.handlerPointer,
    PaymentMethod.idPointer,
    PaymentMethod.namePointer,
    PaymentMethod.translationsPointer,
    PaymentMethod.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    PaymentMethod.checkerPointer,
    PaymentMethod.codePointer,
    PaymentMethod.createdAtPointer,
    PaymentMethod.customFieldsPointer,
    PaymentMethod.descriptionPointer,
    PaymentMethod.enabledPointer,
    PaymentMethod.handlerPointer,
    PaymentMethod.idPointer,
    PaymentMethod.namePointer,
    PaymentMethod.translationsPointer,
    PaymentMethod.updatedAtPointer,
  ];

  String get typeName {
    return 'PaymentMethod';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<PaymentMethod, Object?>> get principalKeyFields {
    return [
      ZorphyDescriptorField<PaymentMethod, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<PaymentMethod, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(PaymentMethod entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(PaymentMethod entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'PaymentMethod',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(PaymentMethod entity) {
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

  Object? keyComponent(PaymentMethod entity, String field) {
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
          path: PaymentMethod.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'PaymentMethod',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<PaymentMethod, Object?>> get fields {
    return [
      ZorphyDescriptorField<PaymentMethod, Object?>(
        'checker',
        (entity) => entity.checker,
        (entity, value) =>
            entity.copyWith(checker: value as ConfigurableOperation?),
      ),
      ZorphyDescriptorField<PaymentMethod, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      ZorphyDescriptorField<PaymentMethod, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<PaymentMethod, Object?>(
        'customFields',
        (entity) => entity.customFields,
        (entity, value) => entity.copyWith(customFields: value),
      ),
      ZorphyDescriptorField<PaymentMethod, Object?>(
        'description',
        (entity) => entity.description,
        (entity, value) => entity.copyWith(description: value as String),
      ),
      ZorphyDescriptorField<PaymentMethod, Object?>(
        'enabled',
        (entity) => entity.enabled,
        (entity, value) => entity.copyWith(enabled: value as bool),
      ),
      ZorphyDescriptorField<PaymentMethod, Object?>(
        'handler',
        (entity) => entity.handler,
        (entity, value) =>
            entity.copyWith(handler: value as ConfigurableOperation),
      ),
      ZorphyDescriptorField<PaymentMethod, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<PaymentMethod, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<PaymentMethod, Object?>(
        'translations',
        (entity) => entity.translations,
        (entity, value) => entity.copyWith(
          translations: value as List<PaymentMethodTranslation>,
        ),
      ),
      ZorphyDescriptorField<PaymentMethod, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  List<ZorphyIndex<PaymentMethod>> get indexes {
    return const <ZorphyIndex<PaymentMethod>>[];
  }

  ZorphyPatch<PaymentMethod> diff(PaymentMethod previous, PaymentMethod next) {
    return PaymentMethodPatch.diff(previous, next);
  }

  PaymentMethod applyPatch(
    PaymentMethod entity,
    ZorphyPatch<PaymentMethod> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(PaymentMethod entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<PaymentMethod> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return PaymentMethod.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<PaymentMethod>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return PaymentMethodPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<PaymentMethod>>>(
          (value) => BoundaryOk<ZorphyPatch<PaymentMethod>>(value),
          (error) => BoundaryErr<ZorphyPatch<PaymentMethod>>(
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

  Object principalKeyOf(PaymentMethod entity) {
    return entity.id;
  }

  ZorphyDescriptorField<PaymentMethod, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(
    ZorphyPatch<PaymentMethod> a,
    ZorphyPatch<PaymentMethod> b,
  ) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<PaymentMethod> composePatches(
    ZorphyPatch<PaymentMethod> base,
    ZorphyPatch<PaymentMethod> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<PaymentMethod, Object?>? _descriptorByPointer(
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
