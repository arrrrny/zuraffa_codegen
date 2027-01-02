// dart format width=80
part of 'tax_rate.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class TaxRate
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  const TaxRate.fromTrusted({
    required this.category,
    required this.createdAt,
    this.customFields,
    this.customerGroup,
    required this.enabled,
    required this.id,
    required this.name,
    required this.updatedAt,
    required this.value,
    required this.zone,
  });

  final TaxCategory category;

  final DateTime createdAt;

  final Object? customFields;

  final CustomerGroup? customerGroup;

  final bool enabled;

  final String id;

  final String name;

  final DateTime updatedAt;

  final double value;

  final Zone zone;

  static const TaxRateLenses lenses = TaxRateLenses();

  static const ZorphySingleKeyDescriptor<TaxRate> descriptor =
      _TaxRateDescriptor._();

  static const String categoryPointer = '/category';

  static const String createdAtPointer = '/createdAt';

  static const String customFieldsPointer = '/customFields';

  static const String customerGroupPointer = '/customerGroup';

  static const String enabledPointer = '/enabled';

  static const String idPointer = '/id';

  static const String namePointer = '/name';

  static const String updatedAtPointer = '/updatedAt';

  static const String valuePointer = '/value';

  static const String zonePointer = '/zone';

  TaxRateCopyWith get copyWith => _TaxRateCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TaxRate &&
        this.category == other.category &&
        this.createdAt == other.createdAt &&
        this.customFields == other.customFields &&
        this.customerGroup == other.customerGroup &&
        this.enabled == other.enabled &&
        this.id == other.id &&
        this.name == other.name &&
        this.updatedAt == other.updatedAt &&
        this.value == other.value &&
        this.zone == other.zone;
  }

  @override
  int get hashCode => Object.hashAll([
    category,
    createdAt,
    customFields,
    customerGroup,
    enabled,
    id,
    name,
    updatedAt,
    value,
    zone,
  ]);

  @override
  String toString() =>
      'TaxRate(category: ${category}, createdAt: ${createdAt}, customFields: ${customFields}, customerGroup: ${customerGroup}, enabled: ${enabled}, id: ${id}, name: ${name}, updatedAt: ${updatedAt}, value: ${value}, zone: ${zone})';

  String get principalKey => id;

  static ZorphyBoundaryResult<TaxRate> fromWire(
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
      return BoundaryErr<TaxRate>(
        targetType: 'TaxRate',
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
          'category',
          'createdAt',
          'customFields',
          'customerGroup',
          'enabled',
          'id',
          'name',
          'updatedAt',
          'value',
          'zone',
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
    final Object? raw_category = rawMap['category'];
    TaxCategory? _category;
    final map_category = _boundaryObject(
      raw_category,
      categoryPointer,
      violations,
    );
    if (map_category != null) {
      TaxCategory.fromWire(
        map_category,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _category = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, categoryPointer),
        ),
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
    final Object? raw_customerGroup = rawMap['customerGroup'];
    CustomerGroup? _customerGroup;
    if (raw_customerGroup != null) {
      final map_customerGroup = _boundaryObject(
        raw_customerGroup,
        customerGroupPointer,
        violations,
      );
      if (map_customerGroup != null) {
        CustomerGroup.fromWire(
          map_customerGroup,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _customerGroup = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, customerGroupPointer),
          ),
        );
      }
    }
    final Object? raw_enabled = rawMap['enabled'];
    final bool? _enabled = _boundaryAs<bool>(
      raw_enabled,
      enabledPointer,
      violations,
    );
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    final Object? raw_value = rawMap['value'];
    final double? _value = _boundaryDouble(raw_value, valuePointer, violations);
    final Object? raw_zone = rawMap['zone'];
    Zone? _zone;
    final map_zone = _boundaryObject(raw_zone, zonePointer, violations);
    if (map_zone != null) {
      Zone.fromWire(
        map_zone,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _zone = value;
        },
        (error) =>
            violations.addAll(_boundaryPrefix(error.violations, zonePointer)),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<TaxRate>(
        targetType: 'TaxRate',
        violations: violations,
      );
    }
    return BoundaryOk<TaxRate>(
      TaxRate.fromTrusted(
        category: _category!,
        createdAt: _createdAt!,
        customFields: _customFields,
        customerGroup: _customerGroup,
        enabled: _enabled!,
        id: _id!,
        name: _name!,
        updatedAt: _updatedAt!,
        value: _value!,
        zone: _zone!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding TaxRate',
      );
    }
    final map = <String, Object?>{};
    map['category'] = this.category.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    map['createdAt'] = this.createdAt.toIso8601String();
    final _customFields = this.customFields;
    if (_customFields != null) {
      map['customFields'] = _customFields;
    }
    final _customerGroup = this.customerGroup;
    if (_customerGroup != null) {
      map['customerGroup'] = _customerGroup.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    map['enabled'] = this.enabled;
    map['id'] = this.id;
    map['name'] = this.name;
    map['updatedAt'] = this.updatedAt.toIso8601String();
    map['value'] = this.value;
    map['zone'] = this.zone.toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<TaxRate> fromJson(Map<String, dynamic> json) {
    return TaxRate.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [TaxRate].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<TaxRate, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      categoryPointer => ZorphyLens<TaxRate, Object?>(
        path: categoryPointer,
        get: (root) => root.category,
        set: (root, value) => root.copyWith(category: value as TaxCategory),
      ),
      createdAtPointer => ZorphyLens<TaxRate, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      customFieldsPointer => ZorphyLens<TaxRate, Object?>(
        path: customFieldsPointer,
        get: (root) => root.customFields,
        set: (root, value) => root.copyWith(customFields: value),
      ),
      customerGroupPointer => ZorphyLens<TaxRate, Object?>(
        path: customerGroupPointer,
        get: (root) => root.customerGroup,
        set: (root, value) =>
            root.copyWith(customerGroup: value as CustomerGroup?),
      ),
      enabledPointer => ZorphyLens<TaxRate, Object?>(
        path: enabledPointer,
        get: (root) => root.enabled,
        set: (root, value) => root.copyWith(enabled: value as bool),
      ),
      idPointer => ZorphyLens<TaxRate, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      namePointer => ZorphyLens<TaxRate, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      updatedAtPointer => ZorphyLens<TaxRate, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      valuePointer => ZorphyLens<TaxRate, Object?>(
        path: valuePointer,
        get: (root) => root.value,
        set: (root, value) => root.copyWith(value: value as double),
      ),
      zonePointer => ZorphyLens<TaxRate, Object?>(
        path: zonePointer,
        get: (root) => root.zone,
        set: (root, value) => root.copyWith(zone: value as Zone),
      ),
      _ => null,
    };
  }
}

