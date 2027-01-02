// dart format width=80
part of 'customer_sort_parameter.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class CustomerSortParameter
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const CustomerSortParameter.fromTrusted({
    this.createdAt,
    this.emailAddress,
    this.firstName,
    this.id,
    this.lastName,
    this.phoneNumber,
    this.title,
    this.updatedAt,
  });

  final SortOrder? createdAt;

  final SortOrder? emailAddress;

  final SortOrder? firstName;

  final SortOrder? id;

  final SortOrder? lastName;

  final SortOrder? phoneNumber;

  final SortOrder? title;

  final SortOrder? updatedAt;

  static const CustomerSortParameterLenses lenses =
      CustomerSortParameterLenses();

  static const ZorphyValueDescriptor<CustomerSortParameter> descriptor =
      _CustomerSortParameterDescriptor._();

  static const String createdAtPointer = '/createdAt';

  static const String emailAddressPointer = '/emailAddress';

  static const String firstNamePointer = '/firstName';

  static const String idPointer = '/id';

  static const String lastNamePointer = '/lastName';

  static const String phoneNumberPointer = '/phoneNumber';

  static const String titlePointer = '/title';

  static const String updatedAtPointer = '/updatedAt';

  CustomerSortParameterCopyWith get copyWith =>
      _CustomerSortParameterCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CustomerSortParameter &&
        this.createdAt == other.createdAt &&
        this.emailAddress == other.emailAddress &&
        this.firstName == other.firstName &&
        this.id == other.id &&
        this.lastName == other.lastName &&
        this.phoneNumber == other.phoneNumber &&
        this.title == other.title &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([
    createdAt,
    emailAddress,
    firstName,
    id,
    lastName,
    phoneNumber,
    title,
    updatedAt,
  ]);

  @override
  String toString() =>
      'CustomerSortParameter(createdAt: ${createdAt}, emailAddress: ${emailAddress}, firstName: ${firstName}, id: ${id}, lastName: ${lastName}, phoneNumber: ${phoneNumber}, title: ${title}, updatedAt: ${updatedAt})';

  static ZorphyBoundaryResult<CustomerSortParameter> fromWire(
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
      return BoundaryErr<CustomerSortParameter>(
        targetType: 'CustomerSortParameter',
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
          'emailAddress',
          'firstName',
          'id',
          'lastName',
          'phoneNumber',
          'title',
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
    SortOrder? _createdAt;
    if (raw_createdAt != null) {
      _createdAt = _boundaryEnumFromWire<SortOrder>(
        SortOrder.values,
        raw_createdAt,
        (v) => SortOrder.fromWire(v),
        createdAtPointer,
        violations,
        mode: mode,
      );
    }
    final Object? raw_emailAddress = rawMap['emailAddress'];
    SortOrder? _emailAddress;
    if (raw_emailAddress != null) {
      _emailAddress = _boundaryEnumFromWire<SortOrder>(
        SortOrder.values,
        raw_emailAddress,
        (v) => SortOrder.fromWire(v),
        emailAddressPointer,
        violations,
        mode: mode,
      );
    }
    final Object? raw_firstName = rawMap['firstName'];
    SortOrder? _firstName;
    if (raw_firstName != null) {
      _firstName = _boundaryEnumFromWire<SortOrder>(
        SortOrder.values,
        raw_firstName,
        (v) => SortOrder.fromWire(v),
        firstNamePointer,
        violations,
        mode: mode,
      );
    }
    final Object? raw_id = rawMap['id'];
    SortOrder? _id;
    if (raw_id != null) {
      _id = _boundaryEnumFromWire<SortOrder>(
        SortOrder.values,
        raw_id,
        (v) => SortOrder.fromWire(v),
        idPointer,
        violations,
        mode: mode,
      );
    }
    final Object? raw_lastName = rawMap['lastName'];
    SortOrder? _lastName;
    if (raw_lastName != null) {
      _lastName = _boundaryEnumFromWire<SortOrder>(
        SortOrder.values,
        raw_lastName,
        (v) => SortOrder.fromWire(v),
        lastNamePointer,
        violations,
        mode: mode,
      );
    }
    final Object? raw_phoneNumber = rawMap['phoneNumber'];
    SortOrder? _phoneNumber;
    if (raw_phoneNumber != null) {
      _phoneNumber = _boundaryEnumFromWire<SortOrder>(
        SortOrder.values,
        raw_phoneNumber,
        (v) => SortOrder.fromWire(v),
        phoneNumberPointer,
        violations,
        mode: mode,
      );
    }
    final Object? raw_title = rawMap['title'];
    SortOrder? _title;
    if (raw_title != null) {
      _title = _boundaryEnumFromWire<SortOrder>(
        SortOrder.values,
        raw_title,
        (v) => SortOrder.fromWire(v),
        titlePointer,
        violations,
        mode: mode,
      );
    }
    final Object? raw_updatedAt = rawMap['updatedAt'];
    SortOrder? _updatedAt;
    if (raw_updatedAt != null) {
      _updatedAt = _boundaryEnumFromWire<SortOrder>(
        SortOrder.values,
        raw_updatedAt,
        (v) => SortOrder.fromWire(v),
        updatedAtPointer,
        violations,
        mode: mode,
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CustomerSortParameter>(
        targetType: 'CustomerSortParameter',
        violations: violations,
      );
    }
    return BoundaryOk<CustomerSortParameter>(
      CustomerSortParameter.fromTrusted(
        createdAt: _createdAt,
        emailAddress: _emailAddress,
        firstName: _firstName,
        id: _id,
        lastName: _lastName,
        phoneNumber: _phoneNumber,
        title: _title,
        updatedAt: _updatedAt,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CustomerSortParameter',
      );
    }
    final map = <String, Object?>{};
    final _createdAt = this.createdAt;
    if (_createdAt != null) {
      map['createdAt'] = _createdAt.toWire();
    }
    final _emailAddress = this.emailAddress;
    if (_emailAddress != null) {
      map['emailAddress'] = _emailAddress.toWire();
    }
    final _firstName = this.firstName;
    if (_firstName != null) {
      map['firstName'] = _firstName.toWire();
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id.toWire();
    }
    final _lastName = this.lastName;
    if (_lastName != null) {
      map['lastName'] = _lastName.toWire();
    }
    final _phoneNumber = this.phoneNumber;
    if (_phoneNumber != null) {
      map['phoneNumber'] = _phoneNumber.toWire();
    }
    final _title = this.title;
    if (_title != null) {
      map['title'] = _title.toWire();
    }
    final _updatedAt = this.updatedAt;
    if (_updatedAt != null) {
      map['updatedAt'] = _updatedAt.toWire();
    }
    return map;
  }

  static ZorphyBoundaryResult<CustomerSortParameter> fromJson(
    Map<String, dynamic> json,
  ) {
    return CustomerSortParameter.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CustomerSortParameter].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CustomerSortParameter, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      createdAtPointer => ZorphyLens<CustomerSortParameter, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as SortOrder?),
      ),
      emailAddressPointer => ZorphyLens<CustomerSortParameter, Object?>(
        path: emailAddressPointer,
        get: (root) => root.emailAddress,
        set: (root, value) => root.copyWith(emailAddress: value as SortOrder?),
      ),
      firstNamePointer => ZorphyLens<CustomerSortParameter, Object?>(
        path: firstNamePointer,
        get: (root) => root.firstName,
        set: (root, value) => root.copyWith(firstName: value as SortOrder?),
      ),
      idPointer => ZorphyLens<CustomerSortParameter, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as SortOrder?),
      ),
      lastNamePointer => ZorphyLens<CustomerSortParameter, Object?>(
        path: lastNamePointer,
        get: (root) => root.lastName,
        set: (root, value) => root.copyWith(lastName: value as SortOrder?),
      ),
      phoneNumberPointer => ZorphyLens<CustomerSortParameter, Object?>(
        path: phoneNumberPointer,
        get: (root) => root.phoneNumber,
        set: (root, value) => root.copyWith(phoneNumber: value as SortOrder?),
      ),
      titlePointer => ZorphyLens<CustomerSortParameter, Object?>(
        path: titlePointer,
        get: (root) => root.title,
        set: (root, value) => root.copyWith(title: value as SortOrder?),
      ),
      updatedAtPointer => ZorphyLens<CustomerSortParameter, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as SortOrder?),
      ),
      _ => null,
    };
  }
}

