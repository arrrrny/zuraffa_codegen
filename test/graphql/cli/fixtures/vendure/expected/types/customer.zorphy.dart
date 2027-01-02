// dart format width=80
part of 'customer.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class Customer
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  Customer.fromTrusted({
    List<Address>? addresses,
    required this.createdAt,
    this.customFields,
    required this.emailAddress,
    required this.firstName,
    required this.id,
    required this.lastName,
    required this.orders,
    this.phoneNumber,
    this.title,
    required this.updatedAt,
    this.user,
  }) : addresses = addresses == null
           ? null
           : List<Address>.unmodifiable(addresses);

  final List<Address>? addresses;

  final DateTime createdAt;

  final Object? customFields;

  final String emailAddress;

  final String firstName;

  final String id;

  final String lastName;

  final OrderList orders;

  final String? phoneNumber;

  final String? title;

  final DateTime updatedAt;

  final User? user;

  static const CustomerLenses lenses = CustomerLenses();

  static const ZorphySingleKeyDescriptor<Customer> descriptor =
      _CustomerDescriptor._();

  static const String addressesPointer = '/addresses';

  static const String createdAtPointer = '/createdAt';

  static const String customFieldsPointer = '/customFields';

  static const String emailAddressPointer = '/emailAddress';

  static const String firstNamePointer = '/firstName';

  static const String idPointer = '/id';

  static const String lastNamePointer = '/lastName';

  static const String ordersPointer = '/orders';

  static const String phoneNumberPointer = '/phoneNumber';

  static const String titlePointer = '/title';

  static const String updatedAtPointer = '/updatedAt';

  static const String userPointer = '/user';

  CustomerCopyWith get copyWith => _CustomerCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Customer &&
        ZorphyCollections.equals(this.addresses, other.addresses) &&
        this.createdAt == other.createdAt &&
        this.customFields == other.customFields &&
        this.emailAddress == other.emailAddress &&
        this.firstName == other.firstName &&
        this.id == other.id &&
        this.lastName == other.lastName &&
        this.orders == other.orders &&
        this.phoneNumber == other.phoneNumber &&
        this.title == other.title &&
        this.updatedAt == other.updatedAt &&
        this.user == other.user;
  }

  @override
  int get hashCode => Object.hashAll([
    ZorphyCollections.hash(addresses),
    createdAt,
    customFields,
    emailAddress,
    firstName,
    id,
    lastName,
    orders,
    phoneNumber,
    title,
    updatedAt,
    user,
  ]);

  @override
  String toString() =>
      'Customer(addresses: ${addresses}, createdAt: ${createdAt}, customFields: ${customFields}, emailAddress: ${emailAddress}, firstName: ${firstName}, id: ${id}, lastName: ${lastName}, orders: ${orders}, phoneNumber: ${phoneNumber}, title: ${title}, updatedAt: ${updatedAt}, user: ${user})';

  String get principalKey => id;

  static ZorphyBoundaryResult<Customer> fromWire(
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
      return BoundaryErr<Customer>(
        targetType: 'Customer',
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
          'addresses',
          'createdAt',
          'customFields',
          'emailAddress',
          'firstName',
          'id',
          'lastName',
          'orders',
          'phoneNumber',
          'title',
          'updatedAt',
          'user',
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
    final Object? raw_addresses = rawMap['addresses'];
    List<Address>? _addresses;
    if (raw_addresses != null) {
      final list_addresses = _boundaryList(
        raw_addresses,
        addressesPointer,
        violations,
      );
      if (list_addresses != null) {
        final decoded_addresses = <Address>[];
        for (var i = 0; i < list_addresses.length; i++) {
          final path_addresses = addressesPointer + '[$i]';
          final element_addresses = _boundaryObject(
            list_addresses[i],
            path_addresses,
            violations,
          );
          if (element_addresses != null) {
            Address.fromWire(
              element_addresses,
              mode: mode,
              depth: depth + 1,
              maxDepth: maxDepth,
            ).fold(
              (value) => decoded_addresses.add(value),
              (error) => violations.addAll(
                _boundaryPrefix(error.violations, path_addresses),
              ),
            );
          }
        }
        _addresses = decoded_addresses;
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
    final Object? raw_emailAddress = rawMap['emailAddress'];
    final String? _emailAddress = _boundaryAs<String>(
      raw_emailAddress,
      emailAddressPointer,
      violations,
    );
    final Object? raw_firstName = rawMap['firstName'];
    final String? _firstName = _boundaryAs<String>(
      raw_firstName,
      firstNamePointer,
      violations,
    );
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_lastName = rawMap['lastName'];
    final String? _lastName = _boundaryAs<String>(
      raw_lastName,
      lastNamePointer,
      violations,
    );
    final Object? raw_orders = rawMap['orders'];
    OrderList? _orders;
    final map_orders = _boundaryObject(raw_orders, ordersPointer, violations);
    if (map_orders != null) {
      OrderList.fromWire(
        map_orders,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _orders = value;
        },
        (error) =>
            violations.addAll(_boundaryPrefix(error.violations, ordersPointer)),
      );
    }
    final Object? raw_phoneNumber = rawMap['phoneNumber'];
    String? _phoneNumber;
    if (raw_phoneNumber != null) {
      _phoneNumber = _boundaryAs<String>(
        raw_phoneNumber,
        phoneNumberPointer,
        violations,
      );
    }
    final Object? raw_title = rawMap['title'];
    String? _title;
    if (raw_title != null) {
      _title = _boundaryAs<String>(raw_title, titlePointer, violations);
    }
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    final Object? raw_user = rawMap['user'];
    User? _user;
    if (raw_user != null) {
      final map_user = _boundaryObject(raw_user, userPointer, violations);
      if (map_user != null) {
        User.fromWire(
          map_user,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _user = value;
          },
          (error) =>
              violations.addAll(_boundaryPrefix(error.violations, userPointer)),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<Customer>(
        targetType: 'Customer',
        violations: violations,
      );
    }
    return BoundaryOk<Customer>(
      Customer.fromTrusted(
        addresses: _addresses,
        createdAt: _createdAt!,
        customFields: _customFields,
        emailAddress: _emailAddress!,
        firstName: _firstName!,
        id: _id!,
        lastName: _lastName!,
        orders: _orders!,
        phoneNumber: _phoneNumber,
        title: _title,
        updatedAt: _updatedAt!,
        user: _user,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding Customer',
      );
    }
    final map = <String, Object?>{};
    final _addresses = this.addresses;
    if (_addresses != null) {
      map['addresses'] = _addresses
          .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
          .toList();
    }
    map['createdAt'] = this.createdAt.toIso8601String();
    final _customFields = this.customFields;
    if (_customFields != null) {
      map['customFields'] = _customFields;
    }
    map['emailAddress'] = this.emailAddress;
    map['firstName'] = this.firstName;
    map['id'] = this.id;
    map['lastName'] = this.lastName;
    map['orders'] = this.orders.toWire(depth: depth + 1, maxDepth: maxDepth);
    final _phoneNumber = this.phoneNumber;
    if (_phoneNumber != null) {
      map['phoneNumber'] = _phoneNumber;
    }
    final _title = this.title;
    if (_title != null) {
      map['title'] = _title;
    }
    map['updatedAt'] = this.updatedAt.toIso8601String();
    final _user = this.user;
    if (_user != null) {
      map['user'] = _user.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    return map;
  }

  static ZorphyBoundaryResult<Customer> fromJson(Map<String, dynamic> json) {
    return Customer.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [Customer].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<Customer, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      addressesPointer => ZorphyLens<Customer, Object?>(
        path: addressesPointer,
        get: (root) => root.addresses,
        set: (root, value) => root.copyWith(addresses: value as List<Address>?),
      ),
      createdAtPointer => ZorphyLens<Customer, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      customFieldsPointer => ZorphyLens<Customer, Object?>(
        path: customFieldsPointer,
        get: (root) => root.customFields,
        set: (root, value) => root.copyWith(customFields: value),
      ),
      emailAddressPointer => ZorphyLens<Customer, Object?>(
        path: emailAddressPointer,
        get: (root) => root.emailAddress,
        set: (root, value) => root.copyWith(emailAddress: value as String),
      ),
      firstNamePointer => ZorphyLens<Customer, Object?>(
        path: firstNamePointer,
        get: (root) => root.firstName,
        set: (root, value) => root.copyWith(firstName: value as String),
      ),
      idPointer => ZorphyLens<Customer, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      lastNamePointer => ZorphyLens<Customer, Object?>(
        path: lastNamePointer,
        get: (root) => root.lastName,
        set: (root, value) => root.copyWith(lastName: value as String),
      ),
      ordersPointer => ZorphyLens<Customer, Object?>(
        path: ordersPointer,
        get: (root) => root.orders,
        set: (root, value) => root.copyWith(orders: value as OrderList),
      ),
      phoneNumberPointer => ZorphyLens<Customer, Object?>(
        path: phoneNumberPointer,
        get: (root) => root.phoneNumber,
        set: (root, value) => root.copyWith(phoneNumber: value as String?),
      ),
      titlePointer => ZorphyLens<Customer, Object?>(
        path: titlePointer,
        get: (root) => root.title,
        set: (root, value) => root.copyWith(title: value as String?),
      ),
      updatedAtPointer => ZorphyLens<Customer, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      userPointer => ZorphyLens<Customer, Object?>(
        path: userPointer,
        get: (root) => root.user,
        set: (root, value) => root.copyWith(user: value as User?),
      ),
      _ => null,
    };
  }
}

abstract interface class CustomerCopyWith {
  Customer call({
    Object? addresses = _sentinel,
    DateTime? createdAt,
    Object? customFields = _sentinel,
    String? emailAddress,
    String? firstName,
    String? id,
    String? lastName,
    OrderList? orders,
    Object? phoneNumber = _sentinel,
    Object? title = _sentinel,
    DateTime? updatedAt,
    Object? user = _sentinel,
  });
}

final class _CustomerCopyWith implements CustomerCopyWith {
  const _CustomerCopyWith(this._value);

  final Customer _value;

  @override
  Customer call({
    Object? addresses = _sentinel,
    Object? createdAt,
    Object? customFields = _sentinel,
    Object? emailAddress,
    Object? firstName,
    Object? id,
    Object? lastName,
    Object? orders,
    Object? phoneNumber = _sentinel,
    Object? title = _sentinel,
    Object? updatedAt,
    Object? user = _sentinel,
  }) {
    _value;
    return Customer.fromTrusted(
      addresses: _zorphyCopyWithIdentical(addresses, _sentinel)
          ? _value.addresses
          : addresses as List<Address>?,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      customFields: _zorphyCopyWithIdentical(customFields, _sentinel)
          ? _value.customFields
          : customFields,
      emailAddress: emailAddress == null
          ? _value.emailAddress
          : emailAddress as String,
      firstName: firstName == null ? _value.firstName : firstName as String,
      id: id == null ? _value.id : id as String,
      lastName: lastName == null ? _value.lastName : lastName as String,
      orders: orders == null ? _value.orders : orders as OrderList,
      phoneNumber: _zorphyCopyWithIdentical(phoneNumber, _sentinel)
          ? _value.phoneNumber
          : phoneNumber as String?,
      title: _zorphyCopyWithIdentical(title, _sentinel)
          ? _value.title
          : title as String?,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
      user: _zorphyCopyWithIdentical(user, _sentinel)
          ? _value.user
          : user as User?,
    );
  }
}

final class CustomerPatch implements ZorphyPatch<Customer> {
  CustomerPatch({
    PatchValue<List<Address>?> addresses = const PatchValue.unchanged(),
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<Object?> customFields = const PatchValue.unchanged(),
    PatchValue<String> emailAddress = const PatchValue.unchanged(),
    PatchValue<String> firstName = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<String> lastName = const PatchValue.unchanged(),
    PatchValue<OrderList> orders = const PatchValue.unchanged(),
    PatchValue<String?> phoneNumber = const PatchValue.unchanged(),
    PatchValue<String?> title = const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
    PatchValue<User?> user = const PatchValue.unchanged(),
  }) : addresses = addresses,
       createdAt = createdAt,
       customFields = customFields,
       emailAddress = emailAddress,
       firstName = firstName,
       id = id,
       lastName = lastName,
       orders = orders,
       phoneNumber = phoneNumber,
       title = title,
       updatedAt = updatedAt,
       user = user;

  final PatchValue<List<Address>?> addresses;

  final PatchValue<DateTime> createdAt;

  final PatchValue<Object?> customFields;

  final PatchValue<String> emailAddress;

  final PatchValue<String> firstName;

  final PatchValue<String> id;

  final PatchValue<String> lastName;

  final PatchValue<OrderList> orders;

  final PatchValue<String?> phoneNumber;

  final PatchValue<String?> title;

  final PatchValue<DateTime> updatedAt;

  final PatchValue<User?> user;

  CustomerPatch withAddresses(List<Address>? value) {
    return CustomerPatch(
      addresses: PatchValue.set(value),
      createdAt: this.createdAt,
      customFields: this.customFields,
      emailAddress: this.emailAddress,
      firstName: this.firstName,
      id: this.id,
      lastName: this.lastName,
      orders: this.orders,
      phoneNumber: this.phoneNumber,
      title: this.title,
      updatedAt: this.updatedAt,
      user: this.user,
    );
  }

  CustomerPatch withCreatedAt(DateTime value) {
    return CustomerPatch(
      addresses: this.addresses,
      createdAt: PatchValue.set(value),
      customFields: this.customFields,
      emailAddress: this.emailAddress,
      firstName: this.firstName,
      id: this.id,
      lastName: this.lastName,
      orders: this.orders,
      phoneNumber: this.phoneNumber,
      title: this.title,
      updatedAt: this.updatedAt,
      user: this.user,
    );
  }

  CustomerPatch withCustomFields(Object? value) {
    return CustomerPatch(
      addresses: this.addresses,
      createdAt: this.createdAt,
      customFields: PatchValue.set(value),
      emailAddress: this.emailAddress,
      firstName: this.firstName,
      id: this.id,
      lastName: this.lastName,
      orders: this.orders,
      phoneNumber: this.phoneNumber,
      title: this.title,
      updatedAt: this.updatedAt,
      user: this.user,
    );
  }

  CustomerPatch withEmailAddress(String value) {
    return CustomerPatch(
      addresses: this.addresses,
      createdAt: this.createdAt,
      customFields: this.customFields,
      emailAddress: PatchValue.set(value),
      firstName: this.firstName,
      id: this.id,
      lastName: this.lastName,
      orders: this.orders,
      phoneNumber: this.phoneNumber,
      title: this.title,
      updatedAt: this.updatedAt,
      user: this.user,
    );
  }

  CustomerPatch withFirstName(String value) {
    return CustomerPatch(
      addresses: this.addresses,
      createdAt: this.createdAt,
      customFields: this.customFields,
      emailAddress: this.emailAddress,
      firstName: PatchValue.set(value),
      id: this.id,
      lastName: this.lastName,
      orders: this.orders,
      phoneNumber: this.phoneNumber,
      title: this.title,
      updatedAt: this.updatedAt,
      user: this.user,
    );
  }

  CustomerPatch withId(String value) {
    return CustomerPatch(
      addresses: this.addresses,
      createdAt: this.createdAt,
      customFields: this.customFields,
      emailAddress: this.emailAddress,
      firstName: this.firstName,
      id: PatchValue.set(value),
      lastName: this.lastName,
      orders: this.orders,
      phoneNumber: this.phoneNumber,
      title: this.title,
      updatedAt: this.updatedAt,
      user: this.user,
    );
  }

  CustomerPatch withLastName(String value) {
    return CustomerPatch(
      addresses: this.addresses,
      createdAt: this.createdAt,
      customFields: this.customFields,
      emailAddress: this.emailAddress,
      firstName: this.firstName,
      id: this.id,
      lastName: PatchValue.set(value),
      orders: this.orders,
      phoneNumber: this.phoneNumber,
      title: this.title,
      updatedAt: this.updatedAt,
      user: this.user,
    );
  }

  CustomerPatch withOrders(OrderList value) {
    return CustomerPatch(
      addresses: this.addresses,
      createdAt: this.createdAt,
      customFields: this.customFields,
      emailAddress: this.emailAddress,
      firstName: this.firstName,
      id: this.id,
      lastName: this.lastName,
      orders: PatchValue.set(value),
      phoneNumber: this.phoneNumber,
      title: this.title,
      updatedAt: this.updatedAt,
      user: this.user,
    );
  }

  CustomerPatch withPhoneNumber(String? value) {
    return CustomerPatch(
      addresses: this.addresses,
      createdAt: this.createdAt,
      customFields: this.customFields,
      emailAddress: this.emailAddress,
      firstName: this.firstName,
      id: this.id,
      lastName: this.lastName,
      orders: this.orders,
      phoneNumber: PatchValue.set(value),
      title: this.title,
      updatedAt: this.updatedAt,
      user: this.user,
    );
  }

  CustomerPatch withTitle(String? value) {
    return CustomerPatch(
      addresses: this.addresses,
      createdAt: this.createdAt,
      customFields: this.customFields,
      emailAddress: this.emailAddress,
      firstName: this.firstName,
      id: this.id,
      lastName: this.lastName,
      orders: this.orders,
      phoneNumber: this.phoneNumber,
      title: PatchValue.set(value),
      updatedAt: this.updatedAt,
      user: this.user,
    );
  }

  CustomerPatch withUpdatedAt(DateTime value) {
    return CustomerPatch(
      addresses: this.addresses,
      createdAt: this.createdAt,
      customFields: this.customFields,
      emailAddress: this.emailAddress,
      firstName: this.firstName,
      id: this.id,
      lastName: this.lastName,
      orders: this.orders,
      phoneNumber: this.phoneNumber,
      title: this.title,
      updatedAt: PatchValue.set(value),
      user: this.user,
    );
  }

  CustomerPatch withUser(User? value) {
    return CustomerPatch(
      addresses: this.addresses,
      createdAt: this.createdAt,
      customFields: this.customFields,
      emailAddress: this.emailAddress,
      firstName: this.firstName,
      id: this.id,
      lastName: this.lastName,
      orders: this.orders,
      phoneNumber: this.phoneNumber,
      title: this.title,
      updatedAt: this.updatedAt,
      user: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return addresses.isUnchanged &&
        createdAt.isUnchanged &&
        customFields.isUnchanged &&
        emailAddress.isUnchanged &&
        firstName.isUnchanged &&
        id.isUnchanged &&
        lastName.isUnchanged &&
        orders.isUnchanged &&
        phoneNumber.isUnchanged &&
        title.isUnchanged &&
        updatedAt.isUnchanged &&
        user.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.addresses.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Customer.addressesPointer
            : '${Customer.addressesPointer}$pointer',
      );
    }
    for (final pointer in this.createdAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Customer.createdAtPointer
            : '${Customer.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.customFields.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Customer.customFieldsPointer
            : '${Customer.customFieldsPointer}$pointer',
      );
    }
    for (final pointer in this.emailAddress.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Customer.emailAddressPointer
            : '${Customer.emailAddressPointer}$pointer',
      );
    }
    for (final pointer in this.firstName.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Customer.firstNamePointer
            : '${Customer.firstNamePointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty ? Customer.idPointer : '${Customer.idPointer}$pointer',
      );
    }
    for (final pointer in this.lastName.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Customer.lastNamePointer
            : '${Customer.lastNamePointer}$pointer',
      );
    }
    for (final pointer in this.orders.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Customer.ordersPointer
            : '${Customer.ordersPointer}$pointer',
      );
    }
    for (final pointer in this.phoneNumber.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Customer.phoneNumberPointer
            : '${Customer.phoneNumberPointer}$pointer',
      );
    }
    for (final pointer in this.title.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Customer.titlePointer
            : '${Customer.titlePointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Customer.updatedAtPointer
            : '${Customer.updatedAtPointer}$pointer',
      );
    }
    for (final pointer in this.user.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Customer.userPointer
            : '${Customer.userPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  Customer apply(covariant Customer target) {
    if (isEmpty) return target;
    return target.copyWith(
      addresses: this.addresses.isUnchanged
          ? target.addresses
          : this.addresses.valueOrNull,
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
      customFields: this.customFields.isUnchanged
          ? target.customFields
          : this.customFields.valueOrNull,
      emailAddress: this.emailAddress.isUnchanged
          ? target.emailAddress
          : this.emailAddress.valueOrNull,
      firstName: this.firstName.isUnchanged
          ? target.firstName
          : this.firstName.valueOrNull,
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      lastName: this.lastName.isUnchanged
          ? target.lastName
          : this.lastName.valueOrNull,
      orders: this.orders.isUnchanged ? target.orders : this.orders.valueOrNull,
      phoneNumber: this.phoneNumber.isUnchanged
          ? target.phoneNumber
          : this.phoneNumber.valueOrNull,
      title: this.title.isUnchanged ? target.title : this.title.valueOrNull,
      updatedAt: this.updatedAt.isUnchanged
          ? target.updatedAt
          : this.updatedAt.valueOrNull,
      user: this.user.isUnchanged ? target.user : this.user.valueOrNull,
    );
  }

  @override
  CustomerPatch compose(ZorphyPatch<Customer> next) {
    if (next.isEmpty) return this;
    if (next is! CustomerPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'CustomerPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return CustomerPatch(
      addresses: next.addresses.isUnchanged ? this.addresses : next.addresses,
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      customFields: next.customFields.isUnchanged
          ? this.customFields
          : next.customFields,
      emailAddress: next.emailAddress.isUnchanged
          ? this.emailAddress
          : next.emailAddress,
      firstName: next.firstName.isUnchanged ? this.firstName : next.firstName,
      id: next.id.isUnchanged ? this.id : next.id,
      lastName: next.lastName.isUnchanged ? this.lastName : next.lastName,
      orders: next.orders.isUnchanged ? this.orders : next.orders,
      phoneNumber: next.phoneNumber.isUnchanged
          ? this.phoneNumber
          : next.phoneNumber,
      title: next.title.isUnchanged ? this.title : next.title,
      updatedAt: next.updatedAt.isUnchanged ? this.updatedAt : next.updatedAt,
      user: next.user.isUnchanged ? this.user : next.user,
    );
  }

  @override
  CustomerPatch invert(Customer before) {
    return CustomerPatch(
      addresses: this.addresses.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.addresses),
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
      customFields: this.customFields.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.customFields),
      emailAddress: this.emailAddress.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.emailAddress),
      firstName: this.firstName.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.firstName),
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      lastName: this.lastName.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.lastName),
      orders: this.orders.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.orders),
      phoneNumber: this.phoneNumber.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.phoneNumber),
      title: this.title.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.title),
      updatedAt: this.updatedAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.updatedAt),
      user: this.user.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.user),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.addresses.isSet)
      wire['addresses'] = this.addresses.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.createdAt.isSet)
      wire['createdAt'] = this.createdAt.valueOrNull?.toIso8601String();
    if (this.customFields.isSet)
      wire['customFields'] = this.customFields.valueOrNull;
    if (this.emailAddress.isSet)
      wire['emailAddress'] = this.emailAddress.valueOrNull;
    if (this.firstName.isSet) wire['firstName'] = this.firstName.valueOrNull;
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.lastName.isSet) wire['lastName'] = this.lastName.valueOrNull;
    if (this.orders.isSet) wire['orders'] = this.orders.valueOrNull?.toWire();
    if (this.phoneNumber.isSet)
      wire['phoneNumber'] = this.phoneNumber.valueOrNull;
    if (this.title.isSet) wire['title'] = this.title.valueOrNull;
    if (this.updatedAt.isSet)
      wire['updatedAt'] = this.updatedAt.valueOrNull?.toIso8601String();
    if (this.user.isSet) wire['user'] = this.user.valueOrNull?.toWire();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'Customer',
      'patchKind': 'Customer',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static CustomerPatch diff(Customer previous, Customer next) {
    if (identical(previous, next)) return CustomerPatch();
    final patch_addresses =
        !zorphyCollectionEquals(previous.addresses, next.addresses)
        ? PatchValue<List<Address>?>.set(next.addresses)
        : const PatchValue<List<Address>?>.unchanged();
    final patch_createdAt = previous.createdAt != next.createdAt
        ? PatchValue<DateTime>.set(next.createdAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_customFields = previous.customFields != next.customFields
        ? PatchValue<Object?>.set(next.customFields)
        : const PatchValue<Object?>.unchanged();
    final patch_emailAddress = previous.emailAddress != next.emailAddress
        ? PatchValue<String>.set(next.emailAddress)
        : const PatchValue<String>.unchanged();
    final patch_firstName = previous.firstName != next.firstName
        ? PatchValue<String>.set(next.firstName)
        : const PatchValue<String>.unchanged();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_lastName = previous.lastName != next.lastName
        ? PatchValue<String>.set(next.lastName)
        : const PatchValue<String>.unchanged();
    final patch_orders = previous.orders != next.orders
        ? PatchValue<OrderList>.set(next.orders)
        : const PatchValue<OrderList>.unchanged();
    final patch_phoneNumber = previous.phoneNumber != next.phoneNumber
        ? PatchValue<String?>.set(next.phoneNumber)
        : const PatchValue<String?>.unchanged();
    final patch_title = previous.title != next.title
        ? PatchValue<String?>.set(next.title)
        : const PatchValue<String?>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_user = previous.user != next.user
        ? PatchValue<User?>.set(next.user)
        : const PatchValue<User?>.unchanged();
    return CustomerPatch(
      addresses: patch_addresses,
      createdAt: patch_createdAt,
      customFields: patch_customFields,
      emailAddress: patch_emailAddress,
      firstName: patch_firstName,
      id: patch_id,
      lastName: patch_lastName,
      orders: patch_orders,
      phoneNumber: patch_phoneNumber,
      title: patch_title,
      updatedAt: patch_updatedAt,
      user: patch_user,
    );
  }

  static ZorphyBoundaryResult<CustomerPatch> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<List<Address>?>? addressesValue;
    if (ops != null && ops.containsKey('addresses')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['addresses'],
        '$prefix/addresses',
        violations,
      );
      addressesValue = (() {
        if (rawValue == null) return PatchValue<List<Address>?>.set(null);
        final addressesDecoded = ZorphyPatchWire.listValue<Address>(
          rawValue,
          '$prefix/addresses',
          violations,
          (element, elementPath, violations) => (() {
            final map = ZorphyPatchWire.asObject(
              element,
              elementPath,
              violations,
            );
            return map == null
                ? null
                : Address.fromWire(
                    map,
                    mode: mode,
                    maxDepth: maxDepth,
                    depth: (depth) + 1,
                  ).fold<Address?>((decoded) => decoded, (error) {
                    violations.addAll(
                      ZorphyPatchWire.prefix(error.violations, elementPath),
                    );
                    return null;
                  });
          })(),
        );
        return addressesDecoded == null
            ? null
            : PatchValue<List<Address>?>.set(addressesDecoded);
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
    PatchValue<String>? emailAddressValue;
    if (ops != null && ops.containsKey('emailAddress')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['emailAddress'],
        '$prefix/emailAddress',
        violations,
      );
      emailAddressValue = (() {
        final emailAddressDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/emailAddress',
          violations,
        );
        return emailAddressDecoded == null
            ? null
            : PatchValue<String>.set(emailAddressDecoded);
      })();
    }
    PatchValue<String>? firstNameValue;
    if (ops != null && ops.containsKey('firstName')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['firstName'],
        '$prefix/firstName',
        violations,
      );
      firstNameValue = (() {
        final firstNameDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/firstName',
          violations,
        );
        return firstNameDecoded == null
            ? null
            : PatchValue<String>.set(firstNameDecoded);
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
    PatchValue<String>? lastNameValue;
    if (ops != null && ops.containsKey('lastName')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['lastName'],
        '$prefix/lastName',
        violations,
      );
      lastNameValue = (() {
        final lastNameDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/lastName',
          violations,
        );
        return lastNameDecoded == null
            ? null
            : PatchValue<String>.set(lastNameDecoded);
      })();
    }
    PatchValue<OrderList>? ordersValue;
    if (ops != null && ops.containsKey('orders')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['orders'],
        '$prefix/orders',
        violations,
      );
      ordersValue = (() {
        final ordersDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/orders',
            violations,
          );
          return map == null
              ? null
              : OrderList.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<OrderList?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(error.violations, '$prefix/orders'),
                  );
                  return null;
                });
        })();
        return ordersDecoded == null
            ? null
            : PatchValue<OrderList>.set(ordersDecoded);
      })();
    }
    PatchValue<String?>? phoneNumberValue;
    if (ops != null && ops.containsKey('phoneNumber')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['phoneNumber'],
        '$prefix/phoneNumber',
        violations,
      );
      phoneNumberValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final phoneNumberDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/phoneNumber',
          violations,
        );
        return phoneNumberDecoded == null
            ? null
            : PatchValue<String?>.set(phoneNumberDecoded);
      })();
    }
    PatchValue<String?>? titleValue;
    if (ops != null && ops.containsKey('title')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['title'],
        '$prefix/title',
        violations,
      );
      titleValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final titleDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/title',
          violations,
        );
        return titleDecoded == null
            ? null
            : PatchValue<String?>.set(titleDecoded);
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
    PatchValue<User?>? userValue;
    if (ops != null && ops.containsKey('user')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['user'],
        '$prefix/user',
        violations,
      );
      userValue = (() {
        if (rawValue == null) return PatchValue<User?>.set(null);
        final userDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/user',
            violations,
          );
          return map == null
              ? null
              : User.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<User?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(error.violations, '$prefix/user'),
                  );
                  return null;
                });
        })();
        return userDecoded == null ? null : PatchValue<User?>.set(userDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CustomerPatch>(
        targetType: 'CustomerPatch',
        violations: violations,
      );
    }
    return BoundaryOk<CustomerPatch>(
      CustomerPatch(
        addresses:
            addressesValue ?? const PatchValue<List<Address>?>.unchanged(),
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        customFields:
            customFieldsValue ?? const PatchValue<Object?>.unchanged(),
        emailAddress: emailAddressValue ?? const PatchValue<String>.unchanged(),
        firstName: firstNameValue ?? const PatchValue<String>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        lastName: lastNameValue ?? const PatchValue<String>.unchanged(),
        orders: ordersValue ?? const PatchValue<OrderList>.unchanged(),
        phoneNumber: phoneNumberValue ?? const PatchValue<String?>.unchanged(),
        title: titleValue ?? const PatchValue<String?>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
        user: userValue ?? const PatchValue<User?>.unchanged(),
      ),
    );
  }
}