abstract interface class TaxRateCopyWith {
  TaxRate call({
    TaxCategory? category,
    DateTime? createdAt,
    Object? customFields = _sentinel,
    Object? customerGroup = _sentinel,
    bool? enabled,
    String? id,
    String? name,
    DateTime? updatedAt,
    double? value,
    Zone? zone,
  });
}

final class _TaxRateCopyWith implements TaxRateCopyWith {
  const _TaxRateCopyWith(this._value);

  final TaxRate _value;

  @override
  TaxRate call({
    Object? category,
    Object? createdAt,
    Object? customFields = _sentinel,
    Object? customerGroup = _sentinel,
    Object? enabled,
    Object? id,
    Object? name,
    Object? updatedAt,
    Object? value,
    Object? zone,
  }) {
    _value;
    return TaxRate.fromTrusted(
      category: category == null ? _value.category : category as TaxCategory,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      customFields: _zorphyCopyWithIdentical(customFields, _sentinel)
          ? _value.customFields
          : customFields,
      customerGroup: _zorphyCopyWithIdentical(customerGroup, _sentinel)
          ? _value.customerGroup
          : customerGroup as CustomerGroup?,
      enabled: enabled == null ? _value.enabled : enabled as bool,
      id: id == null ? _value.id : id as String,
      name: name == null ? _value.name : name as String,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
      value: value == null ? _value.value : value as double,
      zone: zone == null ? _value.zone : zone as Zone,
    );
  }
}

final class TaxRatePatch implements ZorphyPatch<TaxRate> {
  TaxRatePatch({
    PatchValue<TaxCategory> category = const PatchValue.unchanged(),
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<Object?> customFields = const PatchValue.unchanged(),
    PatchValue<CustomerGroup?> customerGroup = const PatchValue.unchanged(),
    PatchValue<bool> enabled = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<String> name = const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
    PatchValue<double> value = const PatchValue.unchanged(),
    PatchValue<Zone> zone = const PatchValue.unchanged(),
  }) : category = category,
       createdAt = createdAt,
       customFields = customFields,
       customerGroup = customerGroup,
       enabled = enabled,
       id = id,
       name = name,
       updatedAt = updatedAt,
       value = value,
       zone = zone;

  final PatchValue<TaxCategory> category;

  final PatchValue<DateTime> createdAt;

  final PatchValue<Object?> customFields;

  final PatchValue<CustomerGroup?> customerGroup;

  final PatchValue<bool> enabled;

  final PatchValue<String> id;

  final PatchValue<String> name;

  final PatchValue<DateTime> updatedAt;

  final PatchValue<double> value;

  final PatchValue<Zone> zone;

