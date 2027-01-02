// dart format width=80
part of 'customer_group.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class CustomerGroup
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  const CustomerGroup.fromTrusted({
    required this.createdAt,
    this.customFields,
    required this.customers,
    required this.id,
    required this.name,
    required this.updatedAt,
  });

  final DateTime createdAt;

  final Object? customFields;

  final CustomerList customers;

  final String id;

  final String name;

  final DateTime updatedAt;

  static const CustomerGroupLenses lenses = CustomerGroupLenses();

  static const ZorphySingleKeyDescriptor<CustomerGroup> descriptor =
      _CustomerGroupDescriptor._();

  static const String createdAtPointer = '/createdAt';

  static const String customFieldsPointer = '/customFields';

  static const String customersPointer = '/customers';

  static const String idPointer = '/id';

  static const String namePointer = '/name';

  static const String updatedAtPointer = '/updatedAt';

  CustomerGroupCopyWith get copyWith => _CustomerGroupCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CustomerGroup &&
        this.createdAt == other.createdAt &&
        this.customFields == other.customFields &&
        this.customers == other.customers &&
        this.id == other.id &&
        this.name == other.name &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode =>
      Object.hashAll([createdAt, customFields, customers, id, name, updatedAt]);

  @override
  String toString() =>
      'CustomerGroup(createdAt: ${createdAt}, customFields: ${customFields}, customers: ${customers}, id: ${id}, name: ${name}, updatedAt: ${updatedAt})';

  String get principalKey => id;

  static ZorphyBoundaryResult<CustomerGroup> fromWire(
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
      return BoundaryErr<CustomerGroup>(
        targetType: 'CustomerGroup',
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
          'createdAt',
          'customFields',
          'customers',
          'id',
          'name',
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
    final Object? raw_customers = rawMap['customers'];
    CustomerList? _customers;
    final map_customers = _boundaryObject(
      raw_customers,
      customersPointer,
      violations,
    );
    if (map_customers != null) {
      CustomerList.fromWire(
        map_customers,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _customers = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, customersPointer),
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
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<CustomerGroup>(
        targetType: 'CustomerGroup',
        violations: violations,
      );
    }
    return BoundaryOk<CustomerGroup>(
      CustomerGroup.fromTrusted(
        createdAt: _createdAt!,
        customFields: _customFields,
        customers: _customers!,
        id: _id!,
        name: _name!,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CustomerGroup',
      );
    }
    final map = <String, Object?>{};
    map['createdAt'] = this.createdAt.toIso8601String();
    final _customFields = this.customFields;
    if (_customFields != null) {
      map['customFields'] = _customFields;
    }
    map['customers'] = this.customers.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    map['id'] = this.id;
    map['name'] = this.name;
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<CustomerGroup> fromJson(
    Map<String, dynamic> json,
  ) {
    return CustomerGroup.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CustomerGroup].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CustomerGroup, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      createdAtPointer => ZorphyLens<CustomerGroup, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      customFieldsPointer => ZorphyLens<CustomerGroup, Object?>(
        path: customFieldsPointer,
        get: (root) => root.customFields,
        set: (root, value) => root.copyWith(customFields: value),
      ),
      customersPointer => ZorphyLens<CustomerGroup, Object?>(
        path: customersPointer,
        get: (root) => root.customers,
        set: (root, value) => root.copyWith(customers: value as CustomerList),
      ),
      idPointer => ZorphyLens<CustomerGroup, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      namePointer => ZorphyLens<CustomerGroup, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      updatedAtPointer => ZorphyLens<CustomerGroup, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class CustomerGroupCopyWith {
  CustomerGroup call({
    DateTime? createdAt,
    Object? customFields = _sentinel,
    CustomerList? customers,
    String? id,
    String? name,
    DateTime? updatedAt,
  });
}

final class _CustomerGroupCopyWith implements CustomerGroupCopyWith {
  const _CustomerGroupCopyWith(this._value);

  final CustomerGroup _value;

  @override
  CustomerGroup call({
    Object? createdAt,
    Object? customFields = _sentinel,
    Object? customers,
    Object? id,
    Object? name,
    Object? updatedAt,
  }) {
    _value;
    return CustomerGroup.fromTrusted(
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      customFields: _zorphyCopyWithIdentical(customFields, _sentinel)
          ? _value.customFields
          : customFields,
      customers: customers == null
          ? _value.customers
          : customers as CustomerList,
      id: id == null ? _value.id : id as String,
      name: name == null ? _value.name : name as String,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

final class CustomerGroupPatch implements ZorphyPatch<CustomerGroup> {
  CustomerGroupPatch({
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<Object?> customFields = const PatchValue.unchanged(),
    PatchValue<CustomerList> customers = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<String> name = const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
  }) : createdAt = createdAt,
       customFields = customFields,
       customers = customers,
       id = id,
       name = name,
       updatedAt = updatedAt;

  final PatchValue<DateTime> createdAt;

  final PatchValue<Object?> customFields;

  final PatchValue<CustomerList> customers;

  final PatchValue<String> id;

  final PatchValue<String> name;

  final PatchValue<DateTime> updatedAt;

  CustomerGroupPatch withCreatedAt(DateTime value) {
    return CustomerGroupPatch(
      createdAt: PatchValue.set(value),
      customFields: this.customFields,
      customers: this.customers,
      id: this.id,
      name: this.name,
      updatedAt: this.updatedAt,
    );
  }

  CustomerGroupPatch withCustomFields(Object? value) {
    return CustomerGroupPatch(
      createdAt: this.createdAt,
      customFields: PatchValue.set(value),
      customers: this.customers,
      id: this.id,
      name: this.name,
      updatedAt: this.updatedAt,
    );
  }

  CustomerGroupPatch withCustomers(CustomerList value) {
    return CustomerGroupPatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      customers: PatchValue.set(value),
      id: this.id,
      name: this.name,
      updatedAt: this.updatedAt,
    );
  }

  CustomerGroupPatch withId(String value) {
    return CustomerGroupPatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      customers: this.customers,
      id: PatchValue.set(value),
      name: this.name,
      updatedAt: this.updatedAt,
    );
  }

  CustomerGroupPatch withName(String value) {
    return CustomerGroupPatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      customers: this.customers,
      id: this.id,
      name: PatchValue.set(value),
      updatedAt: this.updatedAt,
    );
  }

  CustomerGroupPatch withUpdatedAt(DateTime value) {
    return CustomerGroupPatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      customers: this.customers,
      id: this.id,
      name: this.name,
      updatedAt: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return createdAt.isUnchanged &&
        customFields.isUnchanged &&
        customers.isUnchanged &&
        id.isUnchanged &&
        name.isUnchanged &&
        updatedAt.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.createdAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CustomerGroup.createdAtPointer
            : '${CustomerGroup.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.customFields.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CustomerGroup.customFieldsPointer
            : '${CustomerGroup.customFieldsPointer}$pointer',
      );
    }
    for (final pointer in this.customers.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CustomerGroup.customersPointer
            : '${CustomerGroup.customersPointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CustomerGroup.idPointer
            : '${CustomerGroup.idPointer}$pointer',
      );
    }
    for (final pointer in this.name.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CustomerGroup.namePointer
            : '${CustomerGroup.namePointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CustomerGroup.updatedAtPointer
            : '${CustomerGroup.updatedAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  CustomerGroup apply(covariant CustomerGroup target) {
    if (isEmpty) return target;
    return target.copyWith(
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
      customFields: this.customFields.isUnchanged
          ? target.customFields
          : this.customFields.valueOrNull,
      customers: this.customers.isUnchanged
          ? target.customers
          : this.customers.valueOrNull,
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      name: this.name.isUnchanged ? target.name : this.name.valueOrNull,
      updatedAt: this.updatedAt.isUnchanged
          ? target.updatedAt
          : this.updatedAt.valueOrNull,
    );
  }

  @override
  CustomerGroupPatch compose(ZorphyPatch<CustomerGroup> next) {
    if (next.isEmpty) return this;
    if (next is! CustomerGroupPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'CustomerGroupPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return CustomerGroupPatch(
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      customFields: next.customFields.isUnchanged
          ? this.customFields
          : next.customFields,
      customers: next.customers.isUnchanged ? this.customers : next.customers,
      id: next.id.isUnchanged ? this.id : next.id,
      name: next.name.isUnchanged ? this.name : next.name,
      updatedAt: next.updatedAt.isUnchanged ? this.updatedAt : next.updatedAt,
    );
  }

  @override
  CustomerGroupPatch invert(CustomerGroup before) {
    return CustomerGroupPatch(
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
      customFields: this.customFields.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.customFields),
      customers: this.customers.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.customers),
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      name: this.name.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.name),
      updatedAt: this.updatedAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.updatedAt),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.createdAt.isSet)
      wire['createdAt'] = this.createdAt.valueOrNull?.toIso8601String();
    if (this.customFields.isSet)
      wire['customFields'] = this.customFields.valueOrNull;
    if (this.customers.isSet)
      wire['customers'] = this.customers.valueOrNull?.toWire();
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.name.isSet) wire['name'] = this.name.valueOrNull;
    if (this.updatedAt.isSet)
      wire['updatedAt'] = this.updatedAt.valueOrNull?.toIso8601String();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'CustomerGroup',
      'patchKind': 'CustomerGroup',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static CustomerGroupPatch diff(CustomerGroup previous, CustomerGroup next) {
    if (identical(previous, next)) return CustomerGroupPatch();
    final patch_createdAt = previous.createdAt != next.createdAt
        ? PatchValue<DateTime>.set(next.createdAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_customFields = previous.customFields != next.customFields
        ? PatchValue<Object?>.set(next.customFields)
        : const PatchValue<Object?>.unchanged();
    final patch_customers = previous.customers != next.customers
        ? PatchValue<CustomerList>.set(next.customers)
        : const PatchValue<CustomerList>.unchanged();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_name = previous.name != next.name
        ? PatchValue<String>.set(next.name)
        : const PatchValue<String>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    return CustomerGroupPatch(
      createdAt: patch_createdAt,
      customFields: patch_customFields,
      customers: patch_customers,
      id: patch_id,
      name: patch_name,
      updatedAt: patch_updatedAt,
    );
  }

  static ZorphyBoundaryResult<CustomerGroupPatch> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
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
    PatchValue<CustomerList>? customersValue;
    if (ops != null && ops.containsKey('customers')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['customers'],
        '$prefix/customers',
        violations,
      );
      customersValue = (() {
        final customersDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/customers',
            violations,
          );
          return map == null
              ? null
              : CustomerList.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<CustomerList?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(
                      error.violations,
                      '$prefix/customers',
                    ),
                  );
                  return null;
                });
        })();
        return customersDecoded == null
            ? null
            : PatchValue<CustomerList>.set(customersDecoded);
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
    if (violations.isNotEmpty) {
      return BoundaryErr<CustomerGroupPatch>(
        targetType: 'CustomerGroupPatch',
        violations: violations,
      );
    }
    return BoundaryOk<CustomerGroupPatch>(
      CustomerGroupPatch(
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        customFields:
            customFieldsValue ?? const PatchValue<Object?>.unchanged(),
        customers: customersValue ?? const PatchValue<CustomerList>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        name: nameValue ?? const PatchValue<String>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
      ),
    );
  }
}

