// dart format width=80
part of 'promotion.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class Promotion
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  Promotion.fromTrusted({
    this.usageLimit,
    required List<ConfigurableOperation> actions,
    required List<ConfigurableOperation> conditions,
    this.couponCode,
    required this.createdAt,
    this.customFields,
    required this.description,
    required this.enabled,
    this.endsAt,
    required this.id,
    required this.name,
    this.perCustomerUsageLimit,
    this.startsAt,
    required List<PromotionTranslation> translations,
    required this.updatedAt,
  }) : actions = List<ConfigurableOperation>.unmodifiable(actions),
       conditions = List<ConfigurableOperation>.unmodifiable(conditions),
       translations = List<PromotionTranslation>.unmodifiable(translations);

  final int? usageLimit;

  final List<ConfigurableOperation> actions;

  final List<ConfigurableOperation> conditions;

  final String? couponCode;

  final DateTime createdAt;

  final Object? customFields;

  final String description;

  final bool enabled;

  final DateTime? endsAt;

  final String id;

  final String name;

  final int? perCustomerUsageLimit;

  final DateTime? startsAt;

  final List<PromotionTranslation> translations;

  final DateTime updatedAt;

  static const PromotionLenses lenses = PromotionLenses();

  static const ZorphySingleKeyDescriptor<Promotion> descriptor =
      _PromotionDescriptor._();

  static const String usageLimitPointer = '/usageLimit';

  static const String actionsPointer = '/actions';

  static const String conditionsPointer = '/conditions';

  static const String couponCodePointer = '/couponCode';

  static const String createdAtPointer = '/createdAt';

  static const String customFieldsPointer = '/customFields';

  static const String descriptionPointer = '/description';

  static const String enabledPointer = '/enabled';

  static const String endsAtPointer = '/endsAt';

  static const String idPointer = '/id';

  static const String namePointer = '/name';

  static const String perCustomerUsageLimitPointer = '/perCustomerUsageLimit';

  static const String startsAtPointer = '/startsAt';

  static const String translationsPointer = '/translations';

  static const String updatedAtPointer = '/updatedAt';

  PromotionCopyWith get copyWith => _PromotionCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Promotion &&
        this.usageLimit == other.usageLimit &&
        ZorphyCollections.equals(this.actions, other.actions) &&
        ZorphyCollections.equals(this.conditions, other.conditions) &&
        this.couponCode == other.couponCode &&
        this.createdAt == other.createdAt &&
        this.customFields == other.customFields &&
        this.description == other.description &&
        this.enabled == other.enabled &&
        this.endsAt == other.endsAt &&
        this.id == other.id &&
        this.name == other.name &&
        this.perCustomerUsageLimit == other.perCustomerUsageLimit &&
        this.startsAt == other.startsAt &&
        ZorphyCollections.equals(this.translations, other.translations) &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([
    usageLimit,
    ZorphyCollections.hash(actions),
    ZorphyCollections.hash(conditions),
    couponCode,
    createdAt,
    customFields,
    description,
    enabled,
    endsAt,
    id,
    name,
    perCustomerUsageLimit,
    startsAt,
    ZorphyCollections.hash(translations),
    updatedAt,
  ]);

  @override
  String toString() =>
      'Promotion(usageLimit: ${usageLimit}, actions: ${actions}, conditions: ${conditions}, couponCode: ${couponCode}, createdAt: ${createdAt}, customFields: ${customFields}, description: ${description}, enabled: ${enabled}, endsAt: ${endsAt}, id: ${id}, name: ${name}, perCustomerUsageLimit: ${perCustomerUsageLimit}, startsAt: ${startsAt}, translations: ${translations}, updatedAt: ${updatedAt})';

  String get principalKey => id;

  static ZorphyBoundaryResult<Promotion> fromWire(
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
      return BoundaryErr<Promotion>(
        targetType: 'Promotion',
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
          'usageLimit',
          'actions',
          'conditions',
          'couponCode',
          'createdAt',
          'customFields',
          'description',
          'enabled',
          'endsAt',
          'id',
          'name',
          'perCustomerUsageLimit',
          'startsAt',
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
    final Object? raw_usageLimit = rawMap['usageLimit'];
    int? _usageLimit;
    if (raw_usageLimit != null) {
      _usageLimit = _boundaryAs<int>(
        raw_usageLimit,
        usageLimitPointer,
        violations,
      );
    }
    final Object? raw_actions = rawMap['actions'];
    List<ConfigurableOperation>? _actions;
    final list_actions = _boundaryList(raw_actions, actionsPointer, violations);
    if (list_actions != null) {
      final decoded_actions = <ConfigurableOperation>[];
      for (var i = 0; i < list_actions.length; i++) {
        final path_actions = actionsPointer + '[$i]';
        final element_actions = _boundaryObject(
          list_actions[i],
          path_actions,
          violations,
        );
        if (element_actions != null) {
          ConfigurableOperation.fromWire(
            element_actions,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_actions.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_actions),
            ),
          );
        }
      }
      _actions = decoded_actions;
    }
    final Object? raw_conditions = rawMap['conditions'];
    List<ConfigurableOperation>? _conditions;
    final list_conditions = _boundaryList(
      raw_conditions,
      conditionsPointer,
      violations,
    );
    if (list_conditions != null) {
      final decoded_conditions = <ConfigurableOperation>[];
      for (var i = 0; i < list_conditions.length; i++) {
        final path_conditions = conditionsPointer + '[$i]';
        final element_conditions = _boundaryObject(
          list_conditions[i],
          path_conditions,
          violations,
        );
        if (element_conditions != null) {
          ConfigurableOperation.fromWire(
            element_conditions,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_conditions.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_conditions),
            ),
          );
        }
      }
      _conditions = decoded_conditions;
    }
    final Object? raw_couponCode = rawMap['couponCode'];
    String? _couponCode;
    if (raw_couponCode != null) {
      _couponCode = _boundaryAs<String>(
        raw_couponCode,
        couponCodePointer,
        violations,
      );
    }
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
    final Object? raw_endsAt = rawMap['endsAt'];
    DateTime? _endsAt;
    if (raw_endsAt != null) {
      _endsAt = _boundaryDateTime(raw_endsAt, endsAtPointer, violations);
    }
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_perCustomerUsageLimit = rawMap['perCustomerUsageLimit'];
    int? _perCustomerUsageLimit;
    if (raw_perCustomerUsageLimit != null) {
      _perCustomerUsageLimit = _boundaryAs<int>(
        raw_perCustomerUsageLimit,
        perCustomerUsageLimitPointer,
        violations,
      );
    }
    final Object? raw_startsAt = rawMap['startsAt'];
    DateTime? _startsAt;
    if (raw_startsAt != null) {
      _startsAt = _boundaryDateTime(raw_startsAt, startsAtPointer, violations);
    }
    final Object? raw_translations = rawMap['translations'];
    List<PromotionTranslation>? _translations;
    final list_translations = _boundaryList(
      raw_translations,
      translationsPointer,
      violations,
    );
    if (list_translations != null) {
      final decoded_translations = <PromotionTranslation>[];
      for (var i = 0; i < list_translations.length; i++) {
        final path_translations = translationsPointer + '[$i]';
        final element_translations = _boundaryObject(
          list_translations[i],
          path_translations,
          violations,
        );
        if (element_translations != null) {
          PromotionTranslation.fromWire(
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
      return BoundaryErr<Promotion>(
        targetType: 'Promotion',
        violations: violations,
      );
    }
    return BoundaryOk<Promotion>(
      Promotion.fromTrusted(
        usageLimit: _usageLimit,
        actions: _actions!,
        conditions: _conditions!,
        couponCode: _couponCode,
        createdAt: _createdAt!,
        customFields: _customFields,
        description: _description!,
        enabled: _enabled!,
        endsAt: _endsAt,
        id: _id!,
        name: _name!,
        perCustomerUsageLimit: _perCustomerUsageLimit,
        startsAt: _startsAt,
        translations: _translations!,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding Promotion',
      );
    }
    final map = <String, Object?>{};
    final _usageLimit = this.usageLimit;
    if (_usageLimit != null) {
      map['usageLimit'] = _usageLimit;
    }
    map['actions'] = this.actions
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['conditions'] = this.conditions
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    final _couponCode = this.couponCode;
    if (_couponCode != null) {
      map['couponCode'] = _couponCode;
    }
    map['createdAt'] = this.createdAt.toIso8601String();
    final _customFields = this.customFields;
    if (_customFields != null) {
      map['customFields'] = _customFields;
    }
    map['description'] = this.description;
    map['enabled'] = this.enabled;
    final _endsAt = this.endsAt;
    if (_endsAt != null) {
      map['endsAt'] = _endsAt.toIso8601String();
    }
    map['id'] = this.id;
    map['name'] = this.name;
    final _perCustomerUsageLimit = this.perCustomerUsageLimit;
    if (_perCustomerUsageLimit != null) {
      map['perCustomerUsageLimit'] = _perCustomerUsageLimit;
    }
    final _startsAt = this.startsAt;
    if (_startsAt != null) {
      map['startsAt'] = _startsAt.toIso8601String();
    }
    map['translations'] = this.translations
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<Promotion> fromJson(Map<String, dynamic> json) {
    return Promotion.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [Promotion].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<Promotion, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      usageLimitPointer => ZorphyLens<Promotion, Object?>(
        path: usageLimitPointer,
        get: (root) => root.usageLimit,
        set: (root, value) => root.copyWith(usageLimit: value as int?),
      ),
      actionsPointer => ZorphyLens<Promotion, Object?>(
        path: actionsPointer,
        get: (root) => root.actions,
        set: (root, value) =>
            root.copyWith(actions: value as List<ConfigurableOperation>),
      ),
      conditionsPointer => ZorphyLens<Promotion, Object?>(
        path: conditionsPointer,
        get: (root) => root.conditions,
        set: (root, value) =>
            root.copyWith(conditions: value as List<ConfigurableOperation>),
      ),
      couponCodePointer => ZorphyLens<Promotion, Object?>(
        path: couponCodePointer,
        get: (root) => root.couponCode,
        set: (root, value) => root.copyWith(couponCode: value as String?),
      ),
      createdAtPointer => ZorphyLens<Promotion, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      customFieldsPointer => ZorphyLens<Promotion, Object?>(
        path: customFieldsPointer,
        get: (root) => root.customFields,
        set: (root, value) => root.copyWith(customFields: value),
      ),
      descriptionPointer => ZorphyLens<Promotion, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) => root.copyWith(description: value as String),
      ),
      enabledPointer => ZorphyLens<Promotion, Object?>(
        path: enabledPointer,
        get: (root) => root.enabled,
        set: (root, value) => root.copyWith(enabled: value as bool),
      ),
      endsAtPointer => ZorphyLens<Promotion, Object?>(
        path: endsAtPointer,
        get: (root) => root.endsAt,
        set: (root, value) => root.copyWith(endsAt: value as DateTime?),
      ),
      idPointer => ZorphyLens<Promotion, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      namePointer => ZorphyLens<Promotion, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      perCustomerUsageLimitPointer => ZorphyLens<Promotion, Object?>(
        path: perCustomerUsageLimitPointer,
        get: (root) => root.perCustomerUsageLimit,
        set: (root, value) =>
            root.copyWith(perCustomerUsageLimit: value as int?),
      ),
      startsAtPointer => ZorphyLens<Promotion, Object?>(
        path: startsAtPointer,
        get: (root) => root.startsAt,
        set: (root, value) => root.copyWith(startsAt: value as DateTime?),
      ),
      translationsPointer => ZorphyLens<Promotion, Object?>(
        path: translationsPointer,
        get: (root) => root.translations,
        set: (root, value) =>
            root.copyWith(translations: value as List<PromotionTranslation>),
      ),
      updatedAtPointer => ZorphyLens<Promotion, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class PromotionCopyWith {
  Promotion call({
    Object? usageLimit = _sentinel,
    List<ConfigurableOperation>? actions,
    List<ConfigurableOperation>? conditions,
    Object? couponCode = _sentinel,
    DateTime? createdAt,
    Object? customFields = _sentinel,
    String? description,
    bool? enabled,
    Object? endsAt = _sentinel,
    String? id,
    String? name,
    Object? perCustomerUsageLimit = _sentinel,
    Object? startsAt = _sentinel,
    List<PromotionTranslation>? translations,
    DateTime? updatedAt,
  });
}

final class _PromotionCopyWith implements PromotionCopyWith {
  const _PromotionCopyWith(this._value);

  final Promotion _value;

  @override
  Promotion call({
    Object? usageLimit = _sentinel,
    Object? actions,
    Object? conditions,
    Object? couponCode = _sentinel,
    Object? createdAt,
    Object? customFields = _sentinel,
    Object? description,
    Object? enabled,
    Object? endsAt = _sentinel,
    Object? id,
    Object? name,
    Object? perCustomerUsageLimit = _sentinel,
    Object? startsAt = _sentinel,
    Object? translations,
    Object? updatedAt,
  }) {
    _value;
    return Promotion.fromTrusted(
      usageLimit: _zorphyCopyWithIdentical(usageLimit, _sentinel)
          ? _value.usageLimit
          : usageLimit as int?,
      actions: actions == null
          ? _value.actions
          : actions as List<ConfigurableOperation>,
      conditions: conditions == null
          ? _value.conditions
          : conditions as List<ConfigurableOperation>,
      couponCode: _zorphyCopyWithIdentical(couponCode, _sentinel)
          ? _value.couponCode
          : couponCode as String?,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      customFields: _zorphyCopyWithIdentical(customFields, _sentinel)
          ? _value.customFields
          : customFields,
      description: description == null
          ? _value.description
          : description as String,
      enabled: enabled == null ? _value.enabled : enabled as bool,
      endsAt: _zorphyCopyWithIdentical(endsAt, _sentinel)
          ? _value.endsAt
          : endsAt as DateTime?,
      id: id == null ? _value.id : id as String,
      name: name == null ? _value.name : name as String,
      perCustomerUsageLimit:
          _zorphyCopyWithIdentical(perCustomerUsageLimit, _sentinel)
          ? _value.perCustomerUsageLimit
          : perCustomerUsageLimit as int?,
      startsAt: _zorphyCopyWithIdentical(startsAt, _sentinel)
          ? _value.startsAt
          : startsAt as DateTime?,
      translations: translations == null
          ? _value.translations
          : translations as List<PromotionTranslation>,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

final class PromotionPatch implements ZorphyPatch<Promotion> {
  PromotionPatch({
    PatchValue<int?> usageLimit = const PatchValue.unchanged(),
    PatchValue<List<ConfigurableOperation>> actions =
        const PatchValue.unchanged(),
    PatchValue<List<ConfigurableOperation>> conditions =
        const PatchValue.unchanged(),
    PatchValue<String?> couponCode = const PatchValue.unchanged(),
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<Object?> customFields = const PatchValue.unchanged(),
    PatchValue<String> description = const PatchValue.unchanged(),
    PatchValue<bool> enabled = const PatchValue.unchanged(),
    PatchValue<DateTime?> endsAt = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<String> name = const PatchValue.unchanged(),
    PatchValue<int?> perCustomerUsageLimit = const PatchValue.unchanged(),
    PatchValue<DateTime?> startsAt = const PatchValue.unchanged(),
    PatchValue<List<PromotionTranslation>> translations =
        const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
  }) : usageLimit = usageLimit,
       actions = actions,
       conditions = conditions,
       couponCode = couponCode,
       createdAt = createdAt,
       customFields = customFields,
       description = description,
       enabled = enabled,
       endsAt = endsAt,
       id = id,
       name = name,
       perCustomerUsageLimit = perCustomerUsageLimit,
       startsAt = startsAt,
       translations = translations,
       updatedAt = updatedAt;

  final PatchValue<int?> usageLimit;

  final PatchValue<List<ConfigurableOperation>> actions;

  final PatchValue<List<ConfigurableOperation>> conditions;

  final PatchValue<String?> couponCode;

  final PatchValue<DateTime> createdAt;

  final PatchValue<Object?> customFields;

  final PatchValue<String> description;

  final PatchValue<bool> enabled;

  final PatchValue<DateTime?> endsAt;

  final PatchValue<String> id;

  final PatchValue<String> name;

  final PatchValue<int?> perCustomerUsageLimit;

  final PatchValue<DateTime?> startsAt;

  final PatchValue<List<PromotionTranslation>> translations;

  final PatchValue<DateTime> updatedAt;

  PromotionPatch withUsageLimit(int? value) {
    return PromotionPatch(
      usageLimit: PatchValue.set(value),
      actions: this.actions,
      conditions: this.conditions,
      couponCode: this.couponCode,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      enabled: this.enabled,
      endsAt: this.endsAt,
      id: this.id,
      name: this.name,
      perCustomerUsageLimit: this.perCustomerUsageLimit,
      startsAt: this.startsAt,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  PromotionPatch withActions(List<ConfigurableOperation> value) {
    return PromotionPatch(
      usageLimit: this.usageLimit,
      actions: PatchValue.set(value),
      conditions: this.conditions,
      couponCode: this.couponCode,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      enabled: this.enabled,
      endsAt: this.endsAt,
      id: this.id,
      name: this.name,
      perCustomerUsageLimit: this.perCustomerUsageLimit,
      startsAt: this.startsAt,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  PromotionPatch withConditions(List<ConfigurableOperation> value) {
    return PromotionPatch(
      usageLimit: this.usageLimit,
      actions: this.actions,
      conditions: PatchValue.set(value),
      couponCode: this.couponCode,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      enabled: this.enabled,
      endsAt: this.endsAt,
      id: this.id,
      name: this.name,
      perCustomerUsageLimit: this.perCustomerUsageLimit,
      startsAt: this.startsAt,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  PromotionPatch withCouponCode(String? value) {
    return PromotionPatch(
      usageLimit: this.usageLimit,
      actions: this.actions,
      conditions: this.conditions,
      couponCode: PatchValue.set(value),
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      enabled: this.enabled,
      endsAt: this.endsAt,
      id: this.id,
      name: this.name,
      perCustomerUsageLimit: this.perCustomerUsageLimit,
      startsAt: this.startsAt,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  PromotionPatch withCreatedAt(DateTime value) {
    return PromotionPatch(
      usageLimit: this.usageLimit,
      actions: this.actions,
      conditions: this.conditions,
      couponCode: this.couponCode,
      createdAt: PatchValue.set(value),
      customFields: this.customFields,
      description: this.description,
      enabled: this.enabled,
      endsAt: this.endsAt,
      id: this.id,
      name: this.name,
      perCustomerUsageLimit: this.perCustomerUsageLimit,
      startsAt: this.startsAt,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  PromotionPatch withCustomFields(Object? value) {
    return PromotionPatch(
      usageLimit: this.usageLimit,
      actions: this.actions,
      conditions: this.conditions,
      couponCode: this.couponCode,
      createdAt: this.createdAt,
      customFields: PatchValue.set(value),
      description: this.description,
      enabled: this.enabled,
      endsAt: this.endsAt,
      id: this.id,
      name: this.name,
      perCustomerUsageLimit: this.perCustomerUsageLimit,
      startsAt: this.startsAt,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  PromotionPatch withDescription(String value) {
    return PromotionPatch(
      usageLimit: this.usageLimit,
      actions: this.actions,
      conditions: this.conditions,
      couponCode: this.couponCode,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: PatchValue.set(value),
      enabled: this.enabled,
      endsAt: this.endsAt,
      id: this.id,
      name: this.name,
      perCustomerUsageLimit: this.perCustomerUsageLimit,
      startsAt: this.startsAt,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  PromotionPatch withEnabled(bool value) {
    return PromotionPatch(
      usageLimit: this.usageLimit,
      actions: this.actions,
      conditions: this.conditions,
      couponCode: this.couponCode,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      enabled: PatchValue.set(value),
      endsAt: this.endsAt,
      id: this.id,
      name: this.name,
      perCustomerUsageLimit: this.perCustomerUsageLimit,
      startsAt: this.startsAt,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  PromotionPatch withEndsAt(DateTime? value) {
    return PromotionPatch(
      usageLimit: this.usageLimit,
      actions: this.actions,
      conditions: this.conditions,
      couponCode: this.couponCode,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      enabled: this.enabled,
      endsAt: PatchValue.set(value),
      id: this.id,
      name: this.name,
      perCustomerUsageLimit: this.perCustomerUsageLimit,
      startsAt: this.startsAt,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  PromotionPatch withId(String value) {
    return PromotionPatch(
      usageLimit: this.usageLimit,
      actions: this.actions,
      conditions: this.conditions,
      couponCode: this.couponCode,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      enabled: this.enabled,
      endsAt: this.endsAt,
      id: PatchValue.set(value),
      name: this.name,
      perCustomerUsageLimit: this.perCustomerUsageLimit,
      startsAt: this.startsAt,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  PromotionPatch withName(String value) {
    return PromotionPatch(
      usageLimit: this.usageLimit,
      actions: this.actions,
      conditions: this.conditions,
      couponCode: this.couponCode,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      enabled: this.enabled,
      endsAt: this.endsAt,
      id: this.id,
      name: PatchValue.set(value),
      perCustomerUsageLimit: this.perCustomerUsageLimit,
      startsAt: this.startsAt,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  PromotionPatch withPerCustomerUsageLimit(int? value) {
    return PromotionPatch(
      usageLimit: this.usageLimit,
      actions: this.actions,
      conditions: this.conditions,
      couponCode: this.couponCode,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      enabled: this.enabled,
      endsAt: this.endsAt,
      id: this.id,
      name: this.name,
      perCustomerUsageLimit: PatchValue.set(value),
      startsAt: this.startsAt,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  PromotionPatch withStartsAt(DateTime? value) {
    return PromotionPatch(
      usageLimit: this.usageLimit,
      actions: this.actions,
      conditions: this.conditions,
      couponCode: this.couponCode,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      enabled: this.enabled,
      endsAt: this.endsAt,
      id: this.id,
      name: this.name,
      perCustomerUsageLimit: this.perCustomerUsageLimit,
      startsAt: PatchValue.set(value),
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  PromotionPatch withTranslations(List<PromotionTranslation> value) {
    return PromotionPatch(
      usageLimit: this.usageLimit,
      actions: this.actions,
      conditions: this.conditions,
      couponCode: this.couponCode,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      enabled: this.enabled,
      endsAt: this.endsAt,
      id: this.id,
      name: this.name,
      perCustomerUsageLimit: this.perCustomerUsageLimit,
      startsAt: this.startsAt,
      translations: PatchValue.set(value),
      updatedAt: this.updatedAt,
    );
  }

  PromotionPatch withUpdatedAt(DateTime value) {
    return PromotionPatch(
      usageLimit: this.usageLimit,
      actions: this.actions,
      conditions: this.conditions,
      couponCode: this.couponCode,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      enabled: this.enabled,
      endsAt: this.endsAt,
      id: this.id,
      name: this.name,
      perCustomerUsageLimit: this.perCustomerUsageLimit,
      startsAt: this.startsAt,
      translations: this.translations,
      updatedAt: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return usageLimit.isUnchanged &&
        actions.isUnchanged &&
        conditions.isUnchanged &&
        couponCode.isUnchanged &&
        createdAt.isUnchanged &&
        customFields.isUnchanged &&
        description.isUnchanged &&
        enabled.isUnchanged &&
        endsAt.isUnchanged &&
        id.isUnchanged &&
        name.isUnchanged &&
        perCustomerUsageLimit.isUnchanged &&
        startsAt.isUnchanged &&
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
    for (final pointer in this.usageLimit.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Promotion.usageLimitPointer
            : '${Promotion.usageLimitPointer}$pointer',
      );
    }
    for (final pointer in this.actions.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Promotion.actionsPointer
            : '${Promotion.actionsPointer}$pointer',
      );
    }
    for (final pointer in this.conditions.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Promotion.conditionsPointer
            : '${Promotion.conditionsPointer}$pointer',
      );
    }
    for (final pointer in this.couponCode.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Promotion.couponCodePointer
            : '${Promotion.couponCodePointer}$pointer',
      );
    }
    for (final pointer in this.createdAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Promotion.createdAtPointer
            : '${Promotion.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.customFields.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Promotion.customFieldsPointer
            : '${Promotion.customFieldsPointer}$pointer',
      );
    }
    for (final pointer in this.description.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Promotion.descriptionPointer
            : '${Promotion.descriptionPointer}$pointer',
      );
    }
    for (final pointer in this.enabled.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Promotion.enabledPointer
            : '${Promotion.enabledPointer}$pointer',
      );
    }
    for (final pointer in this.endsAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Promotion.endsAtPointer
            : '${Promotion.endsAtPointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Promotion.idPointer
            : '${Promotion.idPointer}$pointer',
      );
    }
    for (final pointer in this.name.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Promotion.namePointer
            : '${Promotion.namePointer}$pointer',
      );
    }
    for (final pointer in this.perCustomerUsageLimit.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Promotion.perCustomerUsageLimitPointer
            : '${Promotion.perCustomerUsageLimitPointer}$pointer',
      );
    }
    for (final pointer in this.startsAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Promotion.startsAtPointer
            : '${Promotion.startsAtPointer}$pointer',
      );
    }
    for (final pointer in this.translations.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Promotion.translationsPointer
            : '${Promotion.translationsPointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Promotion.updatedAtPointer
            : '${Promotion.updatedAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  Promotion apply(covariant Promotion target) {
    if (isEmpty) return target;
    return target.copyWith(
      usageLimit: this.usageLimit.isUnchanged
          ? target.usageLimit
          : this.usageLimit.valueOrNull,
      actions: this.actions.isUnchanged
          ? target.actions
          : this.actions.valueOrNull,
      conditions: this.conditions.isUnchanged
          ? target.conditions
          : this.conditions.valueOrNull,
      couponCode: this.couponCode.isUnchanged
          ? target.couponCode
          : this.couponCode.valueOrNull,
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
      endsAt: this.endsAt.isUnchanged ? target.endsAt : this.endsAt.valueOrNull,
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      name: this.name.isUnchanged ? target.name : this.name.valueOrNull,
      perCustomerUsageLimit: this.perCustomerUsageLimit.isUnchanged
          ? target.perCustomerUsageLimit
          : this.perCustomerUsageLimit.valueOrNull,
      startsAt: this.startsAt.isUnchanged
          ? target.startsAt
          : this.startsAt.valueOrNull,
      translations: this.translations.isUnchanged
          ? target.translations
          : this.translations.valueOrNull,
      updatedAt: this.updatedAt.isUnchanged
          ? target.updatedAt
          : this.updatedAt.valueOrNull,
    );
  }

  @override
  PromotionPatch compose(ZorphyPatch<Promotion> next) {
    if (next.isEmpty) return this;
    if (next is! PromotionPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'PromotionPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return PromotionPatch(
      usageLimit: next.usageLimit.isUnchanged
          ? this.usageLimit
          : next.usageLimit,
      actions: next.actions.isUnchanged ? this.actions : next.actions,
      conditions: next.conditions.isUnchanged
          ? this.conditions
          : next.conditions,
      couponCode: next.couponCode.isUnchanged
          ? this.couponCode
          : next.couponCode,
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      customFields: next.customFields.isUnchanged
          ? this.customFields
          : next.customFields,
      description: next.description.isUnchanged
          ? this.description
          : next.description,
      enabled: next.enabled.isUnchanged ? this.enabled : next.enabled,
      endsAt: next.endsAt.isUnchanged ? this.endsAt : next.endsAt,
      id: next.id.isUnchanged ? this.id : next.id,
      name: next.name.isUnchanged ? this.name : next.name,
      perCustomerUsageLimit: next.perCustomerUsageLimit.isUnchanged
          ? this.perCustomerUsageLimit
          : next.perCustomerUsageLimit,
      startsAt: next.startsAt.isUnchanged ? this.startsAt : next.startsAt,
      translations: next.translations.isUnchanged
          ? this.translations
          : next.translations,
      updatedAt: next.updatedAt.isUnchanged ? this.updatedAt : next.updatedAt,
    );
  }

  @override
  PromotionPatch invert(Promotion before) {
    return PromotionPatch(
      usageLimit: this.usageLimit.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.usageLimit),
      actions: this.actions.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.actions),
      conditions: this.conditions.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.conditions),
      couponCode: this.couponCode.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.couponCode),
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
      endsAt: this.endsAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.endsAt),
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      name: this.name.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.name),
      perCustomerUsageLimit: this.perCustomerUsageLimit.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.perCustomerUsageLimit),
      startsAt: this.startsAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.startsAt),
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
    if (this.usageLimit.isSet) wire['usageLimit'] = this.usageLimit.valueOrNull;
    if (this.actions.isSet)
      wire['actions'] = this.actions.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.conditions.isSet)
      wire['conditions'] = this.conditions.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.couponCode.isSet) wire['couponCode'] = this.couponCode.valueOrNull;
    if (this.createdAt.isSet)
      wire['createdAt'] = this.createdAt.valueOrNull?.toIso8601String();
    if (this.customFields.isSet)
      wire['customFields'] = this.customFields.valueOrNull;
    if (this.description.isSet)
      wire['description'] = this.description.valueOrNull;
    if (this.enabled.isSet) wire['enabled'] = this.enabled.valueOrNull;
    if (this.endsAt.isSet)
      wire['endsAt'] = this.endsAt.valueOrNull?.toIso8601String();
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.name.isSet) wire['name'] = this.name.valueOrNull;
    if (this.perCustomerUsageLimit.isSet)
      wire['perCustomerUsageLimit'] = this.perCustomerUsageLimit.valueOrNull;
    if (this.startsAt.isSet)
      wire['startsAt'] = this.startsAt.valueOrNull?.toIso8601String();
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
      'entityType': 'Promotion',
      'patchKind': 'Promotion',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static PromotionPatch diff(Promotion previous, Promotion next) {
    if (identical(previous, next)) return PromotionPatch();
    final patch_usageLimit = previous.usageLimit != next.usageLimit
        ? PatchValue<int?>.set(next.usageLimit)
        : const PatchValue<int?>.unchanged();
    final patch_actions =
        !zorphyCollectionEquals(previous.actions, next.actions)
        ? PatchValue<List<ConfigurableOperation>>.set(next.actions)
        : const PatchValue<List<ConfigurableOperation>>.unchanged();
    final patch_conditions =
        !zorphyCollectionEquals(previous.conditions, next.conditions)
        ? PatchValue<List<ConfigurableOperation>>.set(next.conditions)
        : const PatchValue<List<ConfigurableOperation>>.unchanged();
    final patch_couponCode = previous.couponCode != next.couponCode
        ? PatchValue<String?>.set(next.couponCode)
        : const PatchValue<String?>.unchanged();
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
    final patch_endsAt = previous.endsAt != next.endsAt
        ? PatchValue<DateTime?>.set(next.endsAt)
        : const PatchValue<DateTime?>.unchanged();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_name = previous.name != next.name
        ? PatchValue<String>.set(next.name)
        : const PatchValue<String>.unchanged();
    final patch_perCustomerUsageLimit =
        previous.perCustomerUsageLimit != next.perCustomerUsageLimit
        ? PatchValue<int?>.set(next.perCustomerUsageLimit)
        : const PatchValue<int?>.unchanged();
    final patch_startsAt = previous.startsAt != next.startsAt
        ? PatchValue<DateTime?>.set(next.startsAt)
        : const PatchValue<DateTime?>.unchanged();
    final patch_translations =
        !zorphyCollectionEquals(previous.translations, next.translations)
        ? PatchValue<List<PromotionTranslation>>.set(next.translations)
        : const PatchValue<List<PromotionTranslation>>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    return PromotionPatch(
      usageLimit: patch_usageLimit,
      actions: patch_actions,
      conditions: patch_conditions,
      couponCode: patch_couponCode,
      createdAt: patch_createdAt,
      customFields: patch_customFields,
      description: patch_description,
      enabled: patch_enabled,
      endsAt: patch_endsAt,
      id: patch_id,
      name: patch_name,
      perCustomerUsageLimit: patch_perCustomerUsageLimit,
      startsAt: patch_startsAt,
      translations: patch_translations,
      updatedAt: patch_updatedAt,
    );
  }

  static ZorphyBoundaryResult<PromotionPatch> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<int?>? usageLimitValue;
    if (ops != null && ops.containsKey('usageLimit')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['usageLimit'],
        '$prefix/usageLimit',
        violations,
      );
      usageLimitValue = (() {
        if (rawValue == null) return PatchValue<int?>.set(null);
        final usageLimitDecoded = ZorphyPatchWire.as<int>(
          rawValue,
          '$prefix/usageLimit',
          violations,
        );
        return usageLimitDecoded == null
            ? null
            : PatchValue<int?>.set(usageLimitDecoded);
      })();
    }
    PatchValue<List<ConfigurableOperation>>? actionsValue;
    if (ops != null && ops.containsKey('actions')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['actions'],
        '$prefix/actions',
        violations,
      );
      actionsValue = (() {
        final actionsDecoded = ZorphyPatchWire.listValue<ConfigurableOperation>(
          rawValue,
          '$prefix/actions',
          violations,
          (element, elementPath, violations) => (() {
            final map = ZorphyPatchWire.asObject(
              element,
              elementPath,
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
                      ZorphyPatchWire.prefix(error.violations, elementPath),
                    );
                    return null;
                  });
          })(),
        );
        return actionsDecoded == null
            ? null
            : PatchValue<List<ConfigurableOperation>>.set(actionsDecoded);
      })();
    }
    PatchValue<List<ConfigurableOperation>>? conditionsValue;
    if (ops != null && ops.containsKey('conditions')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['conditions'],
        '$prefix/conditions',
        violations,
      );
      conditionsValue = (() {
        final conditionsDecoded =
            ZorphyPatchWire.listValue<ConfigurableOperation>(
              rawValue,
              '$prefix/conditions',
              violations,
              (element, elementPath, violations) => (() {
                final map = ZorphyPatchWire.asObject(
                  element,
                  elementPath,
                  violations,
                );
                return map == null
                    ? null
                    : ConfigurableOperation.fromWire(
                        map,
                        mode: mode,
                        maxDepth: maxDepth,
                        depth: (depth) + 1,
                      ).fold<ConfigurableOperation?>((decoded) => decoded, (
                        error,
                      ) {
                        violations.addAll(
                          ZorphyPatchWire.prefix(error.violations, elementPath),
                        );
                        return null;
                      });
              })(),
            );
        return conditionsDecoded == null
            ? null
            : PatchValue<List<ConfigurableOperation>>.set(conditionsDecoded);
      })();
    }
    PatchValue<String?>? couponCodeValue;
    if (ops != null && ops.containsKey('couponCode')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['couponCode'],
        '$prefix/couponCode',
        violations,
      );
      couponCodeValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final couponCodeDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/couponCode',
          violations,
        );
        return couponCodeDecoded == null
            ? null
            : PatchValue<String?>.set(couponCodeDecoded);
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
    PatchValue<DateTime?>? endsAtValue;
    if (ops != null && ops.containsKey('endsAt')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['endsAt'],
        '$prefix/endsAt',
        violations,
      );
      endsAtValue = (() {
        if (rawValue == null) return PatchValue<DateTime?>.set(null);
        final endsAtDecoded = ZorphyPatchWire.asDateTime(
          rawValue,
          '$prefix/endsAt',
          violations,
        );
        return endsAtDecoded == null
            ? null
            : PatchValue<DateTime?>.set(endsAtDecoded);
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
    PatchValue<int?>? perCustomerUsageLimitValue;
    if (ops != null && ops.containsKey('perCustomerUsageLimit')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['perCustomerUsageLimit'],
        '$prefix/perCustomerUsageLimit',
        violations,
      );
      perCustomerUsageLimitValue = (() {
        if (rawValue == null) return PatchValue<int?>.set(null);
        final perCustomerUsageLimitDecoded = ZorphyPatchWire.as<int>(
          rawValue,
          '$prefix/perCustomerUsageLimit',
          violations,
        );
        return perCustomerUsageLimitDecoded == null
            ? null
            : PatchValue<int?>.set(perCustomerUsageLimitDecoded);
      })();
    }
    PatchValue<DateTime?>? startsAtValue;
    if (ops != null && ops.containsKey('startsAt')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['startsAt'],
        '$prefix/startsAt',
        violations,
      );
      startsAtValue = (() {
        if (rawValue == null) return PatchValue<DateTime?>.set(null);
        final startsAtDecoded = ZorphyPatchWire.asDateTime(
          rawValue,
          '$prefix/startsAt',
          violations,
        );
        return startsAtDecoded == null
            ? null
            : PatchValue<DateTime?>.set(startsAtDecoded);
      })();
    }
    PatchValue<List<PromotionTranslation>>? translationsValue;
    if (ops != null && ops.containsKey('translations')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['translations'],
        '$prefix/translations',
        violations,
      );
      translationsValue = (() {
        final translationsDecoded =
            ZorphyPatchWire.listValue<PromotionTranslation>(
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
                    : PromotionTranslation.fromWire(
                        map,
                        mode: mode,
                        maxDepth: maxDepth,
                        depth: (depth) + 1,
                      ).fold<PromotionTranslation?>((decoded) => decoded, (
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
            : PatchValue<List<PromotionTranslation>>.set(translationsDecoded);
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
      return BoundaryErr<PromotionPatch>(
        targetType: 'PromotionPatch',
        violations: violations,
      );
    }
    return BoundaryOk<PromotionPatch>(
      PromotionPatch(
        usageLimit: usageLimitValue ?? const PatchValue<int?>.unchanged(),
        actions:
            actionsValue ??
            const PatchValue<List<ConfigurableOperation>>.unchanged(),
        conditions:
            conditionsValue ??
            const PatchValue<List<ConfigurableOperation>>.unchanged(),
        couponCode: couponCodeValue ?? const PatchValue<String?>.unchanged(),
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        customFields:
            customFieldsValue ?? const PatchValue<Object?>.unchanged(),
        description: descriptionValue ?? const PatchValue<String>.unchanged(),
        enabled: enabledValue ?? const PatchValue<bool>.unchanged(),
        endsAt: endsAtValue ?? const PatchValue<DateTime?>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        name: nameValue ?? const PatchValue<String>.unchanged(),
        perCustomerUsageLimit:
            perCustomerUsageLimitValue ?? const PatchValue<int?>.unchanged(),
        startsAt: startsAtValue ?? const PatchValue<DateTime?>.unchanged(),
        translations:
            translationsValue ??
            const PatchValue<List<PromotionTranslation>>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
      ),
    );
  }
}

class PromotionMockData {
  PromotionMockData._();

  static Promotion single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'PromotionMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return Promotion.fromTrusted(
      usageLimit: seed % 97 + 154,
      actions: [
        ?ConfigurableOperationMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
      conditions: [
        ?ConfigurableOperationMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
      couponCode: 'couponcode-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      description: 'description-${seed}',
      enabled: (seed + 465) % 2 == 0,
      endsAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 307)),
      id: 'id-${seed}',
      name: 'name-${seed}',
      perCustomerUsageLimit: seed % 97 + 749,
      startsAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 204)),
      translations: [
        ?PromotionTranslationMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static Promotion? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<Promotion> list({int count = 10}) {
    return List<Promotion>.generate(count, (index) => single(seed: index));
  }

  static PromotionPatch samplePatch() {
    var patch = PromotionPatch();
    patch = patch.withUsageLimit(0 % 97 + 154);
    patch = patch.withCouponCode('couponcode-${0}');
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withDescription('description-${0}');
    patch = patch.withEnabled((0 + 465) % 2 == 0);
    patch = patch.withEndsAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 307)),
    );
    patch = patch.withId('id-${0}');
    patch = patch.withName('name-${0}');
    patch = patch.withPerCustomerUsageLimit(0 % 97 + 749);
    patch = patch.withStartsAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 204)),
    );
    patch = patch.withUpdatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 334)),
    );
    return patch;
  }
}