  TaxRatePatch withCategory(TaxCategory value) {
    return TaxRatePatch(
      category: PatchValue.set(value),
      createdAt: this.createdAt,
      customFields: this.customFields,
      customerGroup: this.customerGroup,
      enabled: this.enabled,
      id: this.id,
      name: this.name,
      updatedAt: this.updatedAt,
      value: this.value,
      zone: this.zone,
    );
  }

  TaxRatePatch withCreatedAt(DateTime value) {
    return TaxRatePatch(
      category: this.category,
      createdAt: PatchValue.set(value),
      customFields: this.customFields,
      customerGroup: this.customerGroup,
      enabled: this.enabled,
      id: this.id,
      name: this.name,
      updatedAt: this.updatedAt,
      value: this.value,
      zone: this.zone,
    );
  }

  TaxRatePatch withCustomFields(Object? value) {
    return TaxRatePatch(
      category: this.category,
      createdAt: this.createdAt,
      customFields: PatchValue.set(value),
      customerGroup: this.customerGroup,
      enabled: this.enabled,
      id: this.id,
      name: this.name,
      updatedAt: this.updatedAt,
      value: this.value,
      zone: this.zone,
    );
  }

  TaxRatePatch withCustomerGroup(CustomerGroup? value) {
    return TaxRatePatch(
      category: this.category,
      createdAt: this.createdAt,
      customFields: this.customFields,
      customerGroup: PatchValue.set(value),
      enabled: this.enabled,
      id: this.id,
      name: this.name,
      updatedAt: this.updatedAt,
      value: this.value,
      zone: this.zone,
    );
  }

  TaxRatePatch withEnabled(bool value) {
    return TaxRatePatch(
      category: this.category,
      createdAt: this.createdAt,
      customFields: this.customFields,
      customerGroup: this.customerGroup,
      enabled: PatchValue.set(value),
      id: this.id,
      name: this.name,
      updatedAt: this.updatedAt,
      value: this.value,
      zone: this.zone,
    );
  }

  TaxRatePatch withId(String value) {
    return TaxRatePatch(
      category: this.category,
      createdAt: this.createdAt,
      customFields: this.customFields,
      customerGroup: this.customerGroup,
      enabled: this.enabled,
      id: PatchValue.set(value),
      name: this.name,
      updatedAt: this.updatedAt,
      value: this.value,
      zone: this.zone,
    );
  }

  TaxRatePatch withName(String value) {
    return TaxRatePatch(
      category: this.category,
      createdAt: this.createdAt,
      customFields: this.customFields,
      customerGroup: this.customerGroup,
      enabled: this.enabled,
      id: this.id,
      name: PatchValue.set(value),
      updatedAt: this.updatedAt,
      value: this.value,
      zone: this.zone,
    );
  }

  TaxRatePatch withUpdatedAt(DateTime value) {
    return TaxRatePatch(
      category: this.category,
      createdAt: this.createdAt,
      customFields: this.customFields,
      customerGroup: this.customerGroup,
      enabled: this.enabled,
      id: this.id,
      name: this.name,
      updatedAt: PatchValue.set(value),
      value: this.value,
      zone: this.zone,
    );
  }

  TaxRatePatch withValue(double value) {
    return TaxRatePatch(
      category: this.category,
      createdAt: this.createdAt,
      customFields: this.customFields,
      customerGroup: this.customerGroup,
      enabled: this.enabled,
      id: this.id,
      name: this.name,
      updatedAt: this.updatedAt,
      value: PatchValue.set(value),
      zone: this.zone,
    );
  }