abstract interface class CustomerSortParameterCopyWith {
  CustomerSortParameter call({
    Object? createdAt = _sentinel,
    Object? emailAddress = _sentinel,
    Object? firstName = _sentinel,
    Object? id = _sentinel,
    Object? lastName = _sentinel,
    Object? phoneNumber = _sentinel,
    Object? title = _sentinel,
    Object? updatedAt = _sentinel,
  });
}

final class _CustomerSortParameterCopyWith
    implements CustomerSortParameterCopyWith {
  const _CustomerSortParameterCopyWith(this._value);

  final CustomerSortParameter _value;

  @override
  CustomerSortParameter call({
    Object? createdAt = _sentinel,
    Object? emailAddress = _sentinel,
    Object? firstName = _sentinel,
    Object? id = _sentinel,
    Object? lastName = _sentinel,
    Object? phoneNumber = _sentinel,
    Object? title = _sentinel,
    Object? updatedAt = _sentinel,
  }) {
    _value;
    return CustomerSortParameter.fromTrusted(
      createdAt: _zorphyCopyWithIdentical(createdAt, _sentinel)
          ? _value.createdAt
          : createdAt as SortOrder?,
      emailAddress: _zorphyCopyWithIdentical(emailAddress, _sentinel)
          ? _value.emailAddress
          : emailAddress as SortOrder?,
      firstName: _zorphyCopyWithIdentical(firstName, _sentinel)
          ? _value.firstName
          : firstName as SortOrder?,
      id: _zorphyCopyWithIdentical(id, _sentinel)
          ? _value.id
          : id as SortOrder?,
      lastName: _zorphyCopyWithIdentical(lastName, _sentinel)
          ? _value.lastName
          : lastName as SortOrder?,
      phoneNumber: _zorphyCopyWithIdentical(phoneNumber, _sentinel)
          ? _value.phoneNumber
          : phoneNumber as SortOrder?,
      title: _zorphyCopyWithIdentical(title, _sentinel)
          ? _value.title
          : title as SortOrder?,
      updatedAt: _zorphyCopyWithIdentical(updatedAt, _sentinel)
          ? _value.updatedAt
          : updatedAt as SortOrder?,
    );
  }
}