class PromotionWireFixtures {
  PromotionWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return PromotionMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..['usageLimit'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('actions'));
    maps.add(Map<String, Object?>.of(base)..['actions'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('conditions'));
    maps.add(Map<String, Object?>.of(base)..['conditions'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..['couponCode'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('description'));
    maps.add(Map<String, Object?>.of(base)..['description'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('enabled'));
    maps.add(Map<String, Object?>.of(base)..['enabled'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['endsAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(
      Map<String, Object?>.of(base)..['perCustomerUsageLimit'] = 'not-an-int',
    );
    maps.add(Map<String, Object?>.of(base)..['startsAt'] = 'not-a-datetime');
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

/// Typed lenses over [Promotion] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `Promotion.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class PromotionLenses {
  const PromotionLenses();

  ZorphyLens<Promotion, int?> get usageLimit =>
      const ZorphyLens<Promotion, int?>(
        path: Promotion.usageLimitPointer,
        get: _getUsageLimit,
        set: _setUsageLimit,
      );

  static int? _getUsageLimit(Promotion root) => root.usageLimit;

  static Promotion _setUsageLimit(Promotion root, int? value) =>
      root.copyWith(usageLimit: value);

  ZorphyLens<Promotion, List<ConfigurableOperation>> get actions =>
      const ZorphyLens<Promotion, List<ConfigurableOperation>>(
        path: Promotion.actionsPointer,
        get: _getActions,
        set: _setActions,
      );

  static List<ConfigurableOperation> _getActions(Promotion root) =>
      root.actions;

  static Promotion _setActions(
    Promotion root,
    List<ConfigurableOperation> value,
  ) => root.copyWith(actions: value);

  ZorphyLens<Promotion, List<ConfigurableOperation>> get conditions =>
      const ZorphyLens<Promotion, List<ConfigurableOperation>>(
        path: Promotion.conditionsPointer,
        get: _getConditions,
        set: _setConditions,
      );

  static List<ConfigurableOperation> _getConditions(Promotion root) =>
      root.conditions;

  static Promotion _setConditions(
    Promotion root,
    List<ConfigurableOperation> value,
  ) => root.copyWith(conditions: value);

  ZorphyLens<Promotion, String?> get couponCode =>
      const ZorphyLens<Promotion, String?>(
        path: Promotion.couponCodePointer,
        get: _getCouponCode,
        set: _setCouponCode,
      );

  static String? _getCouponCode(Promotion root) => root.couponCode;

  static Promotion _setCouponCode(Promotion root, String? value) =>
      root.copyWith(couponCode: value);

  ZorphyLens<Promotion, DateTime> get createdAt =>
      const ZorphyLens<Promotion, DateTime>(
        path: Promotion.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(Promotion root) => root.createdAt;

  static Promotion _setCreatedAt(Promotion root, DateTime value) =>
      root.copyWith(createdAt: value);

  ZorphyLens<Promotion, Object?> get customFields =>
      const ZorphyLens<Promotion, Object?>(
        path: Promotion.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static Object? _getCustomFields(Promotion root) => root.customFields;

  static Promotion _setCustomFields(Promotion root, Object? value) =>
      root.copyWith(customFields: value);

  ZorphyLens<Promotion, String> get description =>
      const ZorphyLens<Promotion, String>(
        path: Promotion.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static String _getDescription(Promotion root) => root.description;

  static Promotion _setDescription(Promotion root, String value) =>
      root.copyWith(description: value);

  ZorphyLens<Promotion, bool> get enabled => const ZorphyLens<Promotion, bool>(
    path: Promotion.enabledPointer,
    get: _getEnabled,
    set: _setEnabled,
  );

  static bool _getEnabled(Promotion root) => root.enabled;

  static Promotion _setEnabled(Promotion root, bool value) =>
      root.copyWith(enabled: value);

  ZorphyLens<Promotion, DateTime?> get endsAt =>
      const ZorphyLens<Promotion, DateTime?>(
        path: Promotion.endsAtPointer,
        get: _getEndsAt,
        set: _setEndsAt,
      );

  static DateTime? _getEndsAt(Promotion root) => root.endsAt;

  static Promotion _setEndsAt(Promotion root, DateTime? value) =>
      root.copyWith(endsAt: value);

  ZorphyLens<Promotion, String> get id => const ZorphyLens<Promotion, String>(
    path: Promotion.idPointer,
    get: _getId,
    set: _setId,
  );

  static String _getId(Promotion root) => root.id;

  static Promotion _setId(Promotion root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<Promotion, String> get name => const ZorphyLens<Promotion, String>(
    path: Promotion.namePointer,
    get: _getName,
    set: _setName,
  );

  static String _getName(Promotion root) => root.name;

  static Promotion _setName(Promotion root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<Promotion, int?> get perCustomerUsageLimit =>
      const ZorphyLens<Promotion, int?>(
        path: Promotion.perCustomerUsageLimitPointer,
        get: _getPerCustomerUsageLimit,
        set: _setPerCustomerUsageLimit,
      );

  static int? _getPerCustomerUsageLimit(Promotion root) =>
      root.perCustomerUsageLimit;

  static Promotion _setPerCustomerUsageLimit(Promotion root, int? value) =>
      root.copyWith(perCustomerUsageLimit: value);

  ZorphyLens<Promotion, DateTime?> get startsAt =>
      const ZorphyLens<Promotion, DateTime?>(
        path: Promotion.startsAtPointer,
        get: _getStartsAt,
        set: _setStartsAt,
      );

  static DateTime? _getStartsAt(Promotion root) => root.startsAt;

  static Promotion _setStartsAt(Promotion root, DateTime? value) =>
      root.copyWith(startsAt: value);

  ZorphyLens<Promotion, List<PromotionTranslation>> get translations =>
      const ZorphyLens<Promotion, List<PromotionTranslation>>(
        path: Promotion.translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static List<PromotionTranslation> _getTranslations(Promotion root) =>
      root.translations;

  static Promotion _setTranslations(
    Promotion root,
    List<PromotionTranslation> value,
  ) => root.copyWith(translations: value);

  ZorphyLens<Promotion, DateTime> get updatedAt =>
      const ZorphyLens<Promotion, DateTime>(
        path: Promotion.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(Promotion root) => root.updatedAt;

  static Promotion _setUpdatedAt(Promotion root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [Promotion] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `PromotionFields.all`.
abstract final class PromotionFields {
  static const ZorphyField<Promotion, int?> usageLimit =
      ZorphyField<Promotion, int?>(
        name: 'usageLimit',
        jsonKey: 'usageLimit',
        pointer: Promotion.usageLimitPointer,
        get: _getUsageLimit,
        set: _setUsageLimit,
      );

  static const ZorphyField<Promotion, List<ConfigurableOperation>> actions =
      ZorphyField<Promotion, List<ConfigurableOperation>>(
        name: 'actions',
        jsonKey: 'actions',
        pointer: Promotion.actionsPointer,
        get: _getActions,
        set: _setActions,
      );

  static const ZorphyField<Promotion, List<ConfigurableOperation>> conditions =
      ZorphyField<Promotion, List<ConfigurableOperation>>(
        name: 'conditions',
        jsonKey: 'conditions',
        pointer: Promotion.conditionsPointer,
        get: _getConditions,
        set: _setConditions,
      );

  static const ZorphyField<Promotion, String?> couponCode =
      ZorphyField<Promotion, String?>(
        name: 'couponCode',
        jsonKey: 'couponCode',
        pointer: Promotion.couponCodePointer,
        get: _getCouponCode,
        set: _setCouponCode,
      );

  static const ZorphyField<Promotion, DateTime> createdAt =
      ZorphyField<Promotion, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: Promotion.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<Promotion, Object?> customFields =
      ZorphyField<Promotion, Object?>(
        name: 'customFields',
        jsonKey: 'customFields',
        pointer: Promotion.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static const ZorphyField<Promotion, String> description =
      ZorphyField<Promotion, String>(
        name: 'description',
        jsonKey: 'description',
        pointer: Promotion.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static const ZorphyField<Promotion, bool> enabled =
      ZorphyField<Promotion, bool>(
        name: 'enabled',
        jsonKey: 'enabled',
        pointer: Promotion.enabledPointer,
        get: _getEnabled,
        set: _setEnabled,
      );

  static const ZorphyField<Promotion, DateTime?> endsAt =
      ZorphyField<Promotion, DateTime?>(
        name: 'endsAt',
        jsonKey: 'endsAt',
        pointer: Promotion.endsAtPointer,
        get: _getEndsAt,
        set: _setEndsAt,
      );

  static const ZorphyField<Promotion, String> id =
      ZorphyField<Promotion, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: Promotion.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<Promotion, String> name =
      ZorphyField<Promotion, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: Promotion.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<Promotion, int?> perCustomerUsageLimit =
      ZorphyField<Promotion, int?>(
        name: 'perCustomerUsageLimit',
        jsonKey: 'perCustomerUsageLimit',
        pointer: Promotion.perCustomerUsageLimitPointer,
        get: _getPerCustomerUsageLimit,
        set: _setPerCustomerUsageLimit,
      );

  static const ZorphyField<Promotion, DateTime?> startsAt =
      ZorphyField<Promotion, DateTime?>(
        name: 'startsAt',
        jsonKey: 'startsAt',
        pointer: Promotion.startsAtPointer,
        get: _getStartsAt,
        set: _setStartsAt,
      );

  static const ZorphyField<Promotion, List<PromotionTranslation>> translations =
      ZorphyField<Promotion, List<PromotionTranslation>>(
        name: 'translations',
        jsonKey: 'translations',
        pointer: Promotion.translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static const ZorphyField<Promotion, DateTime> updatedAt =
      ZorphyField<Promotion, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: Promotion.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<Promotion, Object?>> all = List.unmodifiable([
    usageLimit.asObject,
    actions.asObject,
    conditions.asObject,
    couponCode.asObject,
    createdAt.asObject,
    customFields.asObject,
    description.asObject,
    enabled.asObject,
    endsAt.asObject,
    id.asObject,
    name.asObject,
    perCustomerUsageLimit.asObject,
    startsAt.asObject,
    translations.asObject,
    updatedAt.asObject,
  ]);

  static int? _getUsageLimit(Promotion root) => root.usageLimit;

  static Promotion _setUsageLimit(Promotion root, int? value) =>
      root.copyWith(usageLimit: value);

  static List<ConfigurableOperation> _getActions(Promotion root) =>
      root.actions;

  static Promotion _setActions(
    Promotion root,
    List<ConfigurableOperation> value,
  ) => root.copyWith(actions: value);

  static List<ConfigurableOperation> _getConditions(Promotion root) =>
      root.conditions;

  static Promotion _setConditions(
    Promotion root,
    List<ConfigurableOperation> value,
  ) => root.copyWith(conditions: value);

  static String? _getCouponCode(Promotion root) => root.couponCode;

  static Promotion _setCouponCode(Promotion root, String? value) =>
      root.copyWith(couponCode: value);

  static DateTime _getCreatedAt(Promotion root) => root.createdAt;

  static Promotion _setCreatedAt(Promotion root, DateTime value) =>
      root.copyWith(createdAt: value);

  static Object? _getCustomFields(Promotion root) => root.customFields;

  static Promotion _setCustomFields(Promotion root, Object? value) =>
      root.copyWith(customFields: value);

  static String _getDescription(Promotion root) => root.description;

  static Promotion _setDescription(Promotion root, String value) =>
      root.copyWith(description: value);

  static bool _getEnabled(Promotion root) => root.enabled;

  static Promotion _setEnabled(Promotion root, bool value) =>
      root.copyWith(enabled: value);

  static DateTime? _getEndsAt(Promotion root) => root.endsAt;

  static Promotion _setEndsAt(Promotion root, DateTime? value) =>
      root.copyWith(endsAt: value);

  static String _getId(Promotion root) => root.id;

  static Promotion _setId(Promotion root, String value) =>
      root.copyWith(id: value);

  static String _getName(Promotion root) => root.name;

  static Promotion _setName(Promotion root, String value) =>
      root.copyWith(name: value);

  static int? _getPerCustomerUsageLimit(Promotion root) =>
      root.perCustomerUsageLimit;

  static Promotion _setPerCustomerUsageLimit(Promotion root, int? value) =>
      root.copyWith(perCustomerUsageLimit: value);

  static DateTime? _getStartsAt(Promotion root) => root.startsAt;

  static Promotion _setStartsAt(Promotion root, DateTime? value) =>
      root.copyWith(startsAt: value);

  static List<PromotionTranslation> _getTranslations(Promotion root) =>
      root.translations;

  static Promotion _setTranslations(
    Promotion root,
    List<PromotionTranslation> value,
  ) => root.copyWith(translations: value);

  static DateTime _getUpdatedAt(Promotion root) => root.updatedAt;

  static Promotion _setUpdatedAt(Promotion root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// The reflection-free descriptor for [Promotion] (issue #251).
final class _PromotionDescriptor
    implements
        ZorphySingleKeyDescriptor<Promotion>,
        ZorphyPatchWireDecodable<Promotion>,
        ZorphyKeyMapDigestible<Promotion>,
        ZorphySingleKeyDigestible<Promotion> {
  const _PromotionDescriptor._();

  static final List<ZorphyDescriptorField<Promotion, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<Promotion, Object?>(
      'usageLimit',
      (entity) => entity.usageLimit,
      (entity, value) => entity.copyWith(usageLimit: value as int?),
    )),
    (ZorphyDescriptorField<Promotion, Object?>(
      'actions',
      (entity) => entity.actions,
      (entity, value) =>
          entity.copyWith(actions: value as List<ConfigurableOperation>),
    )),
    (ZorphyDescriptorField<Promotion, Object?>(
      'conditions',
      (entity) => entity.conditions,
      (entity, value) =>
          entity.copyWith(conditions: value as List<ConfigurableOperation>),
    )),
    (ZorphyDescriptorField<Promotion, Object?>(
      'couponCode',
      (entity) => entity.couponCode,
      (entity, value) => entity.copyWith(couponCode: value as String?),
    )),
    (ZorphyDescriptorField<Promotion, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<Promotion, Object?>(
      'customFields',
      (entity) => entity.customFields,
      (entity, value) => entity.copyWith(customFields: value),
    )),
    (ZorphyDescriptorField<Promotion, Object?>(
      'description',
      (entity) => entity.description,
      (entity, value) => entity.copyWith(description: value as String),
    )),
    (ZorphyDescriptorField<Promotion, Object?>(
      'enabled',
      (entity) => entity.enabled,
      (entity, value) => entity.copyWith(enabled: value as bool),
    )),
    (ZorphyDescriptorField<Promotion, Object?>(
      'endsAt',
      (entity) => entity.endsAt,
      (entity, value) => entity.copyWith(endsAt: value as DateTime?),
    )),
    (ZorphyDescriptorField<Promotion, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<Promotion, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<Promotion, Object?>(
      'perCustomerUsageLimit',
      (entity) => entity.perCustomerUsageLimit,
      (entity, value) => entity.copyWith(perCustomerUsageLimit: value as int?),
    )),
    (ZorphyDescriptorField<Promotion, Object?>(
      'startsAt',
      (entity) => entity.startsAt,
      (entity, value) => entity.copyWith(startsAt: value as DateTime?),
    )),
    (ZorphyDescriptorField<Promotion, Object?>(
      'translations',
      (entity) => entity.translations,
      (entity, value) =>
          entity.copyWith(translations: value as List<PromotionTranslation>),
    )),
    (ZorphyDescriptorField<Promotion, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    Promotion.usageLimitPointer,
    Promotion.actionsPointer,
    Promotion.conditionsPointer,
    Promotion.couponCodePointer,
    Promotion.createdAtPointer,
    Promotion.customFieldsPointer,
    Promotion.descriptionPointer,
    Promotion.enabledPointer,
    Promotion.endsAtPointer,
    Promotion.idPointer,
    Promotion.namePointer,
    Promotion.perCustomerUsageLimitPointer,
    Promotion.startsAtPointer,
    Promotion.translationsPointer,
    Promotion.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    Promotion.usageLimitPointer,
    Promotion.actionsPointer,
    Promotion.conditionsPointer,
    Promotion.couponCodePointer,
    Promotion.createdAtPointer,
    Promotion.customFieldsPointer,
    Promotion.descriptionPointer,
    Promotion.enabledPointer,
    Promotion.endsAtPointer,
    Promotion.idPointer,
    Promotion.namePointer,
    Promotion.perCustomerUsageLimitPointer,
    Promotion.startsAtPointer,
    Promotion.translationsPointer,
    Promotion.updatedAtPointer,
  ];

  String get typeName {
    return 'Promotion';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<Promotion, Object?>> get principalKeyFields {
    return [
      ZorphyDescriptorField<Promotion, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<Promotion, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(Promotion entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(Promotion entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'Promotion',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(Promotion entity) {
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

  Object? keyComponent(Promotion entity, String field) {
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
          path: Promotion.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'Promotion',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<Promotion, Object?>> get fields {
    return [
      ZorphyDescriptorField<Promotion, Object?>(
        'usageLimit',
        (entity) => entity.usageLimit,
        (entity, value) => entity.copyWith(usageLimit: value as int?),
      ),
      ZorphyDescriptorField<Promotion, Object?>(
        'actions',
        (entity) => entity.actions,
        (entity, value) =>
            entity.copyWith(actions: value as List<ConfigurableOperation>),
      ),
      ZorphyDescriptorField<Promotion, Object?>(
        'conditions',
        (entity) => entity.conditions,
        (entity, value) =>
            entity.copyWith(conditions: value as List<ConfigurableOperation>),
      ),
      ZorphyDescriptorField<Promotion, Object?>(
        'couponCode',
        (entity) => entity.couponCode,
        (entity, value) => entity.copyWith(couponCode: value as String?),
      ),
      ZorphyDescriptorField<Promotion, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<Promotion, Object?>(
        'customFields',
        (entity) => entity.customFields,
        (entity, value) => entity.copyWith(customFields: value),
      ),
      ZorphyDescriptorField<Promotion, Object?>(
        'description',
        (entity) => entity.description,
        (entity, value) => entity.copyWith(description: value as String),
      ),
      ZorphyDescriptorField<Promotion, Object?>(
        'enabled',
        (entity) => entity.enabled,
        (entity, value) => entity.copyWith(enabled: value as bool),
      ),
      ZorphyDescriptorField<Promotion, Object?>(
        'endsAt',
        (entity) => entity.endsAt,
        (entity, value) => entity.copyWith(endsAt: value as DateTime?),
      ),
      ZorphyDescriptorField<Promotion, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<Promotion, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<Promotion, Object?>(
        'perCustomerUsageLimit',
        (entity) => entity.perCustomerUsageLimit,
        (entity, value) =>
            entity.copyWith(perCustomerUsageLimit: value as int?),
      ),
      ZorphyDescriptorField<Promotion, Object?>(
        'startsAt',
        (entity) => entity.startsAt,
        (entity, value) => entity.copyWith(startsAt: value as DateTime?),
      ),
      ZorphyDescriptorField<Promotion, Object?>(
        'translations',
        (entity) => entity.translations,
        (entity, value) =>
            entity.copyWith(translations: value as List<PromotionTranslation>),
      ),
      ZorphyDescriptorField<Promotion, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  List<ZorphyIndex<Promotion>> get indexes {
    return const <ZorphyIndex<Promotion>>[];
  }

  ZorphyPatch<Promotion> diff(Promotion previous, Promotion next) {
    return PromotionPatch.diff(previous, next);
  }

  Promotion applyPatch(Promotion entity, ZorphyPatch<Promotion> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(Promotion entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<Promotion> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return Promotion.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<Promotion>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return PromotionPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<Promotion>>>(
          (value) => BoundaryOk<ZorphyPatch<Promotion>>(value),
          (error) => BoundaryErr<ZorphyPatch<Promotion>>(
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

  Object principalKeyOf(Promotion entity) {
    return entity.id;
  }

  ZorphyDescriptorField<Promotion, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(
    ZorphyPatch<Promotion> a,
    ZorphyPatch<Promotion> b,
  ) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<Promotion> composePatches(
    ZorphyPatch<Promotion> base,
    ZorphyPatch<Promotion> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<Promotion, Object?>? _descriptorByPointer(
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