  TaxRatePatch withZone(Zone value) {
    return TaxRatePatch(
      category: this.category,
      createdAt: this.createdAt,
      customFields: this.customFields,
      customerGroup: this.customerGroup,
      enabled: this.enabled,
      id: this.id,
      name: this.name,
      updatedAt: this.updatedAt,
      value: this.value,
      zone: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return category.isUnchanged &&
        createdAt.isUnchanged &&
        customFields.isUnchanged &&
        customerGroup.isUnchanged &&
        enabled.isUnchanged &&
        id.isUnchanged &&
        name.isUnchanged &&
        updatedAt.isUnchanged &&
        value.isUnchanged &&
        zone.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.category.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? TaxRate.categoryPointer
            : '${TaxRate.categoryPointer}$pointer',
      );
    }
    for (final pointer in this.createdAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? TaxRate.createdAtPointer
            : '${TaxRate.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.customFields.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? TaxRate.customFieldsPointer
            : '${TaxRate.customFieldsPointer}$pointer',
      );
    }
    for (final pointer in this.customerGroup.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? TaxRate.customerGroupPointer
            : '${TaxRate.customerGroupPointer}$pointer',
      );
    }
    for (final pointer in this.enabled.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? TaxRate.enabledPointer
            : '${TaxRate.enabledPointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty ? TaxRate.idPointer : '${TaxRate.idPointer}$pointer',
      );
    }
    for (final pointer in this.name.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? TaxRate.namePointer
            : '${TaxRate.namePointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? TaxRate.updatedAtPointer
            : '${TaxRate.updatedAtPointer}$pointer',
      );
    }
    for (final pointer in this.value.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? TaxRate.valuePointer
            : '${TaxRate.valuePointer}$pointer',
      );
    }
    for (final pointer in this.zone.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? TaxRate.zonePointer
            : '${TaxRate.zonePointer}$pointer',
      );
    }
    return paths;
  }

  @override
  TaxRate apply(covariant TaxRate target) {
    if (isEmpty) return target;
    return target.copyWith(
      category: this.category.isUnchanged
          ? target.category
          : this.category.valueOrNull,
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
      customFields: this.customFields.isUnchanged
          ? target.customFields
          : this.customFields.valueOrNull,
      customerGroup: this.customerGroup.isUnchanged
          ? target.customerGroup
          : this.customerGroup.valueOrNull,
      enabled: this.enabled.isUnchanged
          ? target.enabled
          : this.enabled.valueOrNull,
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      name: this.name.isUnchanged ? target.name : this.name.valueOrNull,
      updatedAt: this.updatedAt.isUnchanged
          ? target.updatedAt
          : this.updatedAt.valueOrNull,
      value: this.value.isUnchanged ? target.value : this.value.valueOrNull,
      zone: this.zone.isUnchanged ? target.zone : this.zone.valueOrNull,
    );
  }

  @override
  TaxRatePatch compose(ZorphyPatch<TaxRate> next) {
    if (next.isEmpty) return this;
    if (next is! TaxRatePatch) {
      throw ArgumentError.value(
        next,
        'next',
        'TaxRatePatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return TaxRatePatch(
      category: next.category.isUnchanged ? this.category : next.category,
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      customFields: next.customFields.isUnchanged
          ? this.customFields
          : next.customFields,
      customerGroup: next.customerGroup.isUnchanged
          ? this.customerGroup
          : next.customerGroup,
      enabled: next.enabled.isUnchanged ? this.enabled : next.enabled,
      id: next.id.isUnchanged ? this.id : next.id,
      name: next.name.isUnchanged ? this.name : next.name,
      updatedAt: next.updatedAt.isUnchanged ? this.updatedAt : next.updatedAt,
      value: next.value.isUnchanged ? this.value : next.value,
      zone: next.zone.isUnchanged ? this.zone : next.zone,
    );
  }

  @override
  TaxRatePatch invert(TaxRate before) {
    return TaxRatePatch(
      category: this.category.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.category),
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
      customFields: this.customFields.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.customFields),
      customerGroup: this.customerGroup.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.customerGroup),
      enabled: this.enabled.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.enabled),
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      name: this.name.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.name),
      updatedAt: this.updatedAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.updatedAt),
      value: this.value.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.value),
      zone: this.zone.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.zone),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.category.isSet)
      wire['category'] = this.category.valueOrNull?.toWire();
    if (this.createdAt.isSet)
      wire['createdAt'] = this.createdAt.valueOrNull?.toIso8601String();
    if (this.customFields.isSet)
      wire['customFields'] = this.customFields.valueOrNull;
    if (this.customerGroup.isSet)
      wire['customerGroup'] = this.customerGroup.valueOrNull?.toWire();
    if (this.enabled.isSet) wire['enabled'] = this.enabled.valueOrNull;
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.name.isSet) wire['name'] = this.name.valueOrNull;
    if (this.updatedAt.isSet)
      wire['updatedAt'] = this.updatedAt.valueOrNull?.toIso8601String();
    if (this.value.isSet) wire['value'] = this.value.valueOrNull;
    if (this.zone.isSet) wire['zone'] = this.zone.valueOrNull?.toWire();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'TaxRate',
      'patchKind': 'TaxRate',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static TaxRatePatch diff(TaxRate previous, TaxRate next) {
    if (identical(previous, next)) return TaxRatePatch();
    final patch_category = previous.category != next.category
        ? PatchValue<TaxCategory>.set(next.category)
        : const PatchValue<TaxCategory>.unchanged();
    final patch_createdAt = previous.createdAt != next.createdAt
        ? PatchValue<DateTime>.set(next.createdAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_customFields = previous.customFields != next.customFields
        ? PatchValue<Object?>.set(next.customFields)
        : const PatchValue<Object?>.unchanged();
    final patch_customerGroup = previous.customerGroup != next.customerGroup
        ? PatchValue<CustomerGroup?>.set(next.customerGroup)
        : const PatchValue<CustomerGroup?>.unchanged();
    final patch_enabled = previous.enabled != next.enabled
        ? PatchValue<bool>.set(next.enabled)
        : const PatchValue<bool>.unchanged();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_name = previous.name != next.name
        ? PatchValue<String>.set(next.name)
        : const PatchValue<String>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_value = previous.value != next.value
        ? PatchValue<double>.set(next.value)
        : const PatchValue<double>.unchanged();
    final patch_zone = previous.zone != next.zone
        ? PatchValue<Zone>.set(next.zone)
        : const PatchValue<Zone>.unchanged();
    return TaxRatePatch(
      category: patch_category,
      createdAt: patch_createdAt,
      customFields: patch_customFields,
      customerGroup: patch_customerGroup,
      enabled: patch_enabled,
      id: patch_id,
      name: patch_name,
      updatedAt: patch_updatedAt,
      value: patch_value,
      zone: patch_zone,
    );
  }

  static ZorphyBoundaryResult<TaxRatePatch> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<TaxCategory>? categoryValue;
    if (ops != null && ops.containsKey('category')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['category'],
        '$prefix/category',
        violations,
      );
      categoryValue = (() {
        final categoryDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/category',
            violations,
          );
          return map == null
              ? null
              : TaxCategory.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<TaxCategory?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(
                      error.violations,
                      '$prefix/category',
                    ),
                  );
                  return null;
                });
        })();
        return categoryDecoded == null
            ? null
            : PatchValue<TaxCategory>.set(categoryDecoded);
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
    PatchValue<CustomerGroup?>? customerGroupValue;
    if (ops != null && ops.containsKey('customerGroup')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['customerGroup'],
        '$prefix/customerGroup',
        violations,
      );
      customerGroupValue = (() {
        if (rawValue == null) return PatchValue<CustomerGroup?>.set(null);
        final customerGroupDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/customerGroup',
            violations,
          );
          return map == null
              ? null
              : CustomerGroup.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<CustomerGroup?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(
                      error.violations,
                      '$prefix/customerGroup',
                    ),
                  );
                  return null;
                });
        })();
        return customerGroupDecoded == null
            ? null
            : PatchValue<CustomerGroup?>.set(customerGroupDecoded);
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
    PatchValue<double>? valueValue;
    if (ops != null && ops.containsKey('value')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['value'],
        '$prefix/value',
        violations,
      );
      valueValue = (() {
        final valueDecoded = ZorphyPatchWire.asDouble(
          rawValue,
          '$prefix/value',
          violations,
        );
        return valueDecoded == null
            ? null
            : PatchValue<double>.set(valueDecoded);
      })();
    }
    PatchValue<Zone>? zoneValue;
    if (ops != null && ops.containsKey('zone')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['zone'],
        '$prefix/zone',
        violations,
      );
      zoneValue = (() {
        final zoneDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/zone',
            violations,
          );
          return map == null
              ? null
              : Zone.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<Zone?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(error.violations, '$prefix/zone'),
                  );
                  return null;
                });
        })();
        return zoneDecoded == null ? null : PatchValue<Zone>.set(zoneDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<TaxRatePatch>(
        targetType: 'TaxRatePatch',
        violations: violations,
      );
    }
    return BoundaryOk<TaxRatePatch>(
      TaxRatePatch(
        category: categoryValue ?? const PatchValue<TaxCategory>.unchanged(),
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        customFields:
            customFieldsValue ?? const PatchValue<Object?>.unchanged(),
        customerGroup:
            customerGroupValue ?? const PatchValue<CustomerGroup?>.unchanged(),
        enabled: enabledValue ?? const PatchValue<bool>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        name: nameValue ?? const PatchValue<String>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
        value: valueValue ?? const PatchValue<double>.unchanged(),
        zone: zoneValue ?? const PatchValue<Zone>.unchanged(),
      ),
    );
  }
}