class CustomerSortParameterMockData {
  CustomerSortParameterMockData._();

  static CustomerSortParameter single({int seed = 0, int depth = 0}) {
    return CustomerSortParameter.fromTrusted(
      createdAt: SortOrder.values[seed % SortOrder.values.length],
      emailAddress: SortOrder.values[seed % SortOrder.values.length],
      firstName: SortOrder.values[seed % SortOrder.values.length],
      id: SortOrder.values[seed % SortOrder.values.length],
      lastName: SortOrder.values[seed % SortOrder.values.length],
      phoneNumber: SortOrder.values[seed % SortOrder.values.length],
      title: SortOrder.values[seed % SortOrder.values.length],
      updatedAt: SortOrder.values[seed % SortOrder.values.length],
    );
  }

  static CustomerSortParameter? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CustomerSortParameter> list({int count = 10}) {
    return List<CustomerSortParameter>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class CustomerSortParameterWireFixtures {
  CustomerSortParameterWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CustomerSortParameterMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final maps = <Map<String, Object?>>[];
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

/// Typed lenses over [CustomerSortParameter] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CustomerSortParameter.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CustomerSortParameterLenses {
  const CustomerSortParameterLenses();

  ZorphyLens<CustomerSortParameter, SortOrder?> get createdAt =>
      const ZorphyLens<CustomerSortParameter, SortOrder?>(
        path: CustomerSortParameter.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static SortOrder? _getCreatedAt(CustomerSortParameter root) => root.createdAt;

  static CustomerSortParameter _setCreatedAt(
    CustomerSortParameter root,
    SortOrder? value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<CustomerSortParameter, SortOrder?> get emailAddress =>
      const ZorphyLens<CustomerSortParameter, SortOrder?>(
        path: CustomerSortParameter.emailAddressPointer,
        get: _getEmailAddress,
        set: _setEmailAddress,
      );

  static SortOrder? _getEmailAddress(CustomerSortParameter root) =>
      root.emailAddress;

  static CustomerSortParameter _setEmailAddress(
    CustomerSortParameter root,
    SortOrder? value,
  ) => root.copyWith(emailAddress: value);

  ZorphyLens<CustomerSortParameter, SortOrder?> get firstName =>
      const ZorphyLens<CustomerSortParameter, SortOrder?>(
        path: CustomerSortParameter.firstNamePointer,
        get: _getFirstName,
        set: _setFirstName,
      );

  static SortOrder? _getFirstName(CustomerSortParameter root) => root.firstName;

  static CustomerSortParameter _setFirstName(
    CustomerSortParameter root,
    SortOrder? value,
  ) => root.copyWith(firstName: value);

  ZorphyLens<CustomerSortParameter, SortOrder?> get id =>
      const ZorphyLens<CustomerSortParameter, SortOrder?>(
        path: CustomerSortParameter.idPointer,
        get: _getId,
        set: _setId,
      );

  static SortOrder? _getId(CustomerSortParameter root) => root.id;

  static CustomerSortParameter _setId(
    CustomerSortParameter root,
    SortOrder? value,
  ) => root.copyWith(id: value);

  ZorphyLens<CustomerSortParameter, SortOrder?> get lastName =>
      const ZorphyLens<CustomerSortParameter, SortOrder?>(
        path: CustomerSortParameter.lastNamePointer,
        get: _getLastName,
        set: _setLastName,
      );

  static SortOrder? _getLastName(CustomerSortParameter root) => root.lastName;

  static CustomerSortParameter _setLastName(
    CustomerSortParameter root,
    SortOrder? value,
  ) => root.copyWith(lastName: value);

  ZorphyLens<CustomerSortParameter, SortOrder?> get phoneNumber =>
      const ZorphyLens<CustomerSortParameter, SortOrder?>(
        path: CustomerSortParameter.phoneNumberPointer,
        get: _getPhoneNumber,
        set: _setPhoneNumber,
      );

  static SortOrder? _getPhoneNumber(CustomerSortParameter root) =>
      root.phoneNumber;

  static CustomerSortParameter _setPhoneNumber(
    CustomerSortParameter root,
    SortOrder? value,
  ) => root.copyWith(phoneNumber: value);

  ZorphyLens<CustomerSortParameter, SortOrder?> get title =>
      const ZorphyLens<CustomerSortParameter, SortOrder?>(
        path: CustomerSortParameter.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static SortOrder? _getTitle(CustomerSortParameter root) => root.title;

  static CustomerSortParameter _setTitle(
    CustomerSortParameter root,
    SortOrder? value,
  ) => root.copyWith(title: value);

  ZorphyLens<CustomerSortParameter, SortOrder?> get updatedAt =>
      const ZorphyLens<CustomerSortParameter, SortOrder?>(
        path: CustomerSortParameter.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static SortOrder? _getUpdatedAt(CustomerSortParameter root) => root.updatedAt;

  static CustomerSortParameter _setUpdatedAt(
    CustomerSortParameter root,
    SortOrder? value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [CustomerSortParameter] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CustomerSortParameterFields.all`.
abstract final class CustomerSortParameterFields {
  static const ZorphyField<CustomerSortParameter, SortOrder?> createdAt =
      ZorphyField<CustomerSortParameter, SortOrder?>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: CustomerSortParameter.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<CustomerSortParameter, SortOrder?> emailAddress =
      ZorphyField<CustomerSortParameter, SortOrder?>(
        name: 'emailAddress',
        jsonKey: 'emailAddress',
        pointer: CustomerSortParameter.emailAddressPointer,
        get: _getEmailAddress,
        set: _setEmailAddress,
      );

  static const ZorphyField<CustomerSortParameter, SortOrder?> firstName =
      ZorphyField<CustomerSortParameter, SortOrder?>(
        name: 'firstName',
        jsonKey: 'firstName',
        pointer: CustomerSortParameter.firstNamePointer,
        get: _getFirstName,
        set: _setFirstName,
      );

  static const ZorphyField<CustomerSortParameter, SortOrder?> id =
      ZorphyField<CustomerSortParameter, SortOrder?>(
        name: 'id',
        jsonKey: 'id',
        pointer: CustomerSortParameter.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<CustomerSortParameter, SortOrder?> lastName =
      ZorphyField<CustomerSortParameter, SortOrder?>(
        name: 'lastName',
        jsonKey: 'lastName',
        pointer: CustomerSortParameter.lastNamePointer,
        get: _getLastName,
        set: _setLastName,
      );

  static const ZorphyField<CustomerSortParameter, SortOrder?> phoneNumber =
      ZorphyField<CustomerSortParameter, SortOrder?>(
        name: 'phoneNumber',
        jsonKey: 'phoneNumber',
        pointer: CustomerSortParameter.phoneNumberPointer,
        get: _getPhoneNumber,
        set: _setPhoneNumber,
      );

  static const ZorphyField<CustomerSortParameter, SortOrder?> title =
      ZorphyField<CustomerSortParameter, SortOrder?>(
        name: 'title',
        jsonKey: 'title',
        pointer: CustomerSortParameter.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static const ZorphyField<CustomerSortParameter, SortOrder?> updatedAt =
      ZorphyField<CustomerSortParameter, SortOrder?>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: CustomerSortParameter.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<CustomerSortParameter, Object?>> all =
      List.unmodifiable([
        createdAt.asObject,
        emailAddress.asObject,
        firstName.asObject,
        id.asObject,
        lastName.asObject,
        phoneNumber.asObject,
        title.asObject,
        updatedAt.asObject,
      ]);

  static SortOrder? _getCreatedAt(CustomerSortParameter root) => root.createdAt;

  static CustomerSortParameter _setCreatedAt(
    CustomerSortParameter root,
    SortOrder? value,
  ) => root.copyWith(createdAt: value);

  static SortOrder? _getEmailAddress(CustomerSortParameter root) =>
      root.emailAddress;

  static CustomerSortParameter _setEmailAddress(
    CustomerSortParameter root,
    SortOrder? value,
  ) => root.copyWith(emailAddress: value);

  static SortOrder? _getFirstName(CustomerSortParameter root) => root.firstName;

  static CustomerSortParameter _setFirstName(
    CustomerSortParameter root,
    SortOrder? value,
  ) => root.copyWith(firstName: value);

  static SortOrder? _getId(CustomerSortParameter root) => root.id;

  static CustomerSortParameter _setId(
    CustomerSortParameter root,
    SortOrder? value,
  ) => root.copyWith(id: value);

  static SortOrder? _getLastName(CustomerSortParameter root) => root.lastName;

  static CustomerSortParameter _setLastName(
    CustomerSortParameter root,
    SortOrder? value,
  ) => root.copyWith(lastName: value);

  static SortOrder? _getPhoneNumber(CustomerSortParameter root) =>
      root.phoneNumber;

  static CustomerSortParameter _setPhoneNumber(
    CustomerSortParameter root,
    SortOrder? value,
  ) => root.copyWith(phoneNumber: value);

  static SortOrder? _getTitle(CustomerSortParameter root) => root.title;

  static CustomerSortParameter _setTitle(
    CustomerSortParameter root,
    SortOrder? value,
  ) => root.copyWith(title: value);

  static SortOrder? _getUpdatedAt(CustomerSortParameter root) => root.updatedAt;

  static CustomerSortParameter _setUpdatedAt(
    CustomerSortParameter root,
    SortOrder? value,
  ) => root.copyWith(updatedAt: value);
}

/// The reflection-free value descriptor for [CustomerSortParameter] (arrrrny/zorphy#1167).
final class _CustomerSortParameterDescriptor
    implements ZorphyValueDescriptor<CustomerSortParameter> {
  const _CustomerSortParameterDescriptor._();

  static final List<ZorphyDescriptorField<CustomerSortParameter, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<CustomerSortParameter, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as SortOrder?),
    )),
    (ZorphyDescriptorField<CustomerSortParameter, Object?>(
      'emailAddress',
      (entity) => entity.emailAddress,
      (entity, value) => entity.copyWith(emailAddress: value as SortOrder?),
    )),
    (ZorphyDescriptorField<CustomerSortParameter, Object?>(
      'firstName',
      (entity) => entity.firstName,
      (entity, value) => entity.copyWith(firstName: value as SortOrder?),
    )),
    (ZorphyDescriptorField<CustomerSortParameter, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as SortOrder?),
    )),
    (ZorphyDescriptorField<CustomerSortParameter, Object?>(
      'lastName',
      (entity) => entity.lastName,
      (entity, value) => entity.copyWith(lastName: value as SortOrder?),
    )),
    (ZorphyDescriptorField<CustomerSortParameter, Object?>(
      'phoneNumber',
      (entity) => entity.phoneNumber,
      (entity, value) => entity.copyWith(phoneNumber: value as SortOrder?),
    )),
    (ZorphyDescriptorField<CustomerSortParameter, Object?>(
      'title',
      (entity) => entity.title,
      (entity, value) => entity.copyWith(title: value as SortOrder?),
    )),
    (ZorphyDescriptorField<CustomerSortParameter, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as SortOrder?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    CustomerSortParameter.createdAtPointer,
    CustomerSortParameter.emailAddressPointer,
    CustomerSortParameter.firstNamePointer,
    CustomerSortParameter.idPointer,
    CustomerSortParameter.lastNamePointer,
    CustomerSortParameter.phoneNumberPointer,
    CustomerSortParameter.titlePointer,
    CustomerSortParameter.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    CustomerSortParameter.createdAtPointer,
    CustomerSortParameter.emailAddressPointer,
    CustomerSortParameter.firstNamePointer,
    CustomerSortParameter.idPointer,
    CustomerSortParameter.lastNamePointer,
    CustomerSortParameter.phoneNumberPointer,
    CustomerSortParameter.titlePointer,
    CustomerSortParameter.updatedAtPointer,
  ];

  String get typeName {
    return 'CustomerSortParameter';
  }

  List<ZorphyDescriptorField<CustomerSortParameter, Object?>> get fields {
    return [
      ZorphyDescriptorField<CustomerSortParameter, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as SortOrder?),
      ),
      ZorphyDescriptorField<CustomerSortParameter, Object?>(
        'emailAddress',
        (entity) => entity.emailAddress,
        (entity, value) => entity.copyWith(emailAddress: value as SortOrder?),
      ),
      ZorphyDescriptorField<CustomerSortParameter, Object?>(
        'firstName',
        (entity) => entity.firstName,
        (entity, value) => entity.copyWith(firstName: value as SortOrder?),
      ),
      ZorphyDescriptorField<CustomerSortParameter, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as SortOrder?),
      ),
      ZorphyDescriptorField<CustomerSortParameter, Object?>(
        'lastName',
        (entity) => entity.lastName,
        (entity, value) => entity.copyWith(lastName: value as SortOrder?),
      ),
      ZorphyDescriptorField<CustomerSortParameter, Object?>(
        'phoneNumber',
        (entity) => entity.phoneNumber,
        (entity, value) => entity.copyWith(phoneNumber: value as SortOrder?),
      ),
      ZorphyDescriptorField<CustomerSortParameter, Object?>(
        'title',
        (entity) => entity.title,
        (entity, value) => entity.copyWith(title: value as SortOrder?),
      ),
      ZorphyDescriptorField<CustomerSortParameter, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as SortOrder?),
      ),
    ];
  }

  Map<String, Object?> toWire(CustomerSortParameter entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CustomerSortParameter> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CustomerSortParameter.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<CustomerSortParameter, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<CustomerSortParameter, Object?>?
  _descriptorByPointer(String pointer) {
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