class CustomerGroupMockData {
  CustomerGroupMockData._();

  static CustomerGroup single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'CustomerGroupMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return CustomerGroup.fromTrusted(
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      customers: CustomerListMockData.single(seed: seed, depth: depth + 1),
      id: 'id-${seed}',
      name: 'name-${seed}',
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static CustomerGroup? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CustomerGroup> list({int count = 10}) {
    return List<CustomerGroup>.generate(count, (index) => single(seed: index));
  }

  static CustomerGroupPatch samplePatch() {
    var patch = CustomerGroupPatch();
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withId('id-${0}');
    patch = patch.withName('name-${0}');
    patch = patch.withUpdatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 334)),
    );
    return patch;
  }
}

class CustomerGroupWireFixtures {
  CustomerGroupWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CustomerGroupMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('customers'));
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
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

/// Typed lenses over [CustomerGroup] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CustomerGroup.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CustomerGroupLenses {
  const CustomerGroupLenses();

  ZorphyLens<CustomerGroup, DateTime> get createdAt =>
      const ZorphyLens<CustomerGroup, DateTime>(
        path: CustomerGroup.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(CustomerGroup root) => root.createdAt;

  static CustomerGroup _setCreatedAt(CustomerGroup root, DateTime value) =>
      root.copyWith(createdAt: value);

  ZorphyLens<CustomerGroup, Object?> get customFields =>
      const ZorphyLens<CustomerGroup, Object?>(
        path: CustomerGroup.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static Object? _getCustomFields(CustomerGroup root) => root.customFields;

  static CustomerGroup _setCustomFields(CustomerGroup root, Object? value) =>
      root.copyWith(customFields: value);

  ZorphyLens<CustomerGroup, CustomerList> get customers =>
      const ZorphyLens<CustomerGroup, CustomerList>(
        path: CustomerGroup.customersPointer,
        get: _getCustomers,
        set: _setCustomers,
      );

  static CustomerList _getCustomers(CustomerGroup root) => root.customers;

  static CustomerGroup _setCustomers(CustomerGroup root, CustomerList value) =>
      root.copyWith(customers: value);

  ZorphyLens<CustomerGroup, String> get id =>
      const ZorphyLens<CustomerGroup, String>(
        path: CustomerGroup.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(CustomerGroup root) => root.id;

  static CustomerGroup _setId(CustomerGroup root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<CustomerGroup, String> get name =>
      const ZorphyLens<CustomerGroup, String>(
        path: CustomerGroup.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(CustomerGroup root) => root.name;

  static CustomerGroup _setName(CustomerGroup root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<CustomerGroup, DateTime> get updatedAt =>
      const ZorphyLens<CustomerGroup, DateTime>(
        path: CustomerGroup.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(CustomerGroup root) => root.updatedAt;

  static CustomerGroup _setUpdatedAt(CustomerGroup root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [CustomerGroup] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CustomerGroupFields.all`.
abstract final class CustomerGroupFields {
  static const ZorphyField<CustomerGroup, DateTime> createdAt =
      ZorphyField<CustomerGroup, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: CustomerGroup.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<CustomerGroup, Object?> customFields =
      ZorphyField<CustomerGroup, Object?>(
        name: 'customFields',
        jsonKey: 'customFields',
        pointer: CustomerGroup.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static const ZorphyField<CustomerGroup, CustomerList> customers =
      ZorphyField<CustomerGroup, CustomerList>(
        name: 'customers',
        jsonKey: 'customers',
        pointer: CustomerGroup.customersPointer,
        get: _getCustomers,
        set: _setCustomers,
      );

  static const ZorphyField<CustomerGroup, String> id =
      ZorphyField<CustomerGroup, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: CustomerGroup.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<CustomerGroup, String> name =
      ZorphyField<CustomerGroup, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: CustomerGroup.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<CustomerGroup, DateTime> updatedAt =
      ZorphyField<CustomerGroup, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: CustomerGroup.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<CustomerGroup, Object?>> all =
      List.unmodifiable([
        createdAt.asObject,
        customFields.asObject,
        customers.asObject,
        id.asObject,
        name.asObject,
        updatedAt.asObject,
      ]);

  static DateTime _getCreatedAt(CustomerGroup root) => root.createdAt;

  static CustomerGroup _setCreatedAt(CustomerGroup root, DateTime value) =>
      root.copyWith(createdAt: value);

  static Object? _getCustomFields(CustomerGroup root) => root.customFields;

  static CustomerGroup _setCustomFields(CustomerGroup root, Object? value) =>
      root.copyWith(customFields: value);

  static CustomerList _getCustomers(CustomerGroup root) => root.customers;

  static CustomerGroup _setCustomers(CustomerGroup root, CustomerList value) =>
      root.copyWith(customers: value);

  static String _getId(CustomerGroup root) => root.id;

  static CustomerGroup _setId(CustomerGroup root, String value) =>
      root.copyWith(id: value);

  static String _getName(CustomerGroup root) => root.name;

  static CustomerGroup _setName(CustomerGroup root, String value) =>
      root.copyWith(name: value);

  static DateTime _getUpdatedAt(CustomerGroup root) => root.updatedAt;

  static CustomerGroup _setUpdatedAt(CustomerGroup root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// The reflection-free descriptor for [CustomerGroup] (issue #251).
final class _CustomerGroupDescriptor
    implements
        ZorphySingleKeyDescriptor<CustomerGroup>,
        ZorphyPatchWireDecodable<CustomerGroup>,
        ZorphyKeyMapDigestible<CustomerGroup>,
        ZorphySingleKeyDigestible<CustomerGroup> {
  const _CustomerGroupDescriptor._();

  static final List<ZorphyDescriptorField<CustomerGroup, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<CustomerGroup, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<CustomerGroup, Object?>(
      'customFields',
      (entity) => entity.customFields,
      (entity, value) => entity.copyWith(customFields: value),
    )),
    (ZorphyDescriptorField<CustomerGroup, Object?>(
      'customers',
      (entity) => entity.customers,
      (entity, value) => entity.copyWith(customers: value as CustomerList),
    )),
    (ZorphyDescriptorField<CustomerGroup, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<CustomerGroup, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<CustomerGroup, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    CustomerGroup.createdAtPointer,
    CustomerGroup.customFieldsPointer,
    CustomerGroup.customersPointer,
    CustomerGroup.idPointer,
    CustomerGroup.namePointer,
    CustomerGroup.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    CustomerGroup.createdAtPointer,
    CustomerGroup.customFieldsPointer,
    CustomerGroup.customersPointer,
    CustomerGroup.idPointer,
    CustomerGroup.namePointer,
    CustomerGroup.updatedAtPointer,
  ];

  String get typeName {
    return 'CustomerGroup';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<CustomerGroup, Object?>> get principalKeyFields {
    return [
      ZorphyDescriptorField<CustomerGroup, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<CustomerGroup, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(CustomerGroup entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(CustomerGroup entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'CustomerGroup',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(CustomerGroup entity) {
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

  Object? keyComponent(CustomerGroup entity, String field) {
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
          path: CustomerGroup.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'CustomerGroup',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<CustomerGroup, Object?>> get fields {
    return [
      ZorphyDescriptorField<CustomerGroup, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<CustomerGroup, Object?>(
        'customFields',
        (entity) => entity.customFields,
        (entity, value) => entity.copyWith(customFields: value),
      ),
      ZorphyDescriptorField<CustomerGroup, Object?>(
        'customers',
        (entity) => entity.customers,
        (entity, value) => entity.copyWith(customers: value as CustomerList),
      ),
      ZorphyDescriptorField<CustomerGroup, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<CustomerGroup, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<CustomerGroup, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  List<ZorphyIndex<CustomerGroup>> get indexes {
    return const <ZorphyIndex<CustomerGroup>>[];
  }

  ZorphyPatch<CustomerGroup> diff(CustomerGroup previous, CustomerGroup next) {
    return CustomerGroupPatch.diff(previous, next);
  }

  CustomerGroup applyPatch(
    CustomerGroup entity,
    ZorphyPatch<CustomerGroup> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(CustomerGroup entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CustomerGroup> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CustomerGroup.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<CustomerGroup>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return CustomerGroupPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<CustomerGroup>>>(
          (value) => BoundaryOk<ZorphyPatch<CustomerGroup>>(value),
          (error) => BoundaryErr<ZorphyPatch<CustomerGroup>>(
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

  Object principalKeyOf(CustomerGroup entity) {
    return entity.id;
  }

  ZorphyDescriptorField<CustomerGroup, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(
    ZorphyPatch<CustomerGroup> a,
    ZorphyPatch<CustomerGroup> b,
  ) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<CustomerGroup> composePatches(
    ZorphyPatch<CustomerGroup> base,
    ZorphyPatch<CustomerGroup> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<CustomerGroup, Object?>? _descriptorByPointer(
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