class CustomerMockData {
  CustomerMockData._();

  static Customer single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'CustomerMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return Customer.fromTrusted(
      addresses: [?AddressMockData.maybeSingle(seed: seed, depth: depth + 1)],
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      emailAddress: 'emailaddress-${seed}',
      firstName: 'firstname-${seed}',
      id: 'id-${seed}',
      lastName: 'lastname-${seed}',
      orders: OrderListMockData.single(seed: seed, depth: depth + 1),
      phoneNumber: 'phonenumber-${seed}',
      title: 'title-${seed}',
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      user: UserMockData.maybeSingle(seed: seed, depth: depth + 1),
    );
  }

  static Customer? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<Customer> list({int count = 10}) {
    return List<Customer>.generate(count, (index) => single(seed: index));
  }

  static CustomerPatch samplePatch() {
    var patch = CustomerPatch();
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withEmailAddress('emailaddress-${0}');
    patch = patch.withFirstName('firstname-${0}');
    patch = patch.withId('id-${0}');
    patch = patch.withLastName('lastname-${0}');
    patch = patch.withPhoneNumber('phonenumber-${0}');
    patch = patch.withTitle('title-${0}');
    patch = patch.withUpdatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 334)),
    );
    return patch;
  }
}

class CustomerWireFixtures {
  CustomerWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CustomerMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..['addresses'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('emailAddress'));
    maps.add(Map<String, Object?>.of(base)..['emailAddress'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('firstName'));
    maps.add(Map<String, Object?>.of(base)..['firstName'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('lastName'));
    maps.add(Map<String, Object?>.of(base)..['lastName'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('orders'));
    maps.add(Map<String, Object?>.of(base)..['phoneNumber'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['title'] = 12345);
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

/// Typed lenses over [Customer] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `Customer.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CustomerLenses {
  const CustomerLenses();

  ZorphyLens<Customer, List<Address>?> get addresses =>
      const ZorphyLens<Customer, List<Address>?>(
        path: Customer.addressesPointer,
        get: _getAddresses,
        set: _setAddresses,
      );

  static List<Address>? _getAddresses(Customer root) => root.addresses;

  static Customer _setAddresses(Customer root, List<Address>? value) =>
      root.copyWith(addresses: value);

  ZorphyLens<Customer, DateTime> get createdAt =>
      const ZorphyLens<Customer, DateTime>(
        path: Customer.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(Customer root) => root.createdAt;

  static Customer _setCreatedAt(Customer root, DateTime value) =>
      root.copyWith(createdAt: value);

  ZorphyLens<Customer, Object?> get customFields =>
      const ZorphyLens<Customer, Object?>(
        path: Customer.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static Object? _getCustomFields(Customer root) => root.customFields;

  static Customer _setCustomFields(Customer root, Object? value) =>
      root.copyWith(customFields: value);

  ZorphyLens<Customer, String> get emailAddress =>
      const ZorphyLens<Customer, String>(
        path: Customer.emailAddressPointer,
        get: _getEmailAddress,
        set: _setEmailAddress,
      );

  static String _getEmailAddress(Customer root) => root.emailAddress;

  static Customer _setEmailAddress(Customer root, String value) =>
      root.copyWith(emailAddress: value);

  ZorphyLens<Customer, String> get firstName =>
      const ZorphyLens<Customer, String>(
        path: Customer.firstNamePointer,
        get: _getFirstName,
        set: _setFirstName,
      );

  static String _getFirstName(Customer root) => root.firstName;

  static Customer _setFirstName(Customer root, String value) =>
      root.copyWith(firstName: value);

  ZorphyLens<Customer, String> get id => const ZorphyLens<Customer, String>(
    path: Customer.idPointer,
    get: _getId,
    set: _setId,
  );

  static String _getId(Customer root) => root.id;

  static Customer _setId(Customer root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<Customer, String> get lastName =>
      const ZorphyLens<Customer, String>(
        path: Customer.lastNamePointer,
        get: _getLastName,
        set: _setLastName,
      );

  static String _getLastName(Customer root) => root.lastName;

  static Customer _setLastName(Customer root, String value) =>
      root.copyWith(lastName: value);

  ZorphyLens<Customer, OrderList> get orders =>
      const ZorphyLens<Customer, OrderList>(
        path: Customer.ordersPointer,
        get: _getOrders,
        set: _setOrders,
      );

  static OrderList _getOrders(Customer root) => root.orders;

  static Customer _setOrders(Customer root, OrderList value) =>
      root.copyWith(orders: value);

  ZorphyLens<Customer, String?> get phoneNumber =>
      const ZorphyLens<Customer, String?>(
        path: Customer.phoneNumberPointer,
        get: _getPhoneNumber,
        set: _setPhoneNumber,
      );

  static String? _getPhoneNumber(Customer root) => root.phoneNumber;

  static Customer _setPhoneNumber(Customer root, String? value) =>
      root.copyWith(phoneNumber: value);

  ZorphyLens<Customer, String?> get title =>
      const ZorphyLens<Customer, String?>(
        path: Customer.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static String? _getTitle(Customer root) => root.title;

  static Customer _setTitle(Customer root, String? value) =>
      root.copyWith(title: value);

  ZorphyLens<Customer, DateTime> get updatedAt =>
      const ZorphyLens<Customer, DateTime>(
        path: Customer.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(Customer root) => root.updatedAt;

  static Customer _setUpdatedAt(Customer root, DateTime value) =>
      root.copyWith(updatedAt: value);

  ZorphyLens<Customer, User?> get user => const ZorphyLens<Customer, User?>(
    path: Customer.userPointer,
    get: _getUser,
    set: _setUser,
  );

  static User? _getUser(Customer root) => root.user;

  static Customer _setUser(Customer root, User? value) =>
      root.copyWith(user: value);
}

/// Typed field descriptors over [Customer] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CustomerFields.all`.
abstract final class CustomerFields {
  static const ZorphyField<Customer, List<Address>?> addresses =
      ZorphyField<Customer, List<Address>?>(
        name: 'addresses',
        jsonKey: 'addresses',
        pointer: Customer.addressesPointer,
        get: _getAddresses,
        set: _setAddresses,
      );

  static const ZorphyField<Customer, DateTime> createdAt =
      ZorphyField<Customer, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: Customer.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<Customer, Object?> customFields =
      ZorphyField<Customer, Object?>(
        name: 'customFields',
        jsonKey: 'customFields',
        pointer: Customer.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static const ZorphyField<Customer, String> emailAddress =
      ZorphyField<Customer, String>(
        name: 'emailAddress',
        jsonKey: 'emailAddress',
        pointer: Customer.emailAddressPointer,
        get: _getEmailAddress,
        set: _setEmailAddress,
      );

  static const ZorphyField<Customer, String> firstName =
      ZorphyField<Customer, String>(
        name: 'firstName',
        jsonKey: 'firstName',
        pointer: Customer.firstNamePointer,
        get: _getFirstName,
        set: _setFirstName,
      );

  static const ZorphyField<Customer, String> id = ZorphyField<Customer, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: Customer.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<Customer, String> lastName =
      ZorphyField<Customer, String>(
        name: 'lastName',
        jsonKey: 'lastName',
        pointer: Customer.lastNamePointer,
        get: _getLastName,
        set: _setLastName,
      );

  static const ZorphyField<Customer, OrderList> orders =
      ZorphyField<Customer, OrderList>(
        name: 'orders',
        jsonKey: 'orders',
        pointer: Customer.ordersPointer,
        get: _getOrders,
        set: _setOrders,
      );

  static const ZorphyField<Customer, String?> phoneNumber =
      ZorphyField<Customer, String?>(
        name: 'phoneNumber',
        jsonKey: 'phoneNumber',
        pointer: Customer.phoneNumberPointer,
        get: _getPhoneNumber,
        set: _setPhoneNumber,
      );

  static const ZorphyField<Customer, String?> title =
      ZorphyField<Customer, String?>(
        name: 'title',
        jsonKey: 'title',
        pointer: Customer.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static const ZorphyField<Customer, DateTime> updatedAt =
      ZorphyField<Customer, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: Customer.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static const ZorphyField<Customer, User?> user = ZorphyField<Customer, User?>(
    name: 'user',
    jsonKey: 'user',
    pointer: Customer.userPointer,
    get: _getUser,
    set: _setUser,
  );

  static final List<ZorphyField<Customer, Object?>> all = List.unmodifiable([
    addresses.asObject,
    createdAt.asObject,
    customFields.asObject,
    emailAddress.asObject,
    firstName.asObject,
    id.asObject,
    lastName.asObject,
    orders.asObject,
    phoneNumber.asObject,
    title.asObject,
    updatedAt.asObject,
    user.asObject,
  ]);

  static List<Address>? _getAddresses(Customer root) => root.addresses;

  static Customer _setAddresses(Customer root, List<Address>? value) =>
      root.copyWith(addresses: value);

  static DateTime _getCreatedAt(Customer root) => root.createdAt;

  static Customer _setCreatedAt(Customer root, DateTime value) =>
      root.copyWith(createdAt: value);

  static Object? _getCustomFields(Customer root) => root.customFields;

  static Customer _setCustomFields(Customer root, Object? value) =>
      root.copyWith(customFields: value);

  static String _getEmailAddress(Customer root) => root.emailAddress;

  static Customer _setEmailAddress(Customer root, String value) =>
      root.copyWith(emailAddress: value);

  static String _getFirstName(Customer root) => root.firstName;

  static Customer _setFirstName(Customer root, String value) =>
      root.copyWith(firstName: value);

  static String _getId(Customer root) => root.id;

  static Customer _setId(Customer root, String value) =>
      root.copyWith(id: value);

  static String _getLastName(Customer root) => root.lastName;

  static Customer _setLastName(Customer root, String value) =>
      root.copyWith(lastName: value);

  static OrderList _getOrders(Customer root) => root.orders;

  static Customer _setOrders(Customer root, OrderList value) =>
      root.copyWith(orders: value);

  static String? _getPhoneNumber(Customer root) => root.phoneNumber;

  static Customer _setPhoneNumber(Customer root, String? value) =>
      root.copyWith(phoneNumber: value);

  static String? _getTitle(Customer root) => root.title;

  static Customer _setTitle(Customer root, String? value) =>
      root.copyWith(title: value);

  static DateTime _getUpdatedAt(Customer root) => root.updatedAt;

  static Customer _setUpdatedAt(Customer root, DateTime value) =>
      root.copyWith(updatedAt: value);

  static User? _getUser(Customer root) => root.user;

  static Customer _setUser(Customer root, User? value) =>
      root.copyWith(user: value);
}

/// The reflection-free descriptor for [Customer] (issue #251).
final class _CustomerDescriptor
    implements
        ZorphySingleKeyDescriptor<Customer>,
        ZorphyPatchWireDecodable<Customer>,
        ZorphyKeyMapDigestible<Customer>,
        ZorphySingleKeyDigestible<Customer> {
  const _CustomerDescriptor._();

  static final List<ZorphyDescriptorField<Customer, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<Customer, Object?>(
      'addresses',
      (entity) => entity.addresses,
      (entity, value) => entity.copyWith(addresses: value as List<Address>?),
    )),
    (ZorphyDescriptorField<Customer, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<Customer, Object?>(
      'customFields',
      (entity) => entity.customFields,
      (entity, value) => entity.copyWith(customFields: value),
    )),
    (ZorphyDescriptorField<Customer, Object?>(
      'emailAddress',
      (entity) => entity.emailAddress,
      (entity, value) => entity.copyWith(emailAddress: value as String),
    )),
    (ZorphyDescriptorField<Customer, Object?>(
      'firstName',
      (entity) => entity.firstName,
      (entity, value) => entity.copyWith(firstName: value as String),
    )),
    (ZorphyDescriptorField<Customer, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<Customer, Object?>(
      'lastName',
      (entity) => entity.lastName,
      (entity, value) => entity.copyWith(lastName: value as String),
    )),
    (ZorphyDescriptorField<Customer, Object?>(
      'orders',
      (entity) => entity.orders,
      (entity, value) => entity.copyWith(orders: value as OrderList),
    )),
    (ZorphyDescriptorField<Customer, Object?>(
      'phoneNumber',
      (entity) => entity.phoneNumber,
      (entity, value) => entity.copyWith(phoneNumber: value as String?),
    )),
    (ZorphyDescriptorField<Customer, Object?>(
      'title',
      (entity) => entity.title,
      (entity, value) => entity.copyWith(title: value as String?),
    )),
    (ZorphyDescriptorField<Customer, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<Customer, Object?>(
      'user',
      (entity) => entity.user,
      (entity, value) => entity.copyWith(user: value as User?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    Customer.addressesPointer,
    Customer.createdAtPointer,
    Customer.customFieldsPointer,
    Customer.emailAddressPointer,
    Customer.firstNamePointer,
    Customer.idPointer,
    Customer.lastNamePointer,
    Customer.ordersPointer,
    Customer.phoneNumberPointer,
    Customer.titlePointer,
    Customer.updatedAtPointer,
    Customer.userPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    Customer.addressesPointer,
    Customer.createdAtPointer,
    Customer.customFieldsPointer,
    Customer.emailAddressPointer,
    Customer.firstNamePointer,
    Customer.idPointer,
    Customer.lastNamePointer,
    Customer.ordersPointer,
    Customer.phoneNumberPointer,
    Customer.titlePointer,
    Customer.updatedAtPointer,
    Customer.userPointer,
  ];

  String get typeName {
    return 'Customer';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<Customer, Object?>> get principalKeyFields {
    return [
      ZorphyDescriptorField<Customer, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<Customer, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(Customer entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(Customer entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'Customer',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(Customer entity) {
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

  Object? keyComponent(Customer entity, String field) {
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
          path: Customer.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'Customer',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<Customer, Object?>> get fields {
    return [
      ZorphyDescriptorField<Customer, Object?>(
        'addresses',
        (entity) => entity.addresses,
        (entity, value) => entity.copyWith(addresses: value as List<Address>?),
      ),
      ZorphyDescriptorField<Customer, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<Customer, Object?>(
        'customFields',
        (entity) => entity.customFields,
        (entity, value) => entity.copyWith(customFields: value),
      ),
      ZorphyDescriptorField<Customer, Object?>(
        'emailAddress',
        (entity) => entity.emailAddress,
        (entity, value) => entity.copyWith(emailAddress: value as String),
      ),
      ZorphyDescriptorField<Customer, Object?>(
        'firstName',
        (entity) => entity.firstName,
        (entity, value) => entity.copyWith(firstName: value as String),
      ),
      ZorphyDescriptorField<Customer, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<Customer, Object?>(
        'lastName',
        (entity) => entity.lastName,
        (entity, value) => entity.copyWith(lastName: value as String),
      ),
      ZorphyDescriptorField<Customer, Object?>(
        'orders',
        (entity) => entity.orders,
        (entity, value) => entity.copyWith(orders: value as OrderList),
      ),
      ZorphyDescriptorField<Customer, Object?>(
        'phoneNumber',
        (entity) => entity.phoneNumber,
        (entity, value) => entity.copyWith(phoneNumber: value as String?),
      ),
      ZorphyDescriptorField<Customer, Object?>(
        'title',
        (entity) => entity.title,
        (entity, value) => entity.copyWith(title: value as String?),
      ),
      ZorphyDescriptorField<Customer, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<Customer, Object?>(
        'user',
        (entity) => entity.user,
        (entity, value) => entity.copyWith(user: value as User?),
      ),
    ];
  }

  List<ZorphyIndex<Customer>> get indexes {
    return const <ZorphyIndex<Customer>>[];
  }

  ZorphyPatch<Customer> diff(Customer previous, Customer next) {
    return CustomerPatch.diff(previous, next);
  }

  Customer applyPatch(Customer entity, ZorphyPatch<Customer> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(Customer entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<Customer> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return Customer.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<Customer>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return CustomerPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<Customer>>>(
          (value) => BoundaryOk<ZorphyPatch<Customer>>(value),
          (error) => BoundaryErr<ZorphyPatch<Customer>>(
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

  Object principalKeyOf(Customer entity) {
    return entity.id;
  }

  ZorphyDescriptorField<Customer, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(
    ZorphyPatch<Customer> a,
    ZorphyPatch<Customer> b,
  ) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<Customer> composePatches(
    ZorphyPatch<Customer> base,
    ZorphyPatch<Customer> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<Customer, Object?>? _descriptorByPointer(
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