class TaxRateMockData {
  TaxRateMockData._();

  static TaxRate single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'TaxRateMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return TaxRate.fromTrusted(
      category: TaxCategoryMockData.single(seed: seed, depth: depth + 1),
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      customerGroup: CustomerGroupMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      enabled: (seed + 465) % 2 == 0,
      id: 'id-${seed}',
      name: 'name-${seed}',
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      value: (seed % 97 + 721).toDouble() + 0.5,
      zone: ZoneMockData.single(seed: seed, depth: depth + 1),
    );
  }

  static TaxRate? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<TaxRate> list({int count = 10}) {
    return List<TaxRate>.generate(count, (index) => single(seed: index));
  }

  static TaxRatePatch samplePatch() {
    var patch = TaxRatePatch();
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withEnabled((0 + 465) % 2 == 0);
    patch = patch.withId('id-${0}');
    patch = patch.withName('name-${0}');
    patch = patch.withUpdatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 334)),
    );
    patch = patch.withValue((0 % 97 + 721).toDouble() + 0.5);
    return patch;
  }
}

class TaxRateWireFixtures {
  TaxRateWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return TaxRateMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('category'));
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('enabled'));
    maps.add(Map<String, Object?>.of(base)..['enabled'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('value'));
    maps.add(Map<String, Object?>.of(base)..['value'] = 'not-a-number');
    maps.add(Map<String, Object?>.of(base)..remove('zone'));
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

double? _boundaryDouble(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is double) {
    return value;
  }
  if (value is num) {
    return value.toDouble();
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'double',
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

/// Typed lenses over [TaxRate] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `TaxRate.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class TaxRateLenses {
  const TaxRateLenses();

  ZorphyLens<TaxRate, TaxCategory> get category =>
      const ZorphyLens<TaxRate, TaxCategory>(
        path: TaxRate.categoryPointer,
        get: _getCategory,
        set: _setCategory,
      );

  static TaxCategory _getCategory(TaxRate root) => root.category;

  static TaxRate _setCategory(TaxRate root, TaxCategory value) =>
      root.copyWith(category: value);

  ZorphyLens<TaxRate, DateTime> get createdAt =>
      const ZorphyLens<TaxRate, DateTime>(
        path: TaxRate.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(TaxRate root) => root.createdAt;

  static TaxRate _setCreatedAt(TaxRate root, DateTime value) =>
      root.copyWith(createdAt: value);

  ZorphyLens<TaxRate, Object?> get customFields =>
      const ZorphyLens<TaxRate, Object?>(
        path: TaxRate.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static Object? _getCustomFields(TaxRate root) => root.customFields;

  static TaxRate _setCustomFields(TaxRate root, Object? value) =>
      root.copyWith(customFields: value);

  ZorphyLens<TaxRate, CustomerGroup?> get customerGroup =>
      const ZorphyLens<TaxRate, CustomerGroup?>(
        path: TaxRate.customerGroupPointer,
        get: _getCustomerGroup,
        set: _setCustomerGroup,
      );

  static CustomerGroup? _getCustomerGroup(TaxRate root) => root.customerGroup;

  static TaxRate _setCustomerGroup(TaxRate root, CustomerGroup? value) =>
      root.copyWith(customerGroup: value);

  ZorphyLens<TaxRate, bool> get enabled => const ZorphyLens<TaxRate, bool>(
    path: TaxRate.enabledPointer,
    get: _getEnabled,
    set: _setEnabled,
  );

  static bool _getEnabled(TaxRate root) => root.enabled;

  static TaxRate _setEnabled(TaxRate root, bool value) =>
      root.copyWith(enabled: value);

  ZorphyLens<TaxRate, String> get id => const ZorphyLens<TaxRate, String>(
    path: TaxRate.idPointer,
    get: _getId,
    set: _setId,
  );

  static String _getId(TaxRate root) => root.id;

  static TaxRate _setId(TaxRate root, String value) => root.copyWith(id: value);

  ZorphyLens<TaxRate, String> get name => const ZorphyLens<TaxRate, String>(
    path: TaxRate.namePointer,
    get: _getName,
    set: _setName,
  );

  static String _getName(TaxRate root) => root.name;

  static TaxRate _setName(TaxRate root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<TaxRate, DateTime> get updatedAt =>
      const ZorphyLens<TaxRate, DateTime>(
        path: TaxRate.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(TaxRate root) => root.updatedAt;

  static TaxRate _setUpdatedAt(TaxRate root, DateTime value) =>
      root.copyWith(updatedAt: value);

  ZorphyLens<TaxRate, double> get value => const ZorphyLens<TaxRate, double>(
    path: TaxRate.valuePointer,
    get: _getValue,
    set: _setValue,
  );

  static double _getValue(TaxRate root) => root.value;

  static TaxRate _setValue(TaxRate root, double value) =>
      root.copyWith(value: value);

  ZorphyLens<TaxRate, Zone> get zone => const ZorphyLens<TaxRate, Zone>(
    path: TaxRate.zonePointer,
    get: _getZone,
    set: _setZone,
  );

  static Zone _getZone(TaxRate root) => root.zone;

  static TaxRate _setZone(TaxRate root, Zone value) =>
      root.copyWith(zone: value);
}

/// Typed field descriptors over [TaxRate] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `TaxRateFields.all`.
abstract final class TaxRateFields {
  static const ZorphyField<TaxRate, TaxCategory> category =
      ZorphyField<TaxRate, TaxCategory>(
        name: 'category',
        jsonKey: 'category',
        pointer: TaxRate.categoryPointer,
        get: _getCategory,
        set: _setCategory,
      );

  static const ZorphyField<TaxRate, DateTime> createdAt =
      ZorphyField<TaxRate, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: TaxRate.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<TaxRate, Object?> customFields =
      ZorphyField<TaxRate, Object?>(
        name: 'customFields',
        jsonKey: 'customFields',
        pointer: TaxRate.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static const ZorphyField<TaxRate, CustomerGroup?> customerGroup =
      ZorphyField<TaxRate, CustomerGroup?>(
        name: 'customerGroup',
        jsonKey: 'customerGroup',
        pointer: TaxRate.customerGroupPointer,
        get: _getCustomerGroup,
        set: _setCustomerGroup,
      );

  static const ZorphyField<TaxRate, bool> enabled = ZorphyField<TaxRate, bool>(
    name: 'enabled',
    jsonKey: 'enabled',
    pointer: TaxRate.enabledPointer,
    get: _getEnabled,
    set: _setEnabled,
  );

  static const ZorphyField<TaxRate, String> id = ZorphyField<TaxRate, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: TaxRate.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<TaxRate, String> name = ZorphyField<TaxRate, String>(
    name: 'name',
    jsonKey: 'name',
    pointer: TaxRate.namePointer,
    get: _getName,
    set: _setName,
  );

  static const ZorphyField<TaxRate, DateTime> updatedAt =
      ZorphyField<TaxRate, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: TaxRate.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static const ZorphyField<TaxRate, double> value =
      ZorphyField<TaxRate, double>(
        name: 'value',
        jsonKey: 'value',
        pointer: TaxRate.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static const ZorphyField<TaxRate, Zone> zone = ZorphyField<TaxRate, Zone>(
    name: 'zone',
    jsonKey: 'zone',
    pointer: TaxRate.zonePointer,
    get: _getZone,
    set: _setZone,
  );

  static final List<ZorphyField<TaxRate, Object?>> all = List.unmodifiable([
    category.asObject,
    createdAt.asObject,
    customFields.asObject,
    customerGroup.asObject,
    enabled.asObject,
    id.asObject,
    name.asObject,
    updatedAt.asObject,
    value.asObject,
    zone.asObject,
  ]);

  static TaxCategory _getCategory(TaxRate root) => root.category;

  static TaxRate _setCategory(TaxRate root, TaxCategory value) =>
      root.copyWith(category: value);

  static DateTime _getCreatedAt(TaxRate root) => root.createdAt;

  static TaxRate _setCreatedAt(TaxRate root, DateTime value) =>
      root.copyWith(createdAt: value);

  static Object? _getCustomFields(TaxRate root) => root.customFields;

  static TaxRate _setCustomFields(TaxRate root, Object? value) =>
      root.copyWith(customFields: value);

  static CustomerGroup? _getCustomerGroup(TaxRate root) => root.customerGroup;

  static TaxRate _setCustomerGroup(TaxRate root, CustomerGroup? value) =>
      root.copyWith(customerGroup: value);

  static bool _getEnabled(TaxRate root) => root.enabled;

  static TaxRate _setEnabled(TaxRate root, bool value) =>
      root.copyWith(enabled: value);

  static String _getId(TaxRate root) => root.id;

  static TaxRate _setId(TaxRate root, String value) => root.copyWith(id: value);

  static String _getName(TaxRate root) => root.name;

  static TaxRate _setName(TaxRate root, String value) =>
      root.copyWith(name: value);

  static DateTime _getUpdatedAt(TaxRate root) => root.updatedAt;

  static TaxRate _setUpdatedAt(TaxRate root, DateTime value) =>
      root.copyWith(updatedAt: value);

  static double _getValue(TaxRate root) => root.value;

  static TaxRate _setValue(TaxRate root, double value) =>
      root.copyWith(value: value);

  static Zone _getZone(TaxRate root) => root.zone;

  static TaxRate _setZone(TaxRate root, Zone value) =>
      root.copyWith(zone: value);
}

/// The reflection-free descriptor for [TaxRate] (issue #251).
final class _TaxRateDescriptor
    implements
        ZorphySingleKeyDescriptor<TaxRate>,
        ZorphyPatchWireDecodable<TaxRate>,
        ZorphyKeyMapDigestible<TaxRate>,
        ZorphySingleKeyDigestible<TaxRate> {
  const _TaxRateDescriptor._();

  static final List<ZorphyDescriptorField<TaxRate, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<TaxRate, Object?>(
      'category',
      (entity) => entity.category,
      (entity, value) => entity.copyWith(category: value as TaxCategory),
    )),
    (ZorphyDescriptorField<TaxRate, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<TaxRate, Object?>(
      'customFields',
      (entity) => entity.customFields,
      (entity, value) => entity.copyWith(customFields: value),
    )),
    (ZorphyDescriptorField<TaxRate, Object?>(
      'customerGroup',
      (entity) => entity.customerGroup,
      (entity, value) =>
          entity.copyWith(customerGroup: value as CustomerGroup?),
    )),
    (ZorphyDescriptorField<TaxRate, Object?>(
      'enabled',
      (entity) => entity.enabled,
      (entity, value) => entity.copyWith(enabled: value as bool),
    )),
    (ZorphyDescriptorField<TaxRate, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<TaxRate, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<TaxRate, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<TaxRate, Object?>(
      'value',
      (entity) => entity.value,
      (entity, value) => entity.copyWith(value: value as double),
    )),
    (ZorphyDescriptorField<TaxRate, Object?>(
      'zone',
      (entity) => entity.zone,
      (entity, value) => entity.copyWith(zone: value as Zone),
    )),
  ];

  static final List<String> _descriptorPointers = [
    TaxRate.categoryPointer,
    TaxRate.createdAtPointer,
    TaxRate.customFieldsPointer,
    TaxRate.customerGroupPointer,
    TaxRate.enabledPointer,
    TaxRate.idPointer,
    TaxRate.namePointer,
    TaxRate.updatedAtPointer,
    TaxRate.valuePointer,
    TaxRate.zonePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    TaxRate.categoryPointer,
    TaxRate.createdAtPointer,
    TaxRate.customFieldsPointer,
    TaxRate.customerGroupPointer,
    TaxRate.enabledPointer,
    TaxRate.idPointer,
    TaxRate.namePointer,
    TaxRate.updatedAtPointer,
    TaxRate.valuePointer,
    TaxRate.zonePointer,
  ];

  String get typeName {
    return 'TaxRate';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<TaxRate, Object?>> get principalKeyFields {
    return [
      ZorphyDescriptorField<TaxRate, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<TaxRate, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(TaxRate entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(TaxRate entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'TaxRate',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(TaxRate entity) {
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

  Object? keyComponent(TaxRate entity, String field) {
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
          path: TaxRate.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'TaxRate',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<TaxRate, Object?>> get fields {
    return [
      ZorphyDescriptorField<TaxRate, Object?>(
        'category',
        (entity) => entity.category,
        (entity, value) => entity.copyWith(category: value as TaxCategory),
      ),
      ZorphyDescriptorField<TaxRate, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<TaxRate, Object?>(
        'customFields',
        (entity) => entity.customFields,
        (entity, value) => entity.copyWith(customFields: value),
      ),
      ZorphyDescriptorField<TaxRate, Object?>(
        'customerGroup',
        (entity) => entity.customerGroup,
        (entity, value) =>
            entity.copyWith(customerGroup: value as CustomerGroup?),
      ),
      ZorphyDescriptorField<TaxRate, Object?>(
        'enabled',
        (entity) => entity.enabled,
        (entity, value) => entity.copyWith(enabled: value as bool),
      ),
      ZorphyDescriptorField<TaxRate, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<TaxRate, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<TaxRate, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<TaxRate, Object?>(
        'value',
        (entity) => entity.value,
        (entity, value) => entity.copyWith(value: value as double),
      ),
      ZorphyDescriptorField<TaxRate, Object?>(
        'zone',
        (entity) => entity.zone,
        (entity, value) => entity.copyWith(zone: value as Zone),
      ),
    ];
  }

  List<ZorphyIndex<TaxRate>> get indexes {
    return const <ZorphyIndex<TaxRate>>[];
  }

  ZorphyPatch<TaxRate> diff(TaxRate previous, TaxRate next) {
    return TaxRatePatch.diff(previous, next);
  }

  TaxRate applyPatch(TaxRate entity, ZorphyPatch<TaxRate> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(TaxRate entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<TaxRate> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return TaxRate.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<TaxRate>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return TaxRatePatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<TaxRate>>>(
          (value) => BoundaryOk<ZorphyPatch<TaxRate>>(value),
          (error) => BoundaryErr<ZorphyPatch<TaxRate>>(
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

  Object principalKeyOf(TaxRate entity) {
    return entity.id;
  }

  ZorphyDescriptorField<TaxRate, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(ZorphyPatch<TaxRate> a, ZorphyPatch<TaxRate> b) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<TaxRate> composePatches(
    ZorphyPatch<TaxRate> base,
    ZorphyPatch<TaxRate> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<TaxRate, Object?>? _descriptorByPointer(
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
